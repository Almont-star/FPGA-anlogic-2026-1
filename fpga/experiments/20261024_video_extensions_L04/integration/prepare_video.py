"""Copy the exact frozen 20 inputs, then add the isolated L02 image branch."""
from pathlib import Path
import hashlib
import json
import re
import shutil

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[2]
BASE = REPO / "fpga/experiments/20261019_sc500_quality/denoise20"
MANIFEST = BASE / "fpga/xt_vision/td_project/quality20_r2/source_manifest.json"
TARGET = ROOT / "integration/video_source"
CONSTRAINTS = [
    "fpga/xt_vision/user_source/constraints_source/pin.adc",
    "fpga/xt_vision/td_project/camera_to_dsi_display.sdc",
    "fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/adc/ddr2.adc",
    "fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src/sdc/ddr2.sdc",
    "fpga/xt_vision/user_source/ip_source/w128_d512_fifo/w128_d512_fifo.tcl",
]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def replace_once(text, old, new):
    if text.count(old) != 1:
        raise ValueError("Expected exact single source anchor: " + old)
    return text.replace(old, new, 1)


def write(path, text):
    path.write_text(text, encoding="utf-8", newline="\n")


def main():
    if TARGET.exists():
        raise FileExistsError("Preserve existing isolated source snapshot")
    inputs = json.loads(MANIFEST.read_text(encoding="utf-8-sig"))
    for item in inputs:
        assert sha(BASE / item["Path"]) == item["SHA256"], item["Path"]
    TARGET.mkdir(parents=True)
    for item in inputs:
        destination = TARGET / item["Path"]
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(BASE / item["Path"], destination)
    wrapper = TARGET / "fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v"
    isp = TARGET / "fpga/xt_vision/user_source/hdl_source/isp/isp_top.v"
    text = isp.read_text(encoding="utf-8-sig")
    text = replace_once(text, "module isp_top (", "module isp_top (\n    output wire [95:0] O_ai_rgb,\n    output wire O_ai_valid, O_ai_sof, O_ai_eol,")
    text = replace_once(text, "  assign awb_O_tready = O_tready;", "  assign O_ai_rgb=awb_O_tdata;\n  assign O_ai_valid=awb_O_tvalid;\n  assign O_ai_sof=awb_O_tuser;\n  assign O_ai_eol=awb_O_tlast;\n  assign awb_O_tready = O_tready;")
    write(isp, text)
    text = wrapper.read_text(encoding="utf-8-sig")
    text = replace_once(text, "module design_top_wrapper (", "module design_top_wrapper (\n    output wire [7:0] O_link_data,\n    output wire O_link_req,\n    input wire I_link_ack, I_link_return,")
    text = replace_once(text, "isp_top u_isp_top (", "wire [95:0] S_ai_rgb;\nwire S_ai_valid,S_ai_sof,S_ai_eol;\nisp_top u_isp_top (\n.O_ai_rgb(S_ai_rgb),.O_ai_valid(S_ai_valid),.O_ai_sof(S_ai_sof),.O_ai_eol(S_ai_eol),")
    text = replace_once(text, ".O_buzzer_n(O_buzzer_n), .O_led(O_led)", ".O_buzzer_n(O_buzzer_n), .O_led(S_original_alert_led)")
    image_branch = '''
// L02 diagnostic: image link LEDs replace the original alert LED indications.
wire [3:0] S_original_alert_led;
(* ASYNC_REG="TRUE" *) reg [1:0] S_image_reset_sync;
always @(posedge I_sys_clk or negedge S_rst_n)
    if(!S_rst_n) S_image_reset_sync<=0;
    else S_image_reset_sync<={S_image_reset_sync[0],1'b1};
wire S_image_rst_n=S_image_reset_sync[1];
wire S_image_ready,S_image_release,S_image_good,S_image_error;
wire [31:0] S_image_frame_id;
wire [15:0] S_image_read_addr;
wire [7:0] S_image_read_data;
image_snapshot u_image_snapshot(
    .I_cap_clk(S_csi_rx_clk),.I_cap_rst_n(S_rst_n),
    .I_rgb(S_ai_rgb),.I_valid(S_ai_valid),.I_sof(S_ai_sof),.I_eol(S_ai_eol),
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),.I_release(S_image_release),
    .O_frame_ready(S_image_ready),.O_frame_id(S_image_frame_id),
    .I_read_addr(S_image_read_addr),.O_read_data(S_image_read_data));
image_frame_tx u_image_tx(
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),
    .I_frame_ready(S_image_ready),.I_frame_id(S_image_frame_id),
    .O_release(S_image_release),.O_read_addr(S_image_read_addr),.I_read_data(S_image_read_data),
    .O_link_data(O_link_data),.O_link_req(O_link_req),.I_link_ack(I_link_ack),.I_link_return(I_link_return),
    .O_good_pulse(S_image_good),.O_error_pulse(S_image_error),
    .O_busy(),.O_good_count(),.O_retry_count());
image_link_leds #(.ROLE_AI(0)) u_image_leds(
    .I_clk(I_sys_clk),.I_rst_n(S_image_rst_n),
    .I_good(S_image_good),.I_error(S_image_error),.O_led(O_led));
'''
    text = replace_once(text, "motion_intrusion u_motion_intrusion(", image_branch + "\nmotion_intrusion u_motion_intrusion(")
    # F22 identifies the isolated image diagnostic; image processing remains 20.
    text = replace_once(text, ".CHROMA_VERSION(8'h20)", ".CHROMA_VERSION(8'h22)")
    count = 1
    write(wrapper, text)
    project = TARGET / "fpga/xt_vision/td_project/camera_to_dsi_display.al"
    text = project.read_text(encoding="utf-8-sig")
    entries = []
    # Absolute additions permit the independently maintained link RTL to freeze
    # only once, when the builder snapshots its manifest.
    added = [ROOT / "rtl" / name for name in ["image_snapshot.v", "image_frame_tx.v", "image_link_tops.v",
        "image_frame_rx.v", "image_reply.v", "gpio_byte_tx.v", "gpio_byte_rx.v", "link_uart.v"]]
    for order, path in enumerate(added, 300):
        entries.append(f'''            <File Path="{path.as_posix()}"><FileInfo>
                    <Attr Name="UsedInSyn" Val="true"/><Attr Name="UsedInP&amp;R" Val="true"/>
                    <Attr Name="BelongTo" Val="design_1"/><Attr Name="CompileOrder" Val="{order}"/>
                </FileInfo></File>''')
    text = replace_once(text, "        </Verilog>", "\n".join(entries) + "\n        </Verilog>")
    text = re.sub(r'(<Project[^>]* Path=")[^"]*(")', lambda m: m[1] + project.parent.as_posix() + m[2], text, count=1)
    write(project, text)
    gpio = (REPO / "fpga/experiments/20261020_dual_board_link/projects/video/pin.adc").read_text()
    gpio = "\n".join(line for line in gpio.splitlines() if "link_" in line) + "\n"
    write(ROOT / "integration/video_gpio.adc", gpio)
    # Existing broad 20 clock groups already classify CSI and system domains as
    # asynchronous. Only first external sampling stages receive new exceptions.
    sdc = '''# L02 additions; the five frozen 20 constraint files remain byte-identical.
set_false_path -from [get_ports {I_link_ack}] -to [get_regs {u_image_tx/u_byte_tx/ack_meta}]
set_false_path -from [get_ports {I_link_return}] -to [get_regs {u_image_tx/u_uart_rx/rx_meta}]
'''
    for port in [*(f"O_link_data[{n}]" for n in range(8)), "O_link_req"]:
        sdc += "set_max_delay -from [get_clocks {sys_clk_50m}] -to [get_ports {" + port + "}] -datapath_only 20.000\n"
    write(ROOT / "integration/video_image.sdc", sdc)
    preserved = [{"Path": path, "SHA256": sha(TARGET / path), "BaselineSHA256": sha(BASE / path)} for path in CONSTRAINTS]
    assert all(item["SHA256"] == item["BaselineSHA256"] for item in preserved)
    report = {"Baseline": str(BASE), "BaselineManifestSHA256": sha(MANIFEST),
              "CopiedInputs": len(inputs), "Target": str(TARGET), "OriginalConstraints": preserved,
              "ModifiedCopies": [str(p.relative_to(TARGET)) for p in [wrapper, isp, project]],
              "VersionSubstitutions": count, "Status": "PREPARED_NOT_BUILT"}
    write(ROOT / "integration/video_preparation.json", json.dumps(report, indent=2))
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
