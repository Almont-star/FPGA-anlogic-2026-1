`timescale 1ns/1ps
module signal_delay_equivalence_case #(
    parameter WIDTH=1280, HEIGHT=720, FRAMES=2
)(input wire clk, output reg finished=0);
    localparam WORDS=WIDTH/4;
    reg rst_n=0, valid=0, user=0;
    reg [95:0] data=0;
    wire [95:0] new_data, old_data;
    wire new_valid, old_valid, new_user, old_user;
    signal_delay #(.IMG_WIDTH(WIDTH),.IMG_HEIGHT(HEIGHT),.DATA_WIDTH(96),.DELAY_CYCLE(50)) dut (
        .I_clk(clk),.I_rst_n(rst_n),.I_tuser(user),.I_valid(valid),.I_data(data),
        .O_valid(new_valid),.O_data(new_data),.O_tuser(new_user));
    signal_delay_reference #(.IMG_WIDTH(WIDTH),.IMG_HEIGHT(HEIGHT),.DATA_WIDTH(96),.DELAY_CYCLE(50)) reference_dut (
        .I_clk(clk),.I_rst_n(rst_n),.I_tuser(user),.I_valid(valid),.I_data(data),
        .O_valid(old_valid),.O_data(old_data),.O_tuser(old_user));
    integer cycle=0, checked=0, wraps=0, overlap=0, frame, row, x;
    reg [31:0] id;
    always @(posedge clk) begin
        cycle=cycle+1;
        #1;
        if({new_valid,new_user,new_data} !== {old_valid,old_user,old_data})
            $fatal(1,"RAM equivalence width=%0d cycle=%0d data=%h/%h valid=%b/%b",
                   WIDTH,cycle,new_data,old_data,new_valid,old_valid);
        if(dut.addra !== reference_dut.addra || dut.addrb !== reference_dut.addrb)
            $fatal(1,"RAM address sequence changed width=%0d",WIDTH);
        if(rst_n && new_valid) begin
            if(^new_data===1'bx) $fatal(1,"unknown valid RAM data width=%0d",WIDTH);
            checked=checked+1;
        end
        if(rst_n && valid && dut.addra==WORDS-1) wraps=wraps+1;
        if(rst_n && valid && new_valid) overlap=overlap+1;
    end
    task blank(input integer n);
        integer t;
        begin for(t=0;t<n;t=t+1) begin @(negedge clk); valid=0; user=0; data=0; end end
    endtask
    initial begin
        // Disabled B-write port is explicit in the new production RAM.
        // Resolve the omitted inputs of the frozen old wrapper in simulation.
        force reference_dut.blk_mem_gen_awb_delay_signal_d.web=1'b0;
        force reference_dut.blk_mem_gen_awb_delay_signal_d.dib=96'd0;
        repeat(8) @(negedge clk); rst_n=1;
        for(frame=0;frame<FRAMES;frame=frame+1) begin
            blank(80);
            @(negedge clk); user=1; valid=0;
            blank(3);
            for(row=0;row<HEIGHT;row=row+1) begin
                for(x=0;x<WORDS;x=x+1) begin
                    @(negedge clk); valid=1; user=0;
                    id=frame*1000000+row*WORDS+x;
                    data={id,(32'h5a12c3e4^id),~id};
                    if(row%11==0 && (x==120 || x==250)) blank(3);
                end
                blank(100);
            end
        end
        // An independent SOF and reset also preserve address/valid behavior.
        @(negedge clk); user=1;
        blank(3);
        @(negedge clk); rst_n=0;
        blank(4); rst_n=1;
        blank(80);
        if(checked < WORDS*HEIGHT*FRAMES || wraps<HEIGHT*FRAMES || overlap<checked/2)
            $fatal(1,"RAM coverage incomplete width=%0d checked=%0d wraps=%0d overlap=%0d",WIDTH,checked,wraps,overlap);
        $display("RAM case PASS width=%0d height=%0d frames=%0d valid_beats=%0d wraps=%0d overlap=%0d",
                 WIDTH,HEIGHT,FRAMES,checked,wraps,overlap);
        finished=1;
    end
endmodule
module tb_signal_delay_equivalence;
    reg clk=0; always #5 clk=~clk;
    wire done_720p, done_1920;
    signal_delay_equivalence_case a(.clk(clk),.finished(done_720p));
    signal_delay_equivalence_case #(.WIDTH(1920),.HEIGHT(12),.FRAMES(3)) b(.clk(clk),.finished(done_1920));
    initial begin
        wait(done_720p && done_1920);
        $display("tb_signal_delay_equivalence PASS behavioral_ERAM_model 2048_to_512 two_geometries");
        $finish;
    end
endmodule
