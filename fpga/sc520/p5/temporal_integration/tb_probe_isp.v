`timescale 1ns/1ps
module tb_probe_isp;
    localparam W=1280,H=720,G=320;
    reg clk=0,rst=0,valid=0,user=0,last=0;
    reg [39:0] raw=0;
    reg [9:0] dest=0;
    reg [2:0] choose=0;
    wire [127:0] data;
    wire ov,ou,ol,ready;
    wire [2:0] select;
    always #5 clk=~clk;
    isp_top dut(.axi4s_video_aclk(clk),.I_rst_n(rst),
        .I_tlast(last),.I_tuser(user),.I_tdata(raw),.I_tvalid(valid),.I_tdest(dest),
        .O_tready(1'b1),.I_mode(2'd0),.I_preset(2'd0),.I_style(3'd0),.I_enhance(1'b0),
        .I_probe(choose),.O_probe(select),.O_tdata(data),.O_tvalid(ov),.O_tuser(ou),.O_tlast(ol),.I_tready(ready));
    reg [95:0] stable_image[0:G*H-1];
    integer f,y,g,n,cycle=0,rgb_count=0,packed_count=0,frame_rgb=0,frame_packed=0;
    integer stable_checks=0,rgb_gold_checks=0,fixed_checks=0,bypass_checks=0,source_checks=0;
    integer auto_checks=0,auto_nonunity_checks=0,awb_boundary_checks=0;
    integer filter_enabled_pixels=0,filter_bypassed_pixels=0;
    integer run=0,line_count=0,frame_lines=0,frame_users=0,pack_phase=0,unknown_warmup=0;
    integer current_mode=0,current_frame=-1;
    reg [95:0] previous_data=0;
    reg [127:0] want_packed;
    reg want_valid,prev_rgb_valid=0;
    reg [95:0] bypass_q0=0,bypass_q1=0;
    reg [2:0] bypass_meta0=0,bypass_meta1=0;
    reg fixed_selected=0,fixed_output_frame=0;
    reg [19:0] expected_gain_r=20'h10000,expected_gain_b=20'h10000;
    function [23:0] pixel_gold;
        input integer x,y;
        reg [7:0] gray;
        begin
            gray=8+8*(x/128);pixel_gold={gray,gray,gray};
            if(y>=128 && y<384)begin
                case(x/320)
                    0:pixel_gold=24'h684036;1:pixel_gold=24'h36683a;
                    2:pixel_gold=24'h384068;default:pixel_gold=24'h787878;
                endcase
            end else if(y>=384)begin
                gray=40+8*(x/128)+4*((y%256)/64);pixel_gold={gray,gray,gray};
            end
        end
    endfunction
    integer temporal_checks=0;
    reg [159:0] ts;
    always @(posedge clk) begin
      if(rst && (current_frame==2 || current_frame==3)) begin
        for(integer st=0;st<5;st=st+1) begin
          if(dut.O_noise_publish[st]) begin
            ts=dut.O_noise_snapshot[st*160+:160];
            if(!ts[136] || ts[146:137]!=128 || ts[151:147]!=5'b00111)
              $fatal(1,"Temporal native guards stage%0d frame%0d snapshot%h",st,current_frame,ts);
            for(integer ch=0;ch<4;ch=ch+1) begin
              if(ts[ch*30+10+:10]!=0 || ts[ch*30+20+:10]!=0)
                $fatal(1,"Static T4 temporal noise stage%0d channel%0d D%0d X%0d",st,ch,ts[ch*30+10+:10],ts[ch*30+20+:10]);
            end
            temporal_checks=temporal_checks+1;
          end
        end
      end
    end
    reg [95:0] want_rgb;
    always @(posedge clk)begin
        cycle=cycle+1;
        // Check the actual 96-to-128 block with an independent byte grouping.
        want_packed=0;want_valid=0;
        if(rst && dut.xt_O_tvalid)begin
            case(pack_phase)
                1:begin want_valid=1;want_packed={previous_data,dut.xt_O_tdata[95:64]};end
                2:begin want_valid=1;want_packed={previous_data[63:0],dut.xt_O_tdata[95:32]};end
                3:begin want_valid=1;want_packed={previous_data[31:0],dut.xt_O_tdata};end
            endcase
            pack_phase=(pack_phase+1)%4;previous_data=dut.xt_O_tdata;
        end else pack_phase=0;
        if(!rst)begin
            bypass_q0<=0;bypass_q1<=0;bypass_meta0<=0;bypass_meta1<=0;
            fixed_selected<=0;fixed_output_frame<=0;
            expected_gain_r<=20'h10000;expected_gain_b<=20'h10000;
        end
        else begin
            bypass_q0<=dut.awb_O_tvalid ? dut.awb_O_tdata:96'd0;
            bypass_q1<=bypass_q0;
            bypass_meta0<={dut.awb_O_tuser,dut.awb_O_tlast,dut.awb_O_tvalid};
            bypass_meta1<=bypass_meta0;
            // Input mode is selected before the native delayed data begins.
            // The current frame's pair must be applied only at the BRAM SOF.
            if(dut.u_awb.I_tuser)
                fixed_selected<=current_mode==2 || current_mode==4 || current_mode==7;
            if(dut.u_awb.I_tuser_r0)begin
                fixed_output_frame<=fixed_selected;
                expected_gain_r<=dut.u_awb.selected_r;
                expected_gain_b<=dut.u_awb.selected_b;
                awb_boundary_checks=awb_boundary_checks+1;
            end
        end
        // RGB injection itself is combinational on the real delayed flags.
        if(rst)begin
            if({dut.u_awb.I_tdata,dut.u_awb.I_tvalid,dut.u_awb.I_tuser,dut.u_awb.I_tlast} !==
               {dut.pre_tone_data,dut.pre_tone_valid,dut.pre_tone_user,dut.pre_tone_last})
                $fatal(1,"pre-tone filter is not connected before AWB");
            if(dut.u_awb.I_fixed_gain !== (select==2 || select==4 || select==7))
                $fatal(1,"P5 fixed gain mode routing");
            if(dut.pre_tone_valid)begin
                if(dut.u_pre_tone_denoise.bypass_frame !== (current_mode==6 || current_mode==7))
                    $fatal(1,"P5 filter bypass mode routing");
                if(current_mode==6 || current_mode==7)filter_bypassed_pixels=filter_bypassed_pixels+4;
                else filter_enabled_pixels=filter_enabled_pixels+4;
            end
            if({dut.probe_rgb_user,dut.probe_rgb_last,dut.probe_rgb_valid} !==
               {dut.tone_O_tuser,dut.tone_O_tlast,dut.tone_O_tvalid})$fatal(1,"probe RGB flags");
            if(dut.probe_rgb_user)begin rgb_count=0;frame_users=frame_users+1;end
            if(dut.probe_rgb_valid)begin
                if(current_frame>0 && ^dut.probe_rgb===1'bx)$fatal(1,"unknown RGB after warmup");
                if(current_frame==0 && ^dut.probe_rgb===1'bx)unknown_warmup=unknown_warmup+1;
                if(current_frame==1)stable_image[rgb_count]=dut.probe_rgb;
                if(current_frame==2)begin
                    if(dut.probe_rgb!==stable_image[rgb_count])$fatal(1,"static synthetic RAW changes between repeated frames at %0d",rgb_count);
                    stable_checks=stable_checks+4;
                end
                if(current_mode==3)begin
                    for(integer k=0;k<4;k=k+1)want_rgb[k*24+:24]=pixel_gold((rgb_count%G)*4+k,rgb_count/G);
                    if(dut.probe_rgb!==want_rgb)$fatal(1,"posttone RGB source gold mismatch index%0d actual%h want%h",rgb_count,dut.probe_rgb,want_rgb);
                    rgb_gold_checks=rgb_gold_checks+4;
                end
                rgb_count=rgb_count+1;frame_rgb=frame_rgb+1;run=run+1;
            end
            if(prev_rgb_valid && !dut.probe_rgb_valid)begin
                if(current_frame<4 && run!=G)$fatal(1,"real ISP line length %0d",run);
                frame_lines=frame_lines+1;line_count=line_count+1;run=0;
            end
            prev_rgb_valid=dut.probe_rgb_valid;
            if(dut.u_awb.valid_d1)begin
                if(dut.u_awb.in_r_r1!==expected_gain_r || dut.u_awb.in_b_r1!==expected_gain_b)
                    $fatal(1,"AWB gain pair changed within output frame");
                if(fixed_output_frame)begin
                    if(dut.u_awb.in_r_r1!==20'h10000 || dut.u_awb.in_b_r1!==20'h10000)$fatal(1,"fixed AWB is not unity");
                    fixed_checks=fixed_checks+4;
                end else begin
                    auto_checks=auto_checks+4;
                    if(dut.u_awb.in_r_r1!==20'h10000 || dut.u_awb.in_b_r1!==20'h10000)
                        auto_nonunity_checks=auto_nonunity_checks+4;
                end
            end
            if(valid)begin
                if(select!==current_mode[2:0])$fatal(1,"midframe requested mode leaked");
                if(current_mode!=1 && current_mode!=4 && dut.probe_raw!==raw)$fatal(1,"live RAW modified by source");
                source_checks=source_checks+4;
            end
        end
        #1;
        if(rst)begin
            if(ov!==want_valid || (want_valid && data!==want_packed))$fatal(1,"DDR pack mismatch cycle%0d",cycle);
            if(ov)begin packed_count=packed_count+1;frame_packed=frame_packed+1;end
            if(current_mode==5 && dut.tone_bypass_d1)begin
                if(dut.probe_rgb!==bypass_q1 ||
                    {dut.probe_rgb_user,dut.probe_rgb_last,dut.probe_rgb_valid}!==bypass_meta1)$fatal(1,"tone bypass data/flags misaligned");
                if(dut.probe_rgb_valid)bypass_checks=bypass_checks+4;
            end
        end
    end
    task idle;
        input integer ticks;
        begin repeat(ticks)begin @(negedge clk);valid=0;user=0;last=0;raw=40'hffffffffff;end end
    endtask
    task start;
        input integer selection,index;
        begin
            idle(600);
            current_mode=selection;current_frame=index;
            frame_rgb=0;frame_packed=0;frame_lines=0;frame_users=0;
            @(negedge clk);choose=selection;valid=0;user=1;last=0;
            idle(6);
        end
    endtask
    task row;
        input integer row_index;
        begin
            for(g=0;g<G;g=g+1)begin
                @(negedge clk);valid=1;user=0;last=g==G-1;dest=row_index;
                // Live source varies, proving modes1/3/4 replace it rather than
                // accidentally replaying a held constant sensor input.
                for(n=0;n<4;n=n+1)raw[n*10+:10]=75+((g*4+n+row_index+cycle)%24);
                choose=(current_mode+1+g/71)%7;
                if(g%4==3)idle(1);
            end
            idle(72);
        end
    endtask
    initial begin
        idle(12);rst=1;idle(6);
        // Full native repetition uses fixed AWB, because automatic frame
        // adaptation intentionally changes successive frames. Auto math and
        // convergence are independently checked by frame_awb_tests.
        for(f=0;f<4;f=f+1)begin
            start(f==3?3:4,f);
            for(y=0;y<H;y=y+1)row(y);
            idle(700);
            if(frame_rgb!=G*H || frame_packed!=W*H*3/16 || frame_lines!=H || frame_users!=1)
                $fatal(1,"native geometry mode%0d RGB%0d DDR%0d lines%0d users%0d",current_mode,frame_rgb,frame_packed,frame_lines,frame_users);
        end
        // Real fixed-gain and tone-bypass switching at frame markers. Short
        // sections avoid repeating the native raster test for these controls.
        start(4,4);for(y=0;y<8;y=y+1)row(y);idle(700);
        start(2,5);for(y=0;y<8;y=y+1)row(y);idle(700);
        start(5,6);for(y=0;y<8;y=y+1)row(y);idle(700);
        start(6,7);for(y=0;y<8;y=y+1)row(y);idle(700);
        start(7,8);for(y=0;y<8;y=y+1)row(y);idle(700);
        if(stable_checks!=W*H || rgb_gold_checks!=W*H || fixed_checks<8*W || bypass_checks<4*W)
            $fatal(1,"insufficient checks stable%0d gold%0d fixed%0d bypass%0d",stable_checks,rgb_gold_checks,fixed_checks,bypass_checks);
        if(auto_checks<W*H || auto_nonunity_checks<W*H || awb_boundary_checks!=9)
            $fatal(1,"insufficient frame AWB coverage auto%0d nonunity%0d boundaries%0d",auto_checks,auto_nonunity_checks,awb_boundary_checks);
        if(temporal_checks!=10)$fatal(1,"missing temporal native snapshots %0d",temporal_checks);
        if(filter_bypassed_pixels!=16*W || filter_enabled_pixels<W*H*4)
            $fatal(1,"P5 filter insufficient mode coverage");
        $display("P5 pre-tone filter enabled_pixels%0d bypass_pixels%0d",filter_enabled_pixels,filter_bypassed_pixels);
        $display("Temporal native monitors PASS snapshots=%0d",temporal_checks);
        $display("tb_probe_isp PASS native_frames4 native_pixels3686400 repeated_RGB_pixels%0d synthetic_RGB_gold_pixels%0d fixedAWB_pixels%0d bypass_pixels%0d source_pixels%0d DDR_words%0d warmup_Xbeats%0d",stable_checks,rgb_gold_checks,fixed_checks,bypass_checks,source_checks,packed_count,unknown_warmup);
        $display("P3_AWB frame_boundaries%0d auto_pixels%0d nonunity_auto_pixels%0d repeated_RAW_mode4 gain_math_independent_frame_awb_tests",awb_boundary_checks,auto_checks,auto_nonunity_checks);
        $finish;
    end
    initial begin #150000000;$fatal(1,"timeout");end
endmodule
