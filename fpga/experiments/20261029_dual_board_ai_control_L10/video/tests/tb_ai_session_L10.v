`timescale 1ns/1ps
module tb_ai_session_L10;
    reg clk=0,rst=0,enabled=0,packet=0,manual=0,fault=0;
    reg [31:0] epoch=0,transaction_epoch=0;
    reg [2:0] state=0;
    wire view_valid,result_manual,current,alarm,buzzer_n;
    always #5 clk=~clk;
    ai_session_control #(.ALARM_CYCLES(12)) dut(
        .I_clk(clk),.I_rst_n(rst),.I_mode_enabled(enabled),.I_mode_epoch(epoch),
        .I_transaction_epoch(transaction_epoch),.I_packet_valid(packet),
        .I_transaction_manual(manual),.I_status_fault(fault),.I_state(state),
        .O_view_valid(view_valid),.O_result_manual(result_manual),.O_result_current(current),
        .O_alarm_active(alarm),.O_buzzer_n(buzzer_n));
    task step;begin @(posedge clk);#1;end endtask
    task event_result;input [2:0]st;input source;integer count_before;begin
        @(negedge clk);state=st;manual=source;packet=1;count_before=dut.alarm_remaining;step;
        if(st!=2 && transaction_epoch==epoch && enabled &&
           dut.alarm_remaining!=(count_before?count_before-1:0))$fatal(1,"non-UNKNOWN changed timer");
        @(negedge clk);packet=0;
    end endtask
    integer n;
    initial begin
        repeat(3)step;rst=1;step;
        if(alarm||view_valid||!buzzer_n)$fatal(1,"reset/off");
        @(negedge clk);enabled=1;epoch=1;transaction_epoch=1;packet=1;state=2;
        #1;if(current)$fatal(1,"transition accepted before edge");
        step;if(alarm||view_valid)$fatal(1,"mode transition priority");
        @(negedge clk);packet=0;step;
        event_result(1,0);
        if(!view_valid||result_manual||alarm)$fatal(1,"registered WARN must not buzz");
        event_result(2,1);
        if(!alarm||buzzer_n||!result_manual||dut.alarm_remaining!=12)$fatal(1,"unknown onset");
        repeat(3)step;
        if(dut.alarm_remaining!=9)$fatal(1,"fixed countdown");
        event_result(3,0);
        if(!alarm)$fatal(1,"QUALITY must not cancel");
        event_result(0,0);
        if(!alarm)$fatal(1,"NO FACE must not cancel");
        event_result(1,0);
        if(!alarm)$fatal(1,"registered must not cancel");
        event_result(6,0);
        if(!alarm)$fatal(1,"fault result must not cancel");
        event_result(2,0);
        if(dut.alarm_remaining!=12)$fatal(1,"new unknown must reload");
        // Holding a decoded state (fresh or LAST) is not a new packet event.
        for(n=11;n>=0;n=n-1)begin
            step;
            if(dut.alarm_remaining!=n || alarm!=(n!=0) || buzzer_n!=(n==0))
                $fatal(1,"exact hold interval n=%0d",n);
        end
        repeat(20)step;if(alarm)$fatal(1,"history retrigger");
        event_result(2,1);@(negedge clk);enabled=0;epoch=2;packet=1;
        step;if(alarm||view_valid||result_manual)$fatal(1,"off must dominate unknown");
        @(negedge clk);packet=0;enabled=1;epoch=3;step;
        @(negedge clk);transaction_epoch=1;event_result(2,1);
        if(alarm||view_valid||result_manual||current)$fatal(1,"old epoch resurrected");
        @(negedge clk);fault=1;state=4;step;@(negedge clk);fault=0;
        if(!view_valid||alarm||result_manual)$fatal(1,"fault status is not an alarm");
        transaction_epoch=3;event_result(2,1);if(!alarm||!result_manual)$fatal(1,"new epoch result");
        @(negedge clk);rst=0;step;
        if(alarm||view_valid||result_manual||!buzzer_n)$fatal(1,"reset must stop");
        $display("PASS tb_ai_session_L10 unknown-only fixed/reload timer, mode/epoch/old/history/fault/reset");
        $finish;
    end
    initial begin #100000;$fatal(1,"timeout");end
endmodule
