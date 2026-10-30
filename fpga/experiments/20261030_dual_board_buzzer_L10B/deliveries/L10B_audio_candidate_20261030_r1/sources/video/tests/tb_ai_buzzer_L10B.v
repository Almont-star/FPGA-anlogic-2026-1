`timescale 1ns/1ps
module tb_ai_buzzer_L10B;
    reg clk=0,rst=0,enabled=0,packet=0,legacy_n=1;
    reg [31:0] epoch=0,transaction_epoch=0;
    reg [2:0] state=0;
    wire alarm,buzzer_n;
    always #10 clk=~clk; // Production 50 MHz.
    ai_session_control #(.ALARM_CYCLES(150000)) session(
        .I_clk(clk),.I_rst_n(rst),.I_mode_enabled(enabled),
        .I_mode_epoch(epoch),.I_transaction_epoch(transaction_epoch),
        .I_packet_valid(packet),.I_transaction_manual(1'b0),.I_status_fault(1'b0),
        .I_state(state),.O_view_valid(),.O_result_manual(),.O_result_current(),
        .O_alarm_active(alarm),.O_buzzer_n());
    ai_buzzer_driver driver(.I_clk(clk),.I_rst_n(rst),.I_alarm_active(alarm),
        .I_legacy_buzzer_n(legacy_n),.O_buzzer_n(buzzer_n));

    integer ticks=0,edges=0,last_edge=0,first_edge=0,n,remaining;
    reg previous=1,monitor=0;
    always @(posedge clk)begin
        #1;ticks=ticks+1;
        if(monitor && alarm)begin
            if(buzzer_n!==0 && buzzer_n!==1)$fatal(1,"unknown buzzer output");
            if(buzzer_n!=previous)begin
                if(edges==0)first_edge=ticks;
                else if(ticks-last_edge!=12500)
                    $fatal(1,"tone half-period %0d, expected 12500",ticks-last_edge);
                last_edge=ticks;edges=edges+1;
            end
            previous=buzzer_n;
        end
    end
    task step;begin @(posedge clk);#2;end endtask
    task result;input [2:0] value;begin
        @(negedge clk);packet=1;state=value;step;
        @(negedge clk);packet=0;
    end endtask
    initial begin
        repeat(3)step;
        legacy_n=0;#1;if(!buzzer_n)$fatal(1,"reset must mute even legacy");
        @(negedge clk);rst=1;step;
        if(buzzer_n)$fatal(1,"legacy low must pass through outside AI alarm");
        legacy_n=1;#1;if(!buzzer_n)$fatal(1,"legacy high must pass through");
        enabled=1;epoch=1;transaction_epoch=1;step;step;
        result(1);repeat(50)step;if(alarm||!buzzer_n)$fatal(1,"registered must be silent");
        result(2);
        if(!alarm||buzzer_n)$fatal(1,"UNKNOWN onset must drive low immediately");
        previous=0;last_edge=ticks;monitor=1;
        repeat(37500)step;
        if(edges!=3 || first_edge!=last_edge-25000)$fatal(1,"tone edge count");
        // A simultaneous legacy DC request may not suppress the audio carrier.
        legacy_n=0;repeat(25000)step;
        if(edges!=5)$fatal(1,"legacy flattened AI tone");
        result(2);if(session.alarm_remaining!=150000)$fatal(1,"new UNKNOWN must reload envelope");
        // Reloading the envelope must not restart the carrier's phase.
        repeat(25000)step;if(edges!=7)$fatal(1,"reload distorted carrier");
        result(3);remaining=session.alarm_remaining;
        repeat(1000)step;
        if(session.alarm_remaining!=remaining-1000)$fatal(1,"QUALITY changed alarm duration");
        // The retained UNKNOWN level, without a packet event, cannot renew it.
        state=2;
        while(alarm)step;
        monitor=0;
        if(buzzer_n)$fatal(1,"legacy output must resume after envelope ends");
        legacy_n=1;#1;if(!buzzer_n)$fatal(1,"idle mute");
        repeat(25000)step;if(alarm||!buzzer_n)$fatal(1,"history retriggered alarm");
        result(2);repeat(13000)step;
        @(negedge clk);enabled=0;epoch=2;step;
        if(alarm||!buzzer_n)$fatal(1,"mode off must mute");
        enabled=1;epoch=3;transaction_epoch=1;step;step;
        result(2);if(alarm||!buzzer_n)$fatal(1,"old epoch must stay silent");
        transaction_epoch=3;result(2);repeat(10)step;
        @(negedge clk);rst=0;#1;if(!buzzer_n)$fatal(1,"reset must mute immediately");
        step;if(alarm||!buzzer_n)$fatal(1,"reset must clear envelope");
        $display("PASS tb_ai_buzzer_L10B 50MHz/2kHz/50pct, envelope reload, no legacy masking, off/reset, old epoch");
        $finish;
    end
    initial begin #10000000;$fatal(1,"timeout");end
endmodule
