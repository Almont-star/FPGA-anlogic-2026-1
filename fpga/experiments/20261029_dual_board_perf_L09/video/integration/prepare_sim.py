"""Restore test-only fixtures in the new video candidate and bind L02 checks."""
from pathlib import Path
import hashlib
import json
import shutil

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
REPO = ROOT.parents[2]
OLD = REPO / "fpga/experiments/20261019_sc500_quality"
CASE = HERE / "video_source"


def replace(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new, 1)


def main():
    target = CASE / "fpga/sim"
    if target.exists():
        raise FileExistsError("Preserve candidate simulation fixtures")
    source = OLD / "denoise20/fpga/sim"
    shutil.copytree(source, target, ignore=shutil.ignore_patterns("work", "__pycache__"))
    runner = target / "run_iverilog.ps1"
    text = runner.read_text(encoding="utf-8-sig")
    text = replace(text, "foreach ($test in $Tests) {", "$sources += @(Get-ChildItem -LiteralPath '" + (ROOT / "rtl").as_posix() + "' -Filter '*.v' -File | ForEach-Object FullName)\nforeach ($test in $Tests) {")
    runner.write_text(text, encoding="utf-8")
    tb = target / "tb_design_top_wrapper_controls.v"
    text = tb.read_text(encoding="utf-8-sig")
    text = replace(text, "reg clk=0,hclk=0,rst=0,sw1=1,sw4=1;", "reg clk=0,hclk=0,ai_clk=0,rst=0,sw1=1,sw4=1;\n always #5.003 ai_clk=~ai_clk;\n wire [7:0] link_data;wire link_req,link_ack,link_return;\n wire [3:0] ai_led;")
    text = replace(text, ".O_led(led),.O_buzzer_n(buzz));", ".O_led(led),.O_buzzer_n(buzz),\n .O_link_data(link_data),.O_link_req(link_req),.I_link_ack(link_ack),.I_link_return(link_return));\n link_image_ai ai(.I_sys_clk(ai_clk),.I_rst_n(rst),.I_link_data(link_data),\n .I_link_req(link_req),.O_link_ack(link_ack),.O_link_return(link_return),.O_led(ai_led));")
    text = replace(text, "led[0]||led[3]", "dut.S_original_alert_led[0]||dut.S_original_alert_led[3]")
    text = replace(text, '  $display("tb_design_top_wrapper_controls PASS");$finish;', '''  // Complete actual AWB -> snapshot -> wire protocol -> AI RAM verification.
  repeat(500000)@(negedge clk);
  if(ai.u_image.O_verified_count<1 || dut.u_image_tx.O_good_count<1)
   $fatal(1,"real wrapper image branch failed to confirm a full image");
  for(c=0;c<43200;c=c+1)begin
   if(ai.u_image.u_frame_rx.published_bank)begin
    if(ai.u_image.u_frame_rx.memory1[c]!==8'h40)$fatal(1,"AI image byte mismatch at %0d",c);
   end else if(ai.u_image.u_frame_rx.memory0[c]!==8'h40)$fatal(1,"AI image byte mismatch at %0d",c);
  end
  if(dut.u_image_tx.O_retry_count!==0 || ai.u_image.u_frame_rx.O_bad_count!==0)
   $fatal(1,"unexpected image retries/errors in clean wrapper run");
  $display("WRAPPER_L02_IMAGE_PASS bytes=43200");
  $display("tb_design_top_wrapper_controls PASS");$finish;''')
    text = replace(text, "#30000000;", "#80000000;")
    tb.write_text(text, encoding="utf-8")
    tests = HERE / "regression_fixtures"
    tests.mkdir()
    for name in ["tb_chroma_reset_edges.v", "tb_chroma_stats_hud.v", "tb_wrapper_chroma_reset_probe.v", "tb_wrapper_chroma_stats.v"]:
        shutil.copyfile(OLD / "integration" / name, tests / name)
    isp = HERE / "isp_regression"
    isp.mkdir()
    for name in ["models", "isp_top_before.v", "tb_actual_isp_tone.v", "tb_actual_isp_tone_e0.v", "run_full_isp.ps1", "run_full_isp_e0.ps1"]:
        source = OLD / "isp_tests" / name
        if source.is_dir():
            shutil.copytree(source, isp / name)
        else:
            shutil.copyfile(source, isp / name)
    for name in ["run_full_isp.ps1", "run_full_isp_e0.ps1"]:
        path = isp / name
        text = path.read_text(encoding="utf-8-sig")
        text = text.replace("$filter=[int]((Split-Path $caseRoot -Leaf)-eq'denoise20')", "$filter=1 # L02 retains quality20 RAW filtering.")
        path.write_text(text, encoding="utf-8")
    report = {"CopiedFrom": str(source), "CandidateOnly": True,
              "Changes": ["Compile L02 RTL in application suite", "Check original alert LEDs internally", "Connect real L02 AI peer and check 43200 bytes", "Bind native ISP oracle to quality20 filter"],
              "Files": {str(p.relative_to(HERE)): hashlib.sha256(p.read_bytes()).hexdigest() for p in [runner, tb]}}
    (HERE / "simulation_preparation.json").write_text(json.dumps(report, indent=2))
    print("L02 video simulation fixtures prepared")


if __name__ == "__main__":
    main()
