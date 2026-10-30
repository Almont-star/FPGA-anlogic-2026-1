`timescale 1ns/1ps
module tb_ai_snapshot_control_L10;
    localparam SW=32, SH=16, STEP=8, W=SW/STEP, H=SH/STEP, BYTES=W*H*3;
    reg cap_clk=0, clk=0, cap_rst=0, rst=0, enable=0, key=0;
    reg [95:0] rgb=0;
    reg valid=0, sof=0, eol=0, release_frame=0, tx_busy=0;
    reg [15:0] addr=0;
    wire [7:0] data;
    wire ready, manual, mode;
    wire [31:0] id, epoch, mode_epoch;
    wire [2:0] control_state;
    integer cap_half=5, sys_half=7, phase=2;
    integer sent_id=0, checks=0, n, a, b, c, old_id, old_epoch, old_version;
    integer ack_count=0, nack_count=0, captures=0, publications=0;
    integer retire_commands=0, race_retire_base;
    reg late_start_arm=0, late_start_fired=0, race_status_req;
    reg old_bank;
    reg [31:0] previous_id, previous_epoch;
    reg previous_manual, previous_ready;
    reg [65:0] held_command;
    reg [100:0] held_status;
    reg command_held=0, status_held=0;

    ai_snapshot_control #(.SRC_WIDTH(SW),.SRC_HEIGHT(SH),.STEP(STEP)) dut(
        .I_cap_clk(cap_clk),.I_cap_rst_n(cap_rst),.I_cap_enable(enable),.I_manual_press(key),
        .I_rgb(rgb),.I_valid(valid),.I_sof(sof),.I_eol(eol),
        .I_clk(clk),.I_rst_n(rst),.I_release(release_frame),.I_tx_busy(tx_busy),
        .I_read_addr(addr),.O_read_data(data),.O_frame_ready(ready),.O_frame_id(id),
        .O_frame_manual(manual),.O_frame_epoch(epoch),.O_mode_enabled(mode),
        .O_mode_epoch(mode_epoch),.O_control_state(control_state));

    initial begin
        if($value$plusargs("CAP_HALF=%d",cap_half)) begin end
        forever #(cap_half) cap_clk=~cap_clk;
    end
    initial begin
        if($value$plusargs("SYS_HALF=%d",sys_half)) begin end
        if($value$plusargs("PHASE=%d",phase)) begin end
        #(phase);
        forever #(sys_half) clk=~clk;
    end
    initial begin #2000000; $fatal(1,"watchdog"); end

    task check;
        input condition;
        input [511:0] message;
        begin
            checks=checks+1;
            if(!condition) $fatal(1,"%0s at %0t id=%0d epoch=%0d state=%0d",message,$time,id,epoch,control_state);
        end
    endtask
    task settle;
        input integer cycles;
        integer k;
        begin for(k=0;k<cycles;k=k+1) @(negedge clk); end
    endtask
    task mode_set;
        input value;
        begin
            @(negedge cap_clk); enable=value;
            settle(50);
            check(mode===value,"coherent mode mirror");
            check(mode_epoch===dut.cap_epoch,"coherent epoch mirror");
        end
    endtask
    task press;
        begin
            @(negedge cap_clk); key=1;
            @(negedge cap_clk); key=0;
        end
    endtask
    task reset_all;
        begin
            @(negedge cap_clk);
            cap_rst=0; rst=0; enable=0; key=0;
            valid=0; sof=0; eol=0; tx_busy=0; release_frame=0;
            settle(12);
            @(negedge cap_clk); cap_rst=1; rst=1; sent_id=0;
            settle(25);
            check(!ready && !mode && mode_epoch==0,"reset clears ownership/control");
            check(!dut.locked && !dut.pending_valid && !dut.capturing,"reset cap state");
        end
    endtask
    function [23:0] pixel;
        input integer seed, x, y;
        reg [7:0] r, g, blue;
        begin
            r=seed+y; g=seed+x+64; blue=seed+x+y+128;
            pixel={r,g,blue};
        end
    endfunction
    function [7:0] expected_byte;
        input integer seed, byte_addr;
        integer p, x, y;
        reg [23:0] value;
        begin
            p=byte_addr/3; x=(p%W)*(STEP/4); y=(p/W)*STEP;
            value=pixel(seed,x,y);
            case(byte_addr%3)
                0:expected_byte=value[23:16];
                1:expected_byte=value[15:8];
                2:expected_byte=value[7:0];
            endcase
        end
    endfunction
    // bad=1 early EOL, 2 missing EOL, 3 truncated, 4 premature new SOF.
    // Gaps exercise valid-qualified counters; every lane except lane zero is a trap.
    task frame;
        input integer seed, bad;
        integer x,y;
        begin
            sent_id=sent_id+1;
            for(y=0;y<((bad==3) ? 6 : SH);y=y+1) begin
                for(x=0;x<SW/4;x=x+1) begin
                    @(negedge cap_clk);
                    valid=1; sof=(x==0 && y==0) || (bad==4 && x==3 && y==4);
                    eol=x==SW/4-1;
                    if(bad==1 && y==3 && x==2) eol=1;
                    if(bad==2 && y==5 && x==SW/4-1) eol=0;
                    rgb={72'hfefdfcfbfaf9f8f7f6,pixel(seed,x,y)};
                    if(bad==4 && x==3 && y==4) sent_id=sent_id+1;
                    if((x+y)%5==2) begin
                        @(negedge cap_clk); valid=0; sof=0; eol=0;
                    end
                end
            end
            @(negedge cap_clk); valid=0; sof=0; eol=0;
        end
    endtask
    task wait_image;
        input integer want_id, want_manual;
        integer t;
        begin
            t=0;
            while((!ready || id!=want_id) && t<300) begin settle(1); t=t+1; end
            check(ready && id==want_id,"claimed expected SOF frame id");
            check(manual==want_manual,"manual descriptor");
            check(epoch==mode_epoch,"image epoch");
            check(dut.locked && dut.sys_owned,"ready requires cap ACK lock");
        end
    endtask
    task read_image;
        input integer seed;
        integer i;
        begin
            for(i=0;i<BYTES;i=i+1) begin
                @(negedge clk); addr=i;
                // Exactly one synchronous RAM edge, matching old snapshot.
                @(posedge clk); #1;
                check(data===expected_byte(seed,i),"RAM byte/read latency mismatch");
            end
            @(negedge clk); addr=BYTES;
            @(posedge clk); #1; check(data===0,"read range guard");
        end
    endtask
    task retire;
        begin
            @(negedge clk); release_frame=1; tx_busy=0;
            @(negedge clk); release_frame=0;
        end
    endtask
    task mark_started;
        begin @(negedge clk); tx_busy=1; settle(8); end
    endtask

    // Synchronous TX with only an enable gate: it can consume old ready on
    // the edge core sees a new epoch. Busy changes by NBA, like image_frame_tx.
    always @(posedge clk) begin
        if(rst && late_start_arm && ready && mode && epoch!=mode_epoch && !tx_busy) begin
            tx_busy<=1;
            late_start_fired<=1;
            late_start_arm<=0;
        end
    end

    // Assertions operate on ownership, rather than a model of the RTL FSM.
    always @(posedge cap_clk) if(cap_rst) begin
        // Equality must be known true; an X in either side is a failure.
        check((dut.cap_enabled==dut.cap_epoch[0])===1'b1,"cap enable/epoch parity invariant");
        check((dut.status_mailbox_cap[100]==dut.status_mailbox_cap[68])===1'b1,
            "held status enable/epoch0 parity invariant");
        check((dut.status_sys[100]==dut.status_sys[68])===1'b1,
            "received status enable/epoch0 parity invariant");
        if(dut.ram_write_en && dut.locked)
            check(dut.selected_bank!=dut.locked_bank,"write touched LOCKED RAM");
        if(dut.start_capture) begin
            captures=captures+1;
            if(!dut.manual_request) check(!dut.locked && !dut.tx_busy_sync_cap,"automatic prefetch while busy");
        end
        if(dut.command_arrived && dut.command_cap[65]==0) begin
            if(dut.claim_wins) ack_count=ack_count+1;
            else nack_count=nack_count+1;
        end
        if(dut.command_arrived && dut.command_cap[65]==1) retire_commands=retire_commands+1;
        if(status_held) check(dut.status_mailbox_cap===held_status,"status payload changed before ACK");
        status_held=dut.status_req_cap!=dut.status_ack_sync_cap;
        held_status=dut.status_mailbox_cap;
    end
    always @(negedge clk) begin
        if(!rst) begin previous_ready=0; command_held=0; end
        else begin
            check((mode==mode_epoch[0])===1'b1,"sys mode enable/epoch0 parity invariant");
            if(previous_ready && ready) begin
                check(id===previous_id && epoch===previous_epoch && manual===previous_manual,"locked descriptor changed");
            end
            if(ready && !previous_ready) publications=publications+1;
            previous_ready=ready; previous_id=id; previous_epoch=epoch; previous_manual=manual;
            if(command_held) check(dut.command_mailbox_sys===held_command,"command payload changed before ACK");
            command_held=dut.command_wait;
            held_command=dut.command_mailbox_sys;
        end
    end

    initial begin
        reset_all;
        frame(1,0); settle(30); check(!ready,"disabled capture");
        press; frame(2,0); settle(30); check(!ready,"disabled key ignored");
        mode_set(1); check(mode_epoch==1,"first mode epoch");
        frame(10,0); a=sent_id; wait_image(a,0); read_image(10); mark_started;
        old_version=dut.version_counter;
        frame(20,0); frame(21,0); settle(25);
        check(dut.version_counter==old_version && !dut.pending_valid,"AUTO does not prefetch old frames");
        read_image(10);

        // Keys during a locked automatic transaction use the other RAM.
        press; frame(30,0); b=sent_id; settle(30);
        check(dut.pending_valid && dut.pending_manual,"manual queued while busy");
        check(control_state==2,"KEY_QUEUED");
        read_image(10);
        press; frame(40,0); c=sent_id; settle(30);
        check(dut.pending_id==c && dut.pending_id!=b,"latest key replaces unlocked pending");
        read_image(10); retire; wait_image(c,1); read_image(40); mark_started;
        settle(30); check(control_state==3,"KEY_RUNNING");

        // Locked manual data survives new captures, busy falling, OFF/ON, retry.
        press; settle(30); check(control_state==1,"new key shows CAPTURE over RUNNING");
        fork
            frame(50,0);
            begin repeat(4) read_image(40); end
        join
        settle(25);
        check(control_state==2,"new pending shows QUEUED over RUNNING");
        read_image(40);
        old_epoch=epoch; old_bank=dut.locked_bank;
        @(negedge clk); tx_busy=0; settle(12);
        mode_set(0); check(ready && id==c && epoch==old_epoch,"started transaction survives modeoff");
        check(control_state===3'd0,"OFF clears old manual scheduling UI");
        check(manual===1'b1 && dut.locked && dut.locked_bank===old_bank,
            "OFF preserves old manual transaction descriptor and bank");
        read_image(40);
        check(!dut.pending_valid && !dut.manual_request,"off clears unsubmitted manual");
        mode_set(1); check(mode_epoch==old_epoch+2,"off/on increments every mode edge");
        check(control_state===3'd0,"new session starts AUTO/WAIT while old manual drains");
        check(ready && id==c && epoch==old_epoch && manual===1'b1 &&
            dut.locked && dut.locked_bank===old_bank,"ON preserves old manual descriptor and bank");
        read_image(40); retire; settle(70);
        check(!ready && !dut.pending_valid,"old epoch never resurrects");
        frame(60,0); a=sent_id; wait_image(a,0); read_image(60);

        // A claim not yet accepted by TX must be canceled on modeoff.
        mode_set(0); settle(40);
        check(!ready && !dut.locked && !dut.sys_owned,"unstarted claim released on off");
        mode_set(1);
        press; settle(30); check(control_state==1,"KEY_CAPTURE");
        frame(70,1); settle(30); check(!ready && dut.manual_request,"early EOL not published; key retained");
        frame(71,2); settle(30); check(!ready && dut.manual_request,"missing EOL not published");
        frame(72,3); settle(30); check(!ready && dut.manual_request,"truncated frame not published");
        frame(73,4); settle(30); check(!ready && dut.manual_request,"premature SOF not published");
        frame(74,0); a=sent_id; wait_image(a,1); read_image(74); mark_started;

        // Key during an unfinished manual capture restarts at the next SOF.
        press; frame(80,3); press; frame(81,0); b=sent_id; settle(30);
        read_image(74); retire; wait_image(b,1); read_image(81); mark_started;
        mode_set(0); retire; settle(60); mode_set(1);

        // Real claim race: prevent sys from claiming READY, then allow it and
        // put K1 on the precise cap execution edge. No force of internal RTL.
        @(negedge clk); tx_busy=1; settle(15);
        press; frame(90,0); settle(35);
        check(dut.pending_valid && !ready,"race fixture READY cached");
        old_version=dut.pending_version;
        @(negedge clk); tx_busy=0;
        wait(dut.command_pending_cap);
        @(negedge cap_clk); key=1;
        @(negedge cap_clk); key=0;
        settle(35);
        check(!ready && !dut.locked && dut.manual_request,"K1 wins claim race");
        check(!dut.reply_mailbox_cap[98],"stale claim receives NACK");
        frame(91,0); a=sent_id; wait_image(a,1); read_image(91); mark_started;
        check(dut.locked_version!=old_version,"replacement gets a new version");
        mode_set(0); retire; settle(60); mode_set(1);

        // Mode change has priority over both a key and an executing claim.
        @(negedge clk); tx_busy=1; settle(12);
        press; frame(100,0); settle(35);
        @(negedge clk); tx_busy=0;
        wait(dut.command_pending_cap);
        @(negedge cap_clk); enable=0; key=1;
        @(negedge cap_clk); key=0;
        settle(60);
        check(!ready && !dut.locked && !dut.manual_request && !dut.pending_valid,"mode wins key/claim race");
        check(!dut.reply_mailbox_cap[98],"mode race NACK");

        // OFF/ON faster than mailbox roundtrip still produces a fresh epoch.
        old_epoch=mode_epoch;
        @(negedge cap_clk); enable=1;
        @(negedge cap_clk); enable=0;
        @(negedge cap_clk); enable=1;
        settle(80);
        check(mode && mode_epoch==old_epoch+3,"fast mode changes coherent epoch");
        frame(110,0); a=sent_id; wait_image(a,0); read_image(110); mark_started;

        // Reset while one bank is locked and the other is pending.
        press; frame(120,0); settle(25);
        reset_all; mode_set(1); frame(130,0); wait_image(1,0); read_image(130);

        // Force OFF/ON to coalesce behind a newly published status request.
        // sys observes enabled=1 with a new epoch, while old ready is still
        // asserted. The independent TX model commits on that cancellation edge.
        settle(80);
        check(!tx_busy && !dut.sys_started && dut.sys_owned,"late-start race fixture unstarted lock");
        check(dut.status_req_cap==dut.status_ack_sync_cap,"late-start fixture status idle");
        old_epoch=mode_epoch; a=id; race_retire_base=retire_commands;
        race_status_req=dut.status_req_cap;
        @(negedge clk); late_start_arm=1;
        press;
        wait(dut.status_req_cap!=race_status_req);
        @(negedge cap_clk); enable=0;
        @(negedge cap_clk); enable=1;
        n=0;
        while(!late_start_fired && n<300) begin settle(1); n=n+1; end
        check(late_start_fired,"TX accepted ready on epoch cancellation edge");
        settle(60);
        check(mode && mode_epoch==old_epoch+2,"late-start sees enabled new epoch");
        check(!ready && dut.sys_owned && dut.sys_started && dut.locked,"late commit preserves withdrawn-ready lock");
        check(id==a && epoch==old_epoch && !dut.retire_pending,"late commit cancels unsent retire only");
        check(retire_commands==race_retire_base,"late commit never sends automatic retire");
        fork
            begin press; frame(140,0); end
            begin repeat(4) read_image(130); end
        join
        check(dut.pending_valid && dut.locked,"late commit allows other-bank manual capture");
        read_image(130);
        @(negedge clk); tx_busy=0;
        settle(60);
        frame(141,0); read_image(130);
        check(dut.sys_owned && dut.sys_started && dut.locked,"retry gap cannot revive automatic cancel");
        check(retire_commands==race_retire_base,"retry gap never retires committed lock");

        // A genuine release must remain effective while O_busy is still high
        // (TX WAIT_RELEASE), unlike an automatic unstarted cancellation.
        mode_set(0);
        @(negedge clk); tx_busy=1; release_frame=1;
        @(negedge clk); release_frame=0;
        settle(80);
        check(!dut.sys_owned && !dut.locked,"explicit release retires even with TX busy high");
        check(retire_commands==race_retire_base+1,"one explicit release command");
        @(negedge clk); tx_busy=0;
        check(nack_count>=2,"claim race coverage");
        check(ack_count>=8,"claim ACK coverage");
        $display("PASS tb_ai_snapshot_control_L10 cap_half=%0d sys_half=%0d phase=%0d checks=%0d ACK=%0d NACK=%0d captures=%0d publications=%0d",cap_half,sys_half,phase,checks,ack_count,nack_count,captures,publications);
        $finish;
    end
endmodule
