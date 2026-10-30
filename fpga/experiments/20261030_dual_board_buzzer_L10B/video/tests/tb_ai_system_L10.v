`timescale 1ns/1ps
// Real snapshot, GPIO sender/receiver, image v2 and authenticated result v4.
// The peer emits prepared result packets; it does not claim to simulate a CNN.
module tb_ai_system_L10;
    reg clk=0,cap=0,peer=0,rst=0,enable=0,key=0;
    always #5 clk=~clk;
    always #7.3 cap=~cap;
    always #6.1 peer=~peer;
    reg [95:0] rgb=0;
    reg valid=0,sof=0,eol=0,uart=1;
    wire ready,release_frame,busy,mode_on,frame_manual;
    wire [31:0] frame_id,frame_epoch,mode_epoch;
    wire [2:0] control_state;
    wire [15:0] addr;
    wire [7:0] data,link_data;
    wire req,ack,good,error,accept,cancel;
    wire [31:0] good_count,retries,expected_id,expected_crc;
    wire result_valid,update,fresh,view_valid,result_manual,current,alarm,buzzer_n;
    wire [31:0] result_id;
    wire [31:0] result_ms,perf_id,cap_cycles,tx_cycles,wait_cycles,interval_cycles;
    wire [2:0] perf_flags;
    wire [10:0] result_x,result_w;
    wire [9:0] result_y,result_h;
    wire [2:0] result_state;
    wire [1:0] identity;
    wire warning;
    reg legacy_buzzer_n=1;
    wire board_buzzer_n;
    ai_buzzer_driver buzzer_driver(
        .I_clk(clk),.I_rst_n(rst),.I_alarm_active(alarm),
        .I_legacy_buzzer_n(legacy_buzzer_n),.O_buzzer_n(board_buzzer_n));
    ai_snapshot_control #(.SRC_WIDTH(32),.SRC_HEIGHT(16),.STEP(8)) snapshot(
        .I_cap_clk(cap),.I_cap_rst_n(rst),.I_cap_enable(enable),.I_manual_press(key),
        .I_rgb(rgb),.I_valid(valid),.I_sof(sof),.I_eol(eol),
        .I_clk(clk),.I_rst_n(rst),.I_release(release_frame),.I_tx_busy(busy),
        .I_read_addr(addr),.O_read_data(data),.O_frame_ready(ready),.O_frame_id(frame_id),
        .O_frame_manual(frame_manual),.O_frame_epoch(frame_epoch),
        .O_mode_enabled(mode_on),.O_mode_epoch(mode_epoch),.O_control_state(control_state));
    image_frame_tx #(.WIDTH(4),.HEIGHT(2),.SRC_WIDTH(32),.SRC_HEIGHT(16),.BLOCK_BYTES(8),
        .CONTROLLED(1),.UART_BIT_CYCLES(8),.BYTE_TIMEOUT_CYCLES(800),
        .RESPONSE_TIMEOUT_CYCLES(30000),.RETRY_CYCLES(80)) tx(
        .I_clk(clk),.I_rst_n(rst),.I_submit_enable(mode_on && frame_epoch==mode_epoch),.I_frame_ready(ready),
        .I_frame_id(frame_id),.O_release(release_frame),.O_read_addr(addr),.I_read_data(data),
        .O_link_data(link_data),.O_link_req(req),.I_link_ack(ack),.I_link_return(uart),
        .O_busy(busy),.O_good_pulse(good),.O_error_pulse(error),.O_good_count(good_count),
        .O_retry_count(retries),.O_result_frame_id(expected_id),.O_result_accept(accept),
        .O_result_cancel(cancel),.O_result_pixel_crc(expected_crc),
        .I_result_valid(result_valid),.I_result_frame_id(result_id),
        .O_perf_frame_id(perf_id),.O_capture_cycles(cap_cycles),.O_tx_cycles(tx_cycles),
        .O_wait_cycles(wait_cycles),.O_interval_cycles(interval_cycles),.O_perf_flags(perf_flags));
    cnn_result_rx #(.UART_BIT_CYCLES(8),.FRESH_CYCLES(100000),
        .DISPLAY_CYCLES(500000),.PACKET_TIMEOUT_CYCLES(200)) rx(
        .I_clk(clk),.I_rst_n(rst),.I_uart(uart),.I_result_accept(accept),.I_result_cancel(cancel),
        .I_link_error(error),.I_result_frame_id(expected_id),.I_result_pixel_crc(expected_crc),
        .O_update(update),.O_fresh(fresh),.O_packet_valid(result_valid),.O_state(result_state),
        .O_identity(identity),.O_warning(warning),.O_frame_id(result_id),.O_inference_ms(result_ms),
        .O_x(result_x),.O_y(result_y),.O_width(result_w),.O_height(result_h));
    wire status_fault=update && !result_valid &&
        ((fresh && (result_state==4 || result_state==6)) ||
         (result_state==5 && frame_epoch==mode_epoch));
    ai_session_control #(.ALARM_CYCLES(100000)) session(
        .I_clk(clk),.I_rst_n(rst),.I_mode_enabled(mode_on),.I_mode_epoch(mode_epoch),
        .I_transaction_epoch(frame_epoch),.I_packet_valid(result_valid),
        .I_transaction_manual(frame_manual),.I_status_fault(status_fault),.I_state(result_state),
        .O_view_valid(),.O_result_manual(),.O_result_current(current),
        .O_alarm_active(alarm),.O_buzzer_n(buzzer_n));
    ai_visible_result #(.FRESH_CYCLES(100000),.DISPLAY_CYCLES(500000),.AGE_TICK_CYCLES(10)) visible(
        .I_clk(clk),.I_rst_n(rst),.I_mode_enabled(mode_on),.I_mode_epoch(mode_epoch),
        .I_transaction_epoch(frame_epoch),.I_transaction_manual(frame_manual),
        .I_packet_valid(result_valid),.I_status_fault(status_fault),.I_state(result_state),
        .I_identity(identity),.I_warning(warning),.I_x(result_x),.I_y(result_y),
        .I_width(result_w),.I_height(result_h),.I_frame_id(result_id),.I_inference_ms(result_ms),
        .I_perf_frame_id(perf_id),.I_capture_cycles(cap_cycles),.I_tx_cycles(tx_cycles),
        .I_wait_cycles(wait_cycles),.I_interval_cycles(interval_cycles),.I_perf_flags(perf_flags),
        .O_visible(view_valid),.O_result_manual(result_manual));
    wire [7:0] peer_data;
    wire peer_valid,peer_fault;
    wire [15:0] peer_count,peer_bad;
    wire [31:0] peer_id,peer_crc;
    gpio_byte_rx #(.TIMEOUT_CYCLES(800)) peer_byte(
        .I_clk(peer),.I_rst_n(rst),.I_link_data(link_data),.I_link_req(req),.O_link_ack(ack),
        .O_data(peer_data),.O_valid(peer_valid),.I_ready(1'b1),.O_fault(peer_fault));
    image_frame_rx #(.WIDTH(4),.HEIGHT(2),.SRC_WIDTH(32),.SRC_HEIGHT(16),
        .BLOCK_BYTES(8),.GAP_TIMEOUT_CYCLES(2000)) image(
        .I_clk(peer),.I_rst_n(rst),.I_data(peer_data),.I_valid(peer_valid),.I_fault(peer_fault),
        .I_read_addr(5'd0),.O_frame_id(peer_id),.O_pixel_crc(peer_crc),
        .O_good_count(peer_count),.O_bad_count(peer_bad));
    integer commits=0,eligible=0,captures=0;
    always @(posedge clk)begin
        if(result_valid)commits=commits+1;
        if(current)eligible=eligible+1;
    end
    task camera_frame;input [7:0]seed;integer y,x;reg [23:0]pixel;begin
        for(y=0;y<16;y=y+1)for(x=0;x<8;x=x+1)begin
            @(negedge cap);valid=1;sof=(x==0 && y==0);eol=(x==7);
            pixel={seed,8'(y*8+x),seed^8'ha5};rgb={4{pixel}};
        end
        @(negedge cap);valid=0;sof=0;eol=0;captures=captures+1;
        repeat(8)@(negedge cap);
    end endtask
    task press;begin @(negedge cap);key=1;@(negedge cap);key=0;end endtask
    task wait_count;input integer wanted;integer cycles;begin
        cycles=0;
        while(peer_count<wanted && cycles<40000)begin @(negedge clk);cycles=cycles+1;end
        if(peer_count!=wanted || peer_bad)$fatal(1,"peer frame timeout/bad wanted=%0d got=%0d bad=%0d",wanted,peer_count,peer_bad);
        wait(tx.state==10);repeat(5)@(negedge clk);
    end endtask
    task check_pixels;input [7:0]seed;integer i,x,y;reg [7:0]want,got;begin
        for(i=0;i<24;i=i+1)begin
            x=(i/3)%4;y=(i/3)/4;
            case(i%3)0:want=seed;1:want=8'(y*64+x*2);default:want=seed^8'ha5;endcase
            got=image.published_bank?image.memory1[i]:image.memory0[i];
            if(got!==want)$fatal(1,"bank/pixel tear byte=%0d got=%h want=%h",i,got,want);
        end
    end endtask
    reg [7:0] packet[0:39];
    reg [15:0] crc;
    integer i,j;
    function [15:0] crc16;input [15:0]c;input [7:0]b;reg [15:0]v;integer n;begin
        v=c^{b,8'b0};for(n=0;n<8;n=n+1)v=v[15]?(v<<1)^16'h1021:v<<1;crc16=v;
    end endfunction
    task uart_byte;input [7:0]value;begin
        @(negedge clk);uart=0;repeat(8)@(negedge clk);
        for(j=0;j<8;j=j+1)begin uart=value[j];repeat(8)@(negedge clk);end
        uart=1;repeat(8)@(negedge clk);
    end endtask
    task reply_ack;input [31:0]fid;begin
        for(i=0;i<16;i=i+1)packet[i]=0;
        packet[0]=8'hd3;packet[1]=8'h91;packet[2]=2;packet[3]=7;
        packet[4]=fid;packet[5]=fid>>8;packet[6]=fid>>16;packet[7]=fid>>24;
        packet[8]=24;packet[10]=1;
        crc=16'hffff;for(i=2;i<14;i=i+1)crc=crc16(crc,packet[i]);
        packet[14]=crc>>8;packet[15]=crc;
        for(i=0;i<16;i=i+1)uart_byte(packet[i]);repeat(8)@(negedge clk);
    end endtask
    task reply_result;input [31:0]fid,pixcrc;input [2:0]state;input bad_crc;begin
        for(i=0;i<40;i=i+1)packet[i]=0;
        packet[0]=8'hd3;packet[1]=8'ha4;packet[2]=4;packet[3]=40;packet[4]=state;packet[7]=1;
        if(state==1)begin packet[5]=2;packet[6]=1;end
        if(state==2)packet[6]=1;
        if(state==1||state==2)begin packet[12]=10;packet[14]=10;packet[16]=20;packet[18]=20;end
        packet[8]=fid;packet[9]=fid>>8;packet[10]=fid>>16;packet[11]=fid>>24;
        packet[32]=pixcrc;packet[33]=pixcrc>>8;packet[34]=pixcrc>>16;packet[35]=pixcrc>>24;packet[36]=1;
        crc=16'hffff;for(i=2;i<38;i=i+1)crc=crc16(crc,packet[i]);
        packet[38]=crc>>8;packet[39]=crc^(bad_crc?8'd1:8'd0);
        for(i=0;i<40;i=i+1)uart_byte(packet[i]);repeat(8)@(negedge clk);
    end endtask
    task reply_fault;input [2:0]state;input bad_crc;begin
        for(i=0;i<40;i=i+1)packet[i]=0;
        packet[0]=8'hd3;packet[1]=8'ha4;packet[2]=4;packet[3]=40;
        packet[4]=state;packet[7]=8'h80;packet[36]=1;
        crc=16'hffff;for(i=2;i<38;i=i+1)crc=crc16(crc,packet[i]);
        packet[38]=crc>>8;packet[39]=crc^(bad_crc?8'd1:8'd0);
        for(i=0;i<40;i=i+1)uart_byte(packet[i]);repeat(8)@(negedge clk);
    end endtask
    reg [31:0] first_id,first_crc,manual_id,manual_crc,old_id,old_crc;
    integer old_eligible,old_commits,count_before;
    reg [31:0] remaining;
    initial begin
        repeat(5)@(negedge clk);rst=1;repeat(20)@(negedge clk);
        camera_frame(8'd1);press;repeat(100)@(negedge clk);
        if(peer_count||ready||mode_on||alarm)$fatal(1,"disabled default submitted work");
        @(negedge cap);enable=1;wait(mode_on);repeat(15)@(negedge cap);
        camera_frame(8'd11);wait_count(1);first_id=peer_id;first_crc=peer_crc;check_pixels(11);
        if(frame_manual)$fatal(1,"automatic source tag");
        press;camera_frame(22);repeat(100)@(negedge clk);
        press;camera_frame(33);repeat(100)@(negedge clk);
        // The old frame must be retransmitted unchanged, despite pending replacements.
        wait_count(2);if(peer_id!=first_id||peer_crc!=first_crc)$fatal(1,"active retry changed");check_pixels(11);
        reply_ack(first_id);reply_result(first_id,first_crc,1,0);
        if(alarm||!view_valid||result_manual)$fatal(1,"registered/source/alarm");
        wait_count(3);manual_id=peer_id;manual_crc=peer_crc;check_pixels(33);
        if(!frame_manual||manual_id!=captures)$fatal(1,"manual latest/priority FID=%0d capture=%0d",manual_id,captures);
        reply_ack(manual_id);old_commits=commits;
        reply_result(manual_id+1,manual_crc,2,0);
        reply_result(manual_id,manual_crc^1,2,0);
        reply_result(manual_id,manual_crc,2,1);
        if(alarm||commits!=old_commits)$fatal(1,"bad/wrong transaction buzzed");
        reply_result(manual_id,manual_crc,2,0);
        if(!alarm||board_buzzer_n||!result_manual)$fatal(1,"new manual unknown did not buzz");
        remaining=session.alarm_remaining;old_commits=commits;
        reply_result(manual_id,manual_crc,2,0);
        if(commits!=old_commits||session.alarm_remaining>=remaining)$fatal(1,"duplicate restarted alarm");
        camera_frame(44);wait_count(4);old_id=peer_id;old_crc=peer_crc;check_pixels(44);
        @(negedge cap);enable=0;wait(!mode_on);repeat(10)@(negedge clk);
        if(alarm||view_valid||!board_buzzer_n)$fatal(1,"off did not clear view/alarm");
        camera_frame(55);
        @(negedge cap);enable=1;wait(mode_on);repeat(10)@(negedge cap);
        press;camera_frame(66);old_eligible=eligible;
        reply_ack(old_id);
        reply_fault(6,1);
        if(view_valid||alarm)$fatal(1,"bad CRC global fault became visible");
        reply_fault(4,0);
        if(!view_valid||visible.O_state!=4||visible.O_identity||visible.O_width||alarm)
            $fatal(1,"authenticated global model fault did not clear identity");
        reply_result(old_id,old_crc,2,0);
        if(alarm||!view_valid||visible.O_state!=4||visible.O_identity||visible.O_width||eligible!=old_eligible)
            $fatal(1,"old epoch result overwrote approved fault/buzzed after reenable");
        wait_count(5);manual_id=peer_id;manual_crc=peer_crc;check_pixels(66);
        if(!frame_manual||frame_epoch!=mode_epoch)$fatal(1,"new epoch request tag");
        reply_ack(manual_id);reply_result(manual_id,manual_crc,2,0);
        if(!alarm||!result_manual||!view_valid)$fatal(1,"new epoch manual result missing");
        @(negedge cap);enable=0;wait(!mode_on);repeat(10)@(negedge clk);
        count_before=peer_count;camera_frame(77);press;repeat(1000)@(negedge clk);
        if(peer_count!=count_before||alarm||view_valid)$fatal(1,"off submitted or retained AI");
        // Old motion-alarm output is still independently honored by arbitration.
        legacy_buzzer_n=0;#1;if(board_buzzer_n)$fatal(1,"legacy buzzer lost");legacy_buzzer_n=1;
        // Disable during transmission, not just during inference wait.
        @(negedge cap);enable=1;wait(mode_on);repeat(10)@(negedge cap);
        fork camera_frame(88);begin wait(tx.state==5);@(negedge cap);enable=0;end join
        wait_count(6);check_pixels(88);wait(!mode_on);
        old_id=peer_id;old_crc=peer_crc;old_eligible=eligible;
        reply_ack(old_id);reply_result(old_id,old_crc,2,0);
        if(alarm||view_valid||eligible!=old_eligible)$fatal(1,"disabled transmit did not drain invisibly");
        repeat(30)@(negedge clk);rst=0;repeat(5)@(negedge clk);
        if(alarm||view_valid||!buzzer_n)$fatal(1,"system reset");
        $display("PASS tb_ai_system_L10 dualbank real GPIO v2/v4, immutable retry/latest, unknown-only, epoch/fault drain/off/reset");
        $finish;
    end
    initial begin #10000000;$fatal(1,"timeout state=%0d frames=%0d captures=%0d",tx.state,peer_count,captures);end
endmodule
