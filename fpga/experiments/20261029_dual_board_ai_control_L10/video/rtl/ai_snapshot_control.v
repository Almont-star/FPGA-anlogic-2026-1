// Both resets are asserted together, as in image_snapshot. RAM is never reset.
module ai_snapshot_control #(
    parameter integer SRC_WIDTH=1280, SRC_HEIGHT=720, STEP=8,
    parameter integer WIDTH=SRC_WIDTH/STEP, HEIGHT=SRC_HEIGHT/STEP
)(
    input wire I_cap_clk, I_cap_rst_n, I_cap_enable, I_manual_press,
    input wire [95:0] I_rgb,
    input wire I_valid, I_sof, I_eol,
    input wire I_clk, I_rst_n, I_release, I_tx_busy,
    input wire [15:0] I_read_addr,
    output wire [7:0] O_read_data,
    output reg O_frame_ready,
    output reg [31:0] O_frame_id,
    output reg O_frame_manual,
    output reg [31:0] O_frame_epoch,
    output wire O_mode_enabled,
    output wire [31:0] O_mode_epoch,
    output wire [2:0] O_control_state
);
    localparam integer PIXELS=WIDTH*HEIGHT;
    localparam integer ADDR_BITS=(PIXELS>1) ? $clog2(PIXELS) : 1;
    localparam integer WORDS=SRC_WIDTH/4, X_STEP=STEP/4;
    localparam CMD_CLAIM=1'b0, CMD_RETIRE=1'b1;

    // cap owns all bank transitions. There is at most one READY and one LOCKED.
    reg cap_enabled;
    reg [31:0] cap_epoch, source_frame_id, version_counter;
    reg manual_request;
    reg locked, locked_bank, locked_manual;
    reg [31:0] locked_version;
    reg pending_valid, pending_bank, pending_manual;
    reg [31:0] pending_version, pending_id, pending_epoch;
    reg capturing, capture_bank, capture_manual;
    reg [31:0] capture_version, capture_id, capture_epoch;
    reg [15:0] x_word, y_line, write_index;

    // Full status mailbox: enable, epoch, state, ready, bank, version, epoch.
    reg [100:0] status_mailbox_cap;
    reg status_req_cap, status_ack_sys;
    reg [100:0] status_sys;
    (* ASYNC_REG="TRUE" *) reg status_req_meta_sys, status_req_sync_sys;
    (* ASYNC_REG="TRUE" *) reg status_ack_meta_cap, status_ack_sync_cap;
    wire [2:0] cap_state=manual_request ? 3'd1 :
        (pending_valid && pending_manual) ? 3'd2 : (locked && locked_manual) ? 3'd3 : 3'd0;
    wire [100:0] status_now={cap_enabled,cap_epoch,cap_state[1:0],
        pending_valid,pending_bank,pending_version,pending_epoch};
    assign O_mode_enabled=status_sys[100];
    assign O_mode_epoch=status_sys[99:68];
    assign O_control_state={1'b0,status_sys[67:66]};

    // Command mailbox: retire[65], bank[64], version[63:32], epoch[31:0].
    // Reply mailbox: ACK[98], bank[97], version[96:65], id[64:33],
    // manual[32], epoch[31:0]. Reply is held until the next command arrives.
    reg [65:0] command_mailbox_sys;
    reg [65:0] command_cap;
    reg command_pending_cap;
    reg command_req_sys, command_ack_cap;
    reg [98:0] reply_mailbox_cap;
    (* ASYNC_REG="TRUE" *) reg command_req_meta_cap, command_req_sync_cap;
    (* ASYNC_REG="TRUE" *) reg command_ack_meta_sys, command_ack_sync_sys;
    (* ASYNC_REG="TRUE" *) reg tx_busy_meta_cap, tx_busy_sync_cap;
    reg command_seen_cap;
    wire command_arrived=command_pending_cap;
    wire mode_change=I_cap_enable!=cap_enabled;
    wire key_event=I_manual_press && cap_enabled;
    wire claim_wins=command_arrived && command_cap[65]==CMD_CLAIM &&
        !mode_change && !key_event && cap_enabled && !locked && !capturing &&
        !manual_request && pending_valid &&
        command_cap[64]==pending_bank &&
        command_cap[63:32]==pending_version &&
        command_cap[31:0]==pending_epoch && pending_epoch==cap_epoch;

    wire start_capture=I_sof && cap_enabled && !mode_change && !key_event &&
        !claim_wins && !pending_valid &&
        (manual_request || (!locked && !tx_busy_sync_cap));
    wire active=(start_capture || (capturing && !I_sof)) &&
        !mode_change && !key_event;
    wire selected_bank=start_capture ? (locked ? !locked_bank : 1'b0) : capture_bank;
    wire [15:0] current_x=I_sof ? 16'd0 : x_word;
    wire [15:0] current_y=I_sof ? 16'd0 : y_line;
    wire [15:0] current_index=start_capture ? 16'd0 : write_index;
    wire line_ok=I_eol==(current_x==WORDS-1);
    wire selected=(current_x % X_STEP==0) && (current_y % STEP==0);
    wire ram_write_en=I_cap_rst_n && active && I_valid && line_ok &&
        current_y<SRC_HEIGHT && selected && current_index<PIXELS;
    wire [ADDR_BITS-1:0] ram_write_addr=current_index[ADDR_BITS-1:0];
    wire [ADDR_BITS-1:0] ram_read_addr=I_read_addr/16'd3;

    // Two independent 24-bit dual-clock RAM templates. No reset, range mux,
    // or bank mux occurs inside either RAM read register's assignment.
    reg [23:0] pixels0 [0:PIXELS-1];
    reg [23:0] pixels1 [0:PIXELS-1];
    reg [23:0] read_pixel0, read_pixel1;
    reg read_bank, read_valid;
    reg [1:0] read_channel;
    reg sys_bank;
    always @(posedge I_cap_clk) begin
        if(ram_write_en && !selected_bank) pixels0[ram_write_addr]<=I_rgb[23:0];
    end
    always @(posedge I_cap_clk) begin
        if(ram_write_en && selected_bank) pixels1[ram_write_addr]<=I_rgb[23:0];
    end
    always @(posedge I_clk) read_pixel0<=pixels0[ram_read_addr];
    always @(posedge I_clk) read_pixel1<=pixels1[ram_read_addr];
    always @(posedge I_clk) begin
        read_bank<=sys_bank;
        read_valid<=I_read_addr<PIXELS*3;
        read_channel<=I_read_addr%16'd3;
    end
    wire [23:0] read_pixel=read_bank ? read_pixel1 : read_pixel0;
    assign O_read_data=!read_valid ? 8'd0 : read_channel==0 ? read_pixel[23:16] :
        read_channel==1 ? read_pixel[15:8] : read_pixel[7:0];

    always @(posedge I_cap_clk) begin
        if(!I_cap_rst_n) begin
            status_ack_meta_cap<=0; status_ack_sync_cap<=0;
            command_req_meta_cap<=0; command_req_sync_cap<=0;
            tx_busy_meta_cap<=0; tx_busy_sync_cap<=0;
        end else begin
            status_ack_meta_cap<=status_ack_sys;
            status_ack_sync_cap<=status_ack_meta_cap;
            command_req_meta_cap<=command_req_sys;
            command_req_sync_cap<=command_req_meta_cap;
            tx_busy_meta_cap<=I_tx_busy;
            tx_busy_sync_cap<=tx_busy_meta_cap;
        end
    end
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            status_req_meta_sys<=0; status_req_sync_sys<=0;
            command_ack_meta_sys<=0; command_ack_sync_sys<=0;
        end else begin
            status_req_meta_sys<=status_req_cap;
            status_req_sync_sys<=status_req_meta_sys;
            command_ack_meta_sys<=command_ack_cap;
            command_ack_sync_sys<=command_ack_meta_sys;
        end
    end
    always @(posedge I_cap_clk) begin
        if(!I_cap_rst_n) begin
            status_mailbox_cap<=0; status_req_cap<=0;
        end else if(status_req_cap==status_ack_sync_cap && status_mailbox_cap!=status_now) begin
            status_mailbox_cap<=status_now;
            status_req_cap<=!status_req_cap;
        end
    end
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            status_sys<=0; status_ack_sys<=0;
        end else if(status_req_sync_sys!=status_ack_sys) begin
            status_sys<=status_mailbox_cap;
            status_ack_sys<=status_req_sync_sys;
        end
    end

    always @(posedge I_cap_clk) begin
        if(!I_cap_rst_n) begin
            cap_enabled<=0; cap_epoch<=0; source_frame_id<=0; version_counter<=0;
            manual_request<=0; locked<=0; locked_bank<=0; locked_manual<=0;
            locked_version<=0; pending_valid<=0; pending_bank<=0; pending_manual<=0;
            pending_version<=0; pending_id<=0; pending_epoch<=0;
            capturing<=0; capture_bank<=0; capture_manual<=0;
            capture_version<=0; capture_id<=0; capture_epoch<=0;
            x_word<=0; y_line<=0; write_index<=0;
            command_seen_cap<=0; command_ack_cap<=0; reply_mailbox_cap<=0;
            command_cap<=0; command_pending_cap<=0;
        end else begin
            if(I_sof) source_frame_id<=source_frame_id+1'b1;
            if(command_req_sync_cap!=command_seen_cap) begin
                command_cap<=command_mailbox_sys;
                command_seen_cap<=command_req_sync_cap;
                command_pending_cap<=1;
            end

            // A command always gets a reply, even when a higher-priority mode
            // or key event invalidates its cached READY. Retire is idempotent.
            if(command_arrived) begin
                command_pending_cap<=0;
                command_ack_cap<=command_seen_cap;
                reply_mailbox_cap<=0;
                if(command_cap[65]==CMD_RETIRE) begin
                    if(locked && command_cap[64]==locked_bank &&
                       command_cap[63:32]==locked_version) locked<=0;
                end else if(claim_wins) begin
                    locked<=1; locked_bank<=pending_bank; locked_manual<=pending_manual;
                    locked_version<=pending_version; pending_valid<=0;
                    reply_mailbox_cap<={1'b1,pending_bank,pending_version,pending_id,
                        pending_manual,pending_epoch};
                end
            end

            if(mode_change) begin
                cap_enabled<=I_cap_enable; cap_epoch<=cap_epoch+1'b1;
                manual_request<=0; pending_valid<=0; capturing<=0;
                // The old transaction still owns its bank and sys descriptor,
                // but its manual origin must not label the new session's UI.
                locked_manual<=0;
            end else if(key_event) begin
                // Even a key coincident with SOF waits for the following SOF.
                // Repeated keys replace only the unlocked request/image.
                manual_request<=1; pending_valid<=0; capturing<=0;
            end else begin
                if(I_sof) begin
                    capturing<=start_capture;
                    x_word<=0; y_line<=0; write_index<=0;
                    if(start_capture) begin
                        capture_bank<=selected_bank; capture_manual<=manual_request;
                        capture_version<=version_counter+1'b1;
                        version_counter<=version_counter+1'b1;
                        capture_id<=source_frame_id+1'b1; capture_epoch<=cap_epoch;
                    end
                end
                if(active && I_valid) begin
                    if(!line_ok || current_y>=SRC_HEIGHT) begin
                        capturing<=0;
                    end else begin
                        if(selected) write_index<=current_index+1'b1;
                        if(I_eol) begin
                            x_word<=0;
                            if(current_y==SRC_HEIGHT-1) begin
                                capturing<=0;
                                // Include a selected final sample for STEP=4,
                                // HEIGHT=1 and other small legal geometries.
                                if(current_index+(selected ? 1 : 0)==PIXELS) begin
                                    pending_valid<=1; pending_bank<=selected_bank;
                                    pending_manual<=start_capture ? manual_request : capture_manual;
                                    pending_version<=start_capture ? version_counter+1'b1 : capture_version;
                                    pending_id<=start_capture ? source_frame_id+1'b1 : capture_id;
                                    pending_epoch<=start_capture ? cap_epoch : capture_epoch;
                                    if(start_capture ? manual_request : capture_manual) manual_request<=0;
                                end
                            end else y_line<=current_y+1'b1;
                        end else begin
                            x_word<=current_x+1'b1; y_line<=current_y;
                        end
                    end
                end
            end
        end
    end

    reg command_wait, reply_pending_sys, sys_owned, sys_started, retire_pending;
    reg release_pending;
    reg [98:0] reply_sys;
    reg [31:0] sys_version;
    reg attempted_valid, attempted_bank;
    reg [31:0] attempted_version, attempted_epoch;
    wire cached_ready=status_sys[65];
    wire cached_bank=status_sys[64];
    wire [31:0] cached_version=status_sys[63:32], cached_epoch=status_sys[31:0];
    wire already_attempted=attempted_valid && attempted_bank==cached_bank &&
        attempted_version==cached_version && attempted_epoch==cached_epoch;
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            command_mailbox_sys<=0; command_req_sys<=0; command_wait<=0;
            reply_pending_sys<=0; reply_sys<=0;
            sys_owned<=0; sys_started<=0; retire_pending<=0; sys_bank<=0; sys_version<=0;
            release_pending<=0;
            attempted_valid<=0; attempted_bank<=0; attempted_version<=0; attempted_epoch<=0;
            O_frame_ready<=0; O_frame_id<=0; O_frame_manual<=0; O_frame_epoch<=0;
        end else begin
            if(sys_owned && I_tx_busy) sys_started<=1;
            // Busy may fall during retry/wait. Once started, only release can
            // retire this image, including across OFF/ON and newer key presses.
            if(sys_owned) begin
                if(I_release) begin
                    O_frame_ready<=0; retire_pending<=1; release_pending<=1;
                end else if(!release_pending) begin
                    if(I_tx_busy) begin
                        // TX may accept the old ready on the same edge that
                        // cancellation withdraws it. Busy is visible one edge
                        // later: commit wins over an unsent automatic cancel.
                        retire_pending<=0;
                    end else if(!sys_started &&
                        (!O_mode_enabled || O_frame_epoch!=O_mode_epoch)) begin
                        O_frame_ready<=0; retire_pending<=1;
                    end
                end
            end
            if(command_wait && !reply_pending_sys && command_ack_sync_sys==command_req_sys) begin
                reply_sys<=reply_mailbox_cap;
                reply_pending_sys<=1;
            end
            if(reply_pending_sys) begin
                reply_pending_sys<=0;
                command_wait<=0;
                if(command_mailbox_sys[65]==CMD_RETIRE) begin
                    sys_owned<=0; sys_started<=0; retire_pending<=0; release_pending<=0;
                end else if(reply_sys[98]) begin
                    sys_owned<=1; sys_bank<=reply_sys[97];
                    sys_version<=reply_sys[96:65];
                    O_frame_id<=reply_sys[64:33];
                    O_frame_manual<=reply_sys[32];
                    O_frame_epoch<=reply_sys[31:0];
                    sys_started<=I_tx_busy;
                    release_pending<=I_release;
                    if(O_mode_enabled && reply_sys[31:0]==O_mode_epoch && !I_release) begin
                        O_frame_ready<=1;
                    end else begin
                        O_frame_ready<=0; retire_pending<=1;
                    end
                end
            end
            if(!command_wait) begin
                if(sys_owned && retire_pending &&
                    (release_pending || (!I_tx_busy && !sys_started))) begin
                    command_mailbox_sys<={CMD_RETIRE,sys_bank,sys_version,O_frame_epoch};
                    command_req_sys<=!command_req_sys; command_wait<=1;
                end else if(!sys_owned && !I_tx_busy && O_mode_enabled &&
                    cached_ready && cached_epoch==O_mode_epoch && !already_attempted) begin
                    command_mailbox_sys<={CMD_CLAIM,cached_bank,cached_version,cached_epoch};
                    command_req_sys<=!command_req_sys; command_wait<=1;
                    attempted_valid<=1; attempted_bank<=cached_bank;
                    attempted_version<=cached_version; attempted_epoch<=cached_epoch;
                end
            end
        end
    end
endmodule
