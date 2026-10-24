`timescale 1ns/1ps
// Actual AWB RTL + original vendor divider; RAM uses a documented stand-in.
module tb_awb_equivalence;
    reg clk=0; always #5 clk=~clk;
    reg rst_n=0, valid=0, user=0, last=0, ready=1;
    reg [95:0] data=0;
    wire [95:0] new_data, old_data;
    wire new_valid, old_valid, new_user, old_user, new_last, old_last, new_ready, old_ready;
    awb #(.IMG_WIDTH(1280),.IMG_HEIGHT(6)) dut (
        .I_clk(clk),.I_rst_n(rst_n),.I_tvalid(valid),.I_tuser(user),.I_tlast(last),.I_tdata(data),
        .I_tready(new_ready),.O_tvalid(new_valid),.O_tuser(new_user),.O_tlast(new_last),
        .O_tdata(new_data),.O_tready(ready));
    awb_reference #(.IMG_WIDTH(1280),.IMG_HEIGHT(6)) reference_dut (
        .I_clk(clk),.I_rst_n(rst_n),.I_tvalid(valid),.I_tuser(user),.I_tlast(last),.I_tdata(data),
        .I_tready(old_ready),.O_tvalid(old_valid),.O_tuser(old_user),.O_tlast(old_last),
        .O_tdata(old_data),.O_tready(ready));
    integer cycle=0, compared_beats=0, frame, row, word, k;
    integer seed=32'h6a109f2b;
    always @(posedge clk) begin
        cycle=cycle+1;
        #1;
        if({new_valid,new_user,new_last,new_ready,new_data} !==
           {old_valid,old_user,old_last,old_ready,old_data})
            $fatal(1,"AWB stream mismatch cycle=%0d valid=%b/%b rgb=%h/%h",
                   cycle,new_valid,old_valid,new_data,old_data);
        if(rst_n && new_valid) begin
            if(^new_data === 1'bx) $fatal(1,"unknown AWB valid pixel cycle=%0d",cycle);
            compared_beats=compared_beats+1;
        end
        if(rst_n && {dut.in_r_r1,dut.in_b_r1} !==
                    {reference_dut.in_r_r1,reference_dut.in_b_r1})
            $fatal(1,"AWB gain update differs cycle=%0d",cycle);
    end
    task blank(input integer n);
        integer t;
        begin
            for(t=0;t<n;t=t+1) begin
                @(negedge clk); valid=0; user=0; last=0; data=0; ready=(t%3!=0);
            end
        end
    endtask
    task send_frame(input integer style);
        begin
            blank(80);
            @(negedge clk); user=1; valid=0; ready=1;
            blank(3);
            for(row=0;row<6;row=row+1) begin
                for(word=0;word<320;word=word+1) begin
                    @(negedge clk); valid=1; user=0; last=(word==319); ready=1;
                    data={$random(seed),$random(seed),$random(seed)};
                    case(style)
                        0: data[23:0]={8'(word+row),8'(word*3+row),8'(word*7-row)};
                        1: data[23:0]=24'h00ff01;
                        2: data[23:0]=(word%2==0) ? 24'hffffff : 24'h010101;
                        default: data[23:0]=24'h4080c0;
                    endcase
                    if(word==120 || word==220) blank(3);
                end
                blank(96);
            end
        end
    endtask
    initial begin
        // The original wrapper omits unused B-write inputs. Resolve them to
        // the disabled state in this harness; leaving web=Z poisons the vendor
        // RAM model and would make an all-X "equivalence" test meaningless.
        force dut.signal_delay_d.blk_mem_gen_awb_delay_signal_d.web=1'b0;
        force dut.signal_delay_d.blk_mem_gen_awb_delay_signal_d.dib=96'd0;
        force reference_dut.signal_delay_d.blk_mem_gen_awb_delay_signal_d.web=1'b0;
        force reference_dut.signal_delay_d.blk_mem_gen_awb_delay_signal_d.dib=96'd0;
        repeat(8) @(negedge clk); rst_n=1;
        for(frame=0;frame<3;frame=frame+1) send_frame(frame);
        // In-flight reset: output-only divider reset and frame gain reset must agree.
        @(negedge clk); valid=1; user=1; data={4{24'h00ff00}};
        for(k=0;k<100;k=k+1) begin @(negedge clk); user=0; end
        @(negedge clk); rst_n=0; valid=0;
        repeat(4) @(negedge clk); rst_n=1;
        send_frame(3);
        blank(120);
        if(compared_beats<7600) $fatal(1,"AWB stream coverage incomplete");
        $display("tb_awb_equivalence PASS cycles=%0d valid_beats=%0d four_lanes frames=4 bubbles/SOF/reset",cycle,compared_beats);
        $finish;
    end
endmodule
