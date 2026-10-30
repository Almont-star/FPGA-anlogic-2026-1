`timescale 1ns/1ps
module tb_ai_visible_L10;
    localparam MAIN_FRESH=2000, MAIN_DISPLAY=10000;
    reg clk=0,pixel_clk=0,rst=0;
    always #5 clk=~clk;
    always #7 pixel_clk=~pixel_clk;
    reg enabled=0,packet=0,fault=0,manual=0;
    reg [31:0] epoch=0,txn_epoch=0;
    reg [2:0] raw_state=0,perf_flags=0,control=0;
    reg [1:0] raw_identity=0;
    reg raw_warning=0;
    reg [10:0] raw_x=0,raw_width=0;
    reg [9:0] raw_y=0,raw_height=0;
    reg [31:0] raw_frame=0,raw_ms=0,perf_frame=0;
    reg [31:0] cap_cycles=0,tx_cycles=0,wait_cycles=0,interval_cycles=0;
    wire visible,result_manual,fresh,display_valid,stale,warning;
    wire [31:0] result_epoch,frame_id,inference_ms,published_perf_frame;
    wire [31:0] published_cap,published_tx,published_wait,published_interval;
    wire [2:0] state,published_flags;
    wire [1:0] identity;
    wire [10:0] bx,bw;
    wire [9:0] by,bh;
    wire [15:0] age;

    ai_visible_result #(.FRESH_CYCLES(MAIN_FRESH),.DISPLAY_CYCLES(MAIN_DISPLAY),.AGE_TICK_CYCLES(2)) dut(
        .I_clk(clk),.I_rst_n(rst),.I_mode_enabled(enabled),.I_packet_valid(packet),.I_status_fault(fault),
        .I_mode_epoch(epoch),.I_transaction_epoch(txn_epoch),.I_transaction_manual(manual),
        .I_state(raw_state),.I_identity(raw_identity),.I_warning(raw_warning),
        .I_x(raw_x),.I_y(raw_y),.I_width(raw_width),.I_height(raw_height),
        .I_frame_id(raw_frame),.I_inference_ms(raw_ms),.I_perf_frame_id(perf_frame),
        .I_capture_cycles(cap_cycles),.I_tx_cycles(tx_cycles),.I_wait_cycles(wait_cycles),.I_interval_cycles(interval_cycles),.I_perf_flags(perf_flags),
        .O_visible(visible),.O_result_manual(result_manual),.O_fresh(fresh),.O_display_valid(display_valid),.O_stale(stale),
        .O_result_epoch(result_epoch),.O_frame_id(frame_id),.O_inference_ms(inference_ms),.O_perf_frame_id(published_perf_frame),
        .O_capture_cycles(published_cap),.O_tx_cycles(published_tx),.O_wait_cycles(published_wait),.O_interval_cycles(published_interval),
        .O_perf_flags(published_flags),.O_state(state),.O_identity(identity),.O_warning(warning),
        .O_x(bx),.O_y(by),.O_width(bw),.O_height(bh),.O_age_ms(age));

    // Independent short retention instance: preserve the 2s:10s ratio, 20:100.
    // The display instance above leaves ample time for BCD and asynchronous SOF.
    ai_visible_result #(.FRESH_CYCLES(20),.DISPLAY_CYCLES(100),.AGE_TICK_CYCLES(2)) retention(
        .I_clk(clk),.I_rst_n(rst),.I_mode_enabled(enabled),.I_packet_valid(packet),.I_status_fault(fault),
        .I_mode_epoch(epoch),.I_transaction_epoch(txn_epoch),.I_transaction_manual(manual),
        .I_state(raw_state),.I_identity(raw_identity),.I_warning(raw_warning),
        .I_x(raw_x),.I_y(raw_y),.I_width(raw_width),.I_height(raw_height),
        .I_frame_id(raw_frame),.I_inference_ms(raw_ms),.I_perf_frame_id(perf_frame),
        .I_capture_cycles(cap_cycles),.I_tx_cycles(tx_cycles),.I_wait_cycles(wait_cycles),.I_interval_cycles(interval_cycles),.I_perf_flags(perf_flags));

    reg vs=0,hs=0,de=0;
    wire ov,oh,od;
    wire [23:0] pixel;
    cnn_roi_overlay #(.CONTROLLED(1)) overlay(
        .I_src_clk(clk),.I_src_rst_n(rst),.I_ai_enable(enabled),.I_mode_epoch(epoch),
        .I_control_state(control),.I_result_manual(result_manual),
        .I_fresh(fresh),.I_display_valid(display_valid),.I_stale(stale),.I_state(state),.I_identity(identity),.I_warning(warning),
        .I_x(bx),.I_y(by),.I_width(bw),.I_height(bh),.I_inference_ms(inference_ms),.I_age_ms(age),
        .I_frame_id(frame_id),.I_perf_frame_id(published_perf_frame),
        .I_capture_cycles(published_cap),.I_tx_cycles(published_tx),.I_wait_cycles(published_wait),.I_interval_cycles(published_interval),.I_perf_flags(published_flags),
        .I_clk(pixel_clk),.I_rst_n(rst),.I_vsync(vs),.I_hsync(hs),.I_de(de),.I_data(24'h123456),
        .O_vsync(ov),.O_hsync(oh),.O_de(od),.O_data(pixel));

    // Whole semantic tuples: manual,state,identity,warning,box,frame,inference.
    // Each raw producer value is distinct, so a source/field mix cannot pass.
    function [112:0] expected_tuple;
        input integer kind;
        begin
            case(kind)
                1:expected_tuple={1'b0,3'd1,2'd1,1'b0,11'd100,10'd220,11'd30,10'd40,32'd101,32'd1234};
                2:expected_tuple={1'b1,3'd2,2'd0,1'b1,11'd300,10'd224,11'd35,10'd40,32'd202,32'd5678};
                3:expected_tuple={1'b1,3'd1,2'd2,1'b1,11'd500,10'd224,11'd40,10'd40,32'd303,32'd999};
                4:expected_tuple={1'b1,3'd3,2'd0,1'b0,11'd0,10'd0,11'd0,10'd0,32'd404,32'd4242};
                5:expected_tuple={1'b1,3'd0,2'd0,1'b0,11'd0,10'd0,11'd0,10'd0,32'd505,32'd5050};
                6:expected_tuple={1'b0,3'd3,2'd0,1'b0,11'd0,10'd0,11'd0,10'd0,32'd606,32'd6060};
                7:expected_tuple={1'b0,3'd0,2'd0,1'b0,11'd0,10'd0,11'd0,10'd0,32'd707,32'd7070};
                default:expected_tuple=0;
            endcase
        end
    endfunction
    function integer kind_for_frame;
        input [31:0] fid;
        begin
            case(fid)
                101:kind_for_frame=1;202:kind_for_frame=2;303:kind_for_frame=3;404:kind_for_frame=4;
                505:kind_for_frame=5;606:kind_for_frame=6;707:kind_for_frame=7;
                default:kind_for_frame=0;
            endcase
        end
    endfunction
    function [19:0] expected_bcd;
        input integer kind;
        begin
            case(kind)
                1:expected_bcd=20'h01234;2:expected_bcd=20'h05678;3:expected_bcd=20'h00999;
                4:expected_bcd=20'h04242;5:expected_bcd=20'h05050;6:expected_bcd=20'h06060;7:expected_bcd=20'h07070;
                default:expected_bcd=0;
            endcase
        end
    endfunction
    wire [112:0] visible_tuple={result_manual,state,identity,warning,bx,by,bw,bh,frame_id,inference_ms};
    wire [80:0] pixel_body={overlay.result_manual,overlay.state,overlay.identity,overlay.warning,
        overlay.bx,overlay.by,overlay.bw,overlay.bh,overlay.result_frame};
    integer checks=0,pixel_commits=0,normal_publications=0;
    integer kind_seen;
    reg [321:0] previous_display=0;
    reg previous_vs=0,previous_request=0;

    task check_hidden;
        begin
            checks=checks+1;
            if({visible,result_epoch,result_manual,fresh,display_valid,stale,state,identity,warning,bx,by,bw,bh,
                frame_id,inference_ms,age,published_perf_frame,published_flags,published_cap,published_tx,published_wait,published_interval}!==0)
                $fatal(1,"unapproved/disabled/epoch-mismatched outputs leaked");
        end
    endtask
    task check_perf;
        input [31:0] fid,pfid,cap_v,tx_v,wait_v,interval_v;
        input [2:0] flags_v;
        begin
            if(flags_v[0] && (pfid!==fid || cap_v!==(fid^32'h55aa00ff) || tx_v!==fid+10 || wait_v!==fid+20 || interval_v!==fid+30))
                $fatal(1,"wrong frame/epoch/raw timing attached to frame %0d",fid);
        end
    endtask
    // Check every source edge, including edges that a final-value check misses.
    always @(posedge clk)begin
        #1;
        if(rst)begin
            if(!enabled || (visible && result_epoch!=epoch))check_hidden;
            if(visible && frame_id!=0)begin
                kind_seen=kind_for_frame(frame_id);
                if(kind_seen==0)$fatal(1,"unexpected visible frame %0d",frame_id);
                if((fresh || display_valid || (state!=1 && state!=2)) && visible_tuple!==expected_tuple(kind_seen))
                    $fatal(1,"torn visible source/state/box/frame/inference frame=%0d",frame_id);
                check_perf(frame_id,published_perf_frame,published_cap,published_tx,published_wait,published_interval,published_flags);
            end
            if(visible && frame_id==0)begin
                if((state!=4 && state!=6) || {result_manual,identity,warning,bx,by,bw,bh,inference_ms,published_flags,published_perf_frame,published_cap,published_tx,published_wait,published_interval}!==0)
                    $fatal(1,"fault snapshot contains raw face/source/performance");
            end
            if(overlay.request_toggle!=previous_request)normal_publications=normal_publications+1;
        end
        previous_request=overlay.request_toggle;
    end
    always @(posedge pixel_clk)begin
        #1;
        if(rst)begin
            if(overlay.displayed!==previous_display)begin
                if(!(vs && !previous_vs))$fatal(1,"pixel tuple changed outside SOF");
                pixel_commits=pixel_commits+1;
            end
            if(ov!==vs || oh!==hs || od!==de)$fatal(1,"overlay video timing");
            if(overlay.result_frame!=0)begin
                if(overlay.result_epoch!==overlay.display_epoch)$fatal(1,"old epoch pixel result");
                // Allow the documented expiry clear of identity/box; the raw
                // producer can never change the approved source/frame/BCD.
                if(overlay.fresh || overlay.display_valid || (overlay.state!=1 && overlay.state!=2))begin
                    if(pixel_body!==(expected_tuple(kind_for_frame(overlay.result_frame))>>32) ||
                       overlay.infer_digits!==expected_bcd(kind_for_frame(overlay.result_frame)))
                        $fatal(1,"torn tuple entered pixel mailbox frame=%0d manual=%0d state=%0d",overlay.result_frame,overlay.result_manual,overlay.state);
                end
                check_perf(overlay.result_frame,overlay.perf_frame,overlay.cap_cycles,overlay.tx_cycles,overlay.wait_cycles,overlay.interval_cycles,overlay.perf_flags);
            end
        end
        previous_display=overlay.displayed;previous_vs=vs;
    end
    task step;begin @(posedge clk);#2;end endtask
    task tick;begin @(negedge clk);step;end endtask
    task sof;begin
        @(negedge pixel_clk);vs=1;repeat(2)@(negedge pixel_clk);vs=0;repeat(4)@(negedge pixel_clk);
    end endtask
    task flush_overlay;integer i;begin
        for(i=0;i<3;i=i+1)begin repeat(65)@(negedge clk);repeat(5)@(negedge pixel_clk);sof;end
    end endtask
    task reset_all;begin
        @(negedge clk);rst=0;enabled=0;packet=0;fault=0;epoch=0;txn_epoch=0;perf_flags=0;control=0;
        repeat(4)@(negedge pixel_clk);repeat(4)@(negedge clk);rst=1;step;check_hidden;
        @(negedge clk);enabled=1;epoch=1;step;check_hidden;tick;
    end endtask
    task load_raw;
        input integer kind;
        begin
            {manual,raw_state,raw_identity,raw_warning,raw_x,raw_y,raw_width,raw_height,raw_frame,raw_ms}=expected_tuple(kind);
        end
    endtask
    task check_record;
        input integer kind;
        begin
            checks=checks+1;
            if(!visible || result_epoch!==epoch || visible_tuple!==expected_tuple(kind))$fatal(1,"record %0d not atomically approved",kind);
        end
    endtask
    task commit;
        input integer kind;
        begin
            @(negedge clk);load_raw(kind);txn_epoch=epoch;packet=1;fault=0;perf_flags=0;
            step;check_record(kind);
            if(!fresh || stale || age || display_valid!==((raw_state==1)||(raw_state==2)) || published_flags)
                $fatal(1,"new record flags/age/performance reset");
        end
    endtask
    task drive_perf;
        input [31:0] fid;
        begin
            perf_frame=fid;perf_flags=3;
            cap_cycles=fid^32'h55aa00ff;tx_cycles=fid+10;wait_cycles=fid+20;interval_cycles=fid+30;
        end
    endtask
    task late_perf;begin
        // The result was consumed one edge ago; TX metadata is now available.
        @(negedge clk);packet=0;drive_perf(raw_frame);step;
        if(published_flags!==3 || published_perf_frame!==raw_frame)$fatal(1,"one-cycle-late TX perf not attached");
        check_perf(frame_id,published_perf_frame,published_cap,published_tx,published_wait,published_interval,published_flags);
    end endtask
    task check_pixel;
        input integer kind;
        begin
            checks=checks+1;
            if(!overlay.display_enable || pixel_body!==(expected_tuple(kind)>>32) || overlay.infer_digits!==expected_bcd(kind))
                $fatal(1,"pixel did not receive complete expected record %0d got frame=%0d",kind,overlay.result_frame);
        end
    endtask
    task sample;
        input [10:0] sx;
        input [9:0] sy;
        input [23:0] want;
        begin
            // Existing overlay tests use coordinate forcing only to sample a
            // pixel. Neither CDC, mode nor result registers are forced here.
            @(negedge pixel_clk);force overlay.x=sx;force overlay.y=sy;de=1;hs=1;
            @(posedge pixel_clk);#2;
            if(pixel!==want)$fatal(1,"pixel %0d,%0d got %h expected %h",sx,sy,pixel,want);
            @(negedge pixel_clk);de=0;hs=0;release overlay.x;release overlay.y;
        end
    endtask
    task old_packet;
        input integer retained_kind;
        reg [2:0] retained_fault_state;
        begin
            retained_fault_state=state;
            @(negedge clk);load_raw(2);txn_epoch=epoch-2;packet=1;fault=0;drive_perf(202);
            step;
            if(retained_kind!=0)check_record(retained_kind);
            else if(!visible || state!==retained_fault_state || frame_id || display_valid || warning || bw || published_flags)
                $fatal(1,"rejected old packet overwrote visible fault");
            @(negedge clk);packet=0;
            // Leave all rejected raw fields high, and let raw metadata mutate.
            repeat(3)begin raw_ms=raw_ms+1;cap_cycles=32'hdeadbeef;step;@(negedge clk);end
        end
    endtask

    integer phase,n,k;
    reg [31:0] held_epoch;
    reg [15:0] previous_age;
    initial begin
        reset_all;
        // Original visible face persists while raw RX drains an old epoch.
        commit(1);late_perf;flush_overlay;check_pixel(1);sample(100,220,24'h20ff40);
        @(negedge clk);epoch=3;#1;check_hidden;step;check_hidden;tick;
        @(negedge clk);fault=1;packet=0;raw_state=6;
        raw_identity=3;raw_warning=1;raw_x=777;raw_width=88;raw_frame=999;raw_ms=99999;drive_perf(0);
        step;
        if(!visible || state!==6 || frame_id || result_manual || bw || published_flags)$fatal(1,"fault was not sanitized");
        @(negedge clk);fault=0;
        old_packet(0);flush_overlay;
        if(overlay.state!==6 || overlay.result_frame || overlay.display_valid || overlay.perf_flags || overlay.result_manual)
            $fatal(1,"old RX packet reached fault pixels");
        sample(300,224,24'h123456);
        @(negedge clk);fault=1;raw_state=4;drive_perf(0);step;
        if(!visible || state!==4 || frame_id || result_manual || bw || published_flags)$fatal(1,"MODEL fault was not sanitized");
        @(negedge clk);fault=0;txn_epoch=epoch;step;
        if(published_flags || published_perf_frame || published_cap)$fatal(1,"fault attached perf despite not being a packet record");
        old_packet(0);flush_overlay;
        if(overlay.state!==4 || overlay.result_frame || overlay.display_valid || overlay.perf_flags ||
           overlay.status_text!=="AI MODEL ERROR                ")$fatal(1,"old RX packet replaced MODEL fault pixels");
        commit(3);late_perf;old_packet(3);flush_overlay;check_pixel(3);sample(500,224,24'hff3030);

        // Perf must attach only to the independently committed frame and epoch.
        commit(1);
        @(negedge clk);packet=0;drive_perf(101);perf_flags=0;cap_cycles=32'hbad00000;step;
        if(published_flags || published_cap)$fatal(1,"perf without valid flag attached");
        @(negedge clk);packet=0;drive_perf(202);step;
        if(published_flags || published_cap)$fatal(1,"wrong frame perf attached");
        @(negedge clk);drive_perf(101);txn_epoch=epoch-2;step;
        if(published_flags || published_cap)$fatal(1,"wrong epoch perf attached");
        @(negedge clk);txn_epoch=epoch;step;
        if(published_flags!==3 || published_perf_frame!==101)$fatal(1,"matching delayed perf missing");
        @(negedge clk);drive_perf(202);cap_cycles=32'hbad00001;step;
        if(published_flags!==3 || published_perf_frame!==101)$fatal(1,"wrong perf erased approved timing");
        check_perf(frame_id,published_perf_frame,published_cap,published_tx,published_wait,published_interval,published_flags);
        @(negedge clk);drive_perf(101);cap_cycles=32'hbad00002;txn_epoch=epoch+100;step;
        if(published_flags!==3 || published_perf_frame!==101)$fatal(1,"wrong epoch erased approved timing");
        check_perf(frame_id,published_perf_frame,published_cap,published_tx,published_wait,published_interval,published_flags);
        @(negedge clk);txn_epoch=epoch;perf_flags=0;step;
        if(published_flags!==3 || published_perf_frame!==101)$fatal(1,"invalid metadata erased approved timing");
        check_perf(frame_id,published_perf_frame,published_cap,published_tx,published_wait,published_interval,published_flags);

        // Every normal form, including known WARN and non-face KEY results.
        for(k=1;k<=7;k=k+1)begin
            commit(k);late_perf;flush_overlay;check_record(k);check_pixel(k);
        end

        // Epoch changes must hide outputs combinationally before any sys edge.
        commit(1);late_perf;
        @(negedge clk);epoch=epoch+2;load_raw(2);txn_epoch=epoch-2;packet=1;
        #1;check_hidden;
        if(!dut.has_record)$fatal(1,"fixture missed combinational record_epoch gate");
        step;check_hidden;
        @(negedge clk);packet=0;repeat(25)tick;check_hidden;flush_overlay;
        if(overlay.display_valid || overlay.fresh || overlay.perf_flags)$fatal(1,"mode/old packet revived pixels");

        // Mode priority also rejects a packet already tagged with the new epoch.
        @(negedge clk);epoch=epoch+2;txn_epoch=epoch;load_raw(2);packet=1;
        #1;check_hidden;step;check_hidden;
        @(negedge clk);packet=0;repeat(25)tick;check_hidden;
        commit(2);late_perf;check_record(2);

        // Producer NBA updates: mode and packet change together after the edge.
        // At #1 has_record is still the old record; its exposed fields must be 0.
        @(posedge clk);epoch<=epoch+2;txn_epoch<=epoch;packet<=1;
        #2;check_hidden;
        if(!dut.has_record)$fatal(1,"NBA fixture did not retain old record until consumer edge");
        step;check_hidden;
        @(negedge clk);packet=0;repeat(25)tick;check_hidden;

        commit(2);late_perf;
        @(negedge clk);enabled=0;epoch=epoch+1;packet=1;
        #1;check_hidden;step;check_hidden;
        @(negedge clk);packet=0;enabled=1;epoch=epoch+1;
        #1;check_hidden;step;check_hidden;repeat(25)tick;check_hidden;
        flush_overlay;
        if(overlay.status_text!=="AI WAIT                       " || overlay.display_valid || overlay.perf_flags)
            $fatal(1,"OFF/ON resurrected unchanged raw RX payload");

        // All 17 BCD shift phases, plus the idle conversion-start edge.
        // AUTO is an actual displayed result before each KEY replacement.
        for(phase=0;phase<18;phase=phase+1)begin
            commit(1);late_perf;control=2;flush_overlay;check_pixel(1);
            if(overlay.source_text!=="SRC:AUTO                      ")$fatal(1,"queued request relabeled old AUTO");
            if(phase<17)wait(overlay.digit_busy && overlay.digit_step==phase);
            else wait(!overlay.digit_busy);
            commit(phase%2==0?4:5);late_perf;
            flush_overlay;check_pixel(phase%2==0?4:5);
            if(overlay.source_text!=="SRC:KEY                       " || overlay.display_valid || overlay.warning || overlay.bw)
                $fatal(1,"KEY QUALITY/NOFACE source or geometry torn at BCD phase %0d",phase);
            sample(100,220,24'h123456);sample(88,186,24'hffff40);
        end

        // Exact short boundary/age checks, independent of overlay throughput.
        reset_all;commit(3);
        for(n=1;n<=110;n=n+1)begin
            @(negedge clk);packet=0;perf_flags=0;
            if(n==7)begin load_raw(2);txn_epoch=epoch+100;packet=1;end
            step;
            checks=checks+1;
            if(retention.O_age_ms!==n/2 || retention.O_fresh!==(n<20) ||
               retention.O_display_valid!==(n<100) || retention.O_stale!==((n>=20)&&(n<100)))
                $fatal(1,"retention boundary/age n=%0d fresh=%0d valid=%0d stale=%0d age=%0d",n,retention.O_fresh,retention.O_display_valid,retention.O_stale,retention.O_age_ms);
            if(n<100)begin
                if(!retention.O_result_manual || retention.O_identity!==2 || !retention.O_warning || retention.O_x!==500 || retention.O_frame_id!==303)
                    $fatal(1,"fresh/LAST tuple changed after rejected raw packet");
            end else if({retention.O_identity,retention.O_warning,retention.O_x,retention.O_y,retention.O_width,retention.O_height}!==0)
                $fatal(1,"10s scaled expiry did not clear face geometry");
            if(retention.O_frame_id!==303 || !retention.O_result_manual || retention.O_state!==1 || retention.O_inference_ms!==999)
                $fatal(1,"retention rewrote approved source/frame/inference on raw update or expiry");
        end
        // Feed approved matching performance only; the rejected raw tuple stays
        // nonzero, so the pixel result must continue to be the retained KEY face.
        @(negedge clk);packet=0;txn_epoch=epoch;drive_perf(303);step;
        flush_overlay;check_pixel(3);
        wait(!fresh && stale);flush_overlay;
        if(overlay.status_text!=="LAST wangyao                  " || !overlay.result_manual)$fatal(1,"LAST/source did not reach pixels");
        sample(500,224,24'hffbf00);sample(500,216,24'h123456);
        wait(!display_valid);flush_overlay;
        if(overlay.display_valid || overlay.stale || overlay.identity || overlay.bw || overlay.status_text!=="AI WAIT                       ")
            $fatal(1,"expiry clear did not reach pixels");
        sample(500,224,24'h123456);
        repeat(131100)@(negedge clk);
        if(retention.O_age_ms!==16'hffff || age!==16'hffff)$fatal(1,"receive age did not saturate");
        previous_age=age;repeat(5)tick;if(age!==previous_age)$fatal(1,"saturated age wrapped");
        @(negedge clk);rst=0;step;check_hidden;
        if(pixel_commits<40 || normal_publications<50)$fatal(1,"insufficient real mailbox/pixel coverage");
        $display("PASS tb_ai_visible_L10 checks=%0d pixel_commits=%0d normal_publications=%0d: rejected raw/fault/face, atomic KEY/AUTO forms, combo/NBA epoch priority, delayed/wrong perf, 18 BCD phases, fresh/LAST/expiry/age saturation",checks,pixel_commits,normal_publications);
        $finish;
    end
    initial begin #10000000;$fatal(1,"tb_ai_visible_L10 watchdog phase=%0d frame=%0d epoch=%0d",phase,frame_id,epoch);end
endmodule
