`timescale 1ns/1ps
module tb_ai_snapshot_full_L10;
    localparam SRC_WORDS=320, SRC_LINES=720;
    localparam WIDTH=160, HEIGHT=90, PIXELS=14400, BYTES=43200;
    reg cap_clk=0, clk=0, rst_n=0, enabled=0, key=0;
    always #5 cap_clk=~cap_clk;
    always #7.3 clk=~clk;

    reg [95:0] rgb=0;
    reg valid=0, sof=0, eol=0, release_frame=0, tx_busy=0;
    reg [15:0] read_addr=0;
    wire [7:0] read_data;
    wire ready, frame_manual, mode_enabled;
    wire [31:0] frame_id, frame_epoch, mode_epoch;
    wire [2:0] control_state;

    // Deliberately use the production geometry and all default core parameters.
    ai_snapshot_control dut(
        .I_cap_clk(cap_clk),.I_cap_rst_n(rst_n),
        .I_cap_enable(enabled),.I_manual_press(key),
        .I_rgb(rgb),.I_valid(valid),.I_sof(sof),.I_eol(eol),
        .I_clk(clk),.I_rst_n(rst_n),.I_release(release_frame),.I_tx_busy(tx_busy),
        .I_read_addr(read_addr),.O_read_data(read_data),
        .O_frame_ready(ready),.O_frame_id(frame_id),.O_frame_manual(frame_manual),
        .O_frame_epoch(frame_epoch),.O_mode_enabled(mode_enabled),
        .O_mode_epoch(mode_epoch),.O_control_state(control_state));

    integer checks=0, source_beats=0, ram_writes=0, scans=0, byte_checks=0;
    integer boundary_checks=0, descriptor_checks=0, retired=0;
    integer writes_per_frame[1:4];
    reg [1:0] banks_per_frame[1:4];
    integer drive_frame=0, drive_x=0, drive_y=0;
    reg drive_bank=0;
    reg [7:0] drive_seed=0;
    reg watch_descriptor=0, watch_control_zero=0;
    reg [31:0] expected_id=0, expected_epoch=0;
    reg expected_manual=0, expected_bank=0;
    reg bank_first, bank_third;
    integer i;

    task check;
        input condition;
        input [511:0] message;
        begin
            checks=checks+1;
            if(condition!==1'b1)
                $fatal(1,"%0s t=%0t frame=%0d epoch=%0d mode=%0d ctl=%0d",
                    message,$time,frame_id,frame_epoch,mode_epoch,control_state);
        end
    endtask

    function [23:0] source_pixel;
        input [7:0] seed;
        input integer x_word, y_line;
        reg [7:0] red,green,blue;
        begin
            red=seed+x_word;
            green=seed+y_line;
            blue=seed^(x_word+y_line);
            source_pixel={red,green,blue};
        end
    endfunction

    // Independent byte-address oracle: col/row are downsampled coordinates.
    function [7:0] expected_byte;
        input [7:0] seed;
        input integer address;
        integer col,row;
        begin
            col=(address/3)%WIDTH;
            row=(address/3)/WIDTH;
            case(address%3)
                0:expected_byte=seed+2*col;
                1:expected_byte=seed+8*row;
                2:expected_byte=seed^(2*col+8*row);
            endcase
        end
    endfunction

    function [31:0] crc32_byte;
        input [31:0] previous;
        input [7:0] value;
        reg [31:0] crc;
        integer bit_index;
        begin
            crc=previous^{24'd0,value};
            for(bit_index=0;bit_index<8;bit_index=bit_index+1)
                crc=crc[0]?(crc>>1)^32'hedb88320:crc>>1;
            crc32_byte=crc;
        end
    endfunction

    // Observe writes before NBA, exactly when the RAM templates sample inputs.
    // Expected addresses/bank membership come from the driven source frame.
    always @(posedge cap_clk) begin
        if(rst_n)begin
            check((dut.cap_enabled==dut.cap_epoch[0])===1'b1,"cap epoch parity");
            if(valid)begin
                source_beats=source_beats+1;
                check(drive_frame>=1 && drive_frame<=4,"source frame scoreboard range");
                check(dut.ram_write_en===((drive_x%2==0)&&(drive_y%8==0)),
                    "capture missed/added a sampled word");
                if(dut.ram_write_en)begin
                    check(dut.selected_bank===drive_bank,"source frame wrote wrong bank");
                    check(dut.ram_write_addr==((drive_y/8)*WIDTH+drive_x/2),
                        "full-geometry RAM write address");
                    check(rgb[23:0]===source_pixel(drive_seed,drive_x,drive_y),
                        "source lowest RGB lane");
                    if(dut.locked)
                        check(dut.selected_bank!==dut.locked_bank,"write touched active bank");
                    writes_per_frame[drive_frame]=writes_per_frame[drive_frame]+1;
                    banks_per_frame[drive_frame]=banks_per_frame[drive_frame] |
                        (dut.selected_bank?2'b10:2'b01);
                    ram_writes=ram_writes+1;
                end
            end else check(dut.ram_write_en===1'b0,"write outside valid source beat");
        end
    end

    // Producer stimulus changes at falling edges; inspect committed sys state.
    always @(posedge clk)begin
        #1;
        if(rst_n)begin
            check((mode_enabled==mode_epoch[0])===1'b1,"sys mode epoch parity");
            if(watch_descriptor)begin
                descriptor_checks=descriptor_checks+1;
                check({ready,frame_id,frame_manual,frame_epoch}===
                    {1'b1,expected_id,expected_manual,expected_epoch},
                    "active descriptor changed");
                check(dut.sys_owned && dut.locked && dut.sys_bank===expected_bank &&
                    dut.locked_bank===expected_bank,"active ownership changed");
            end
            if(watch_control_zero)check(control_state===3'd0,"old KEY_RUNNING leaked");
        end
    end

    task settle;
        input integer cycles;
        begin repeat(cycles)@(negedge clk);end
    endtask

    task set_mode;
        input value;
        input [31:0] wanted_epoch;
        integer timeout;
        begin
            @(negedge cap_clk);enabled=value;
            timeout=0;
            while((mode_enabled!==value || mode_epoch!==wanted_epoch) && timeout<1000)begin
                @(negedge clk);timeout=timeout+1;
            end
            check(mode_enabled===value && mode_epoch===wanted_epoch,"mode mailbox timeout");
            settle(20);
            check(dut.cap_epoch===wanted_epoch,"cap mode epoch");
        end
    endtask

    task press_key;
        begin
            @(negedge cap_clk);key=1;
            @(negedge cap_clk);key=0;
            settle(20);
            check(dut.manual_request===1'b1 && control_state===3'd1,
                "KEY must request the following SOF");
        end
    endtask

    task camera_frame;
        input integer number;
        input [7:0] seed;
        input bank;
        integer x,y;
        begin
            for(y=0;y<SRC_LINES;y=y+1)begin
                for(x=0;x<SRC_WORDS;x=x+1)begin
                    @(negedge cap_clk);
                    drive_frame=number;drive_seed=seed;drive_bank=bank;
                    drive_x=x;drive_y=y;
                    valid=1;sof=(x==0 && y==0);eol=(x==SRC_WORDS-1);
                    // Upper lanes are traps; only the lowest pixel is AI input.
                    rgb={24'hc13e7b,24'h25db90,24'hf047ac,source_pixel(seed,x,y)};
                end
            end
            @(negedge cap_clk);valid=0;sof=0;eol=0;
            check(writes_per_frame[number]==PIXELS,"one complete 14400-pixel capture");
            check(banks_per_frame[number]==(bank?2'b10:2'b01),"one source frame, one bank");
            check(dut.source_frame_id==number,"source SOF frame numbering");
        end
    endtask

    task claim;
        input [31:0] wanted_id;
        input manual;
        input [31:0] wanted_epoch;
        input bank;
        integer timeout;
        begin
            timeout=0;
            while((ready!==1'b1 || frame_id!==wanted_id) && timeout<1000)begin
                @(negedge clk);timeout=timeout+1;
            end
            check({ready,frame_id,frame_manual,frame_epoch}===
                {1'b1,wanted_id,manual,wanted_epoch},"claim descriptor/frame/manual/epoch");
            check(frame_epoch===mode_epoch && dut.sys_bank===bank,"claim current epoch/bank");
            @(negedge clk);
            expected_id=wanted_id;expected_manual=manual;expected_epoch=wanted_epoch;
            expected_bank=bank;watch_descriptor=1;tx_busy=1;
            settle(20);
            check(dut.sys_started===1'b1,"mark synchronous TX started");
        end
    endtask

    task check_pending;
        input [31:0] wanted_id,wanted_epoch;
        input bank;
        begin
            settle(40);
            check(dut.pending_valid && dut.pending_id===wanted_id &&
                dut.pending_epoch===wanted_epoch && dut.pending_manual===1'b1 &&
                dut.pending_bank===bank,"latest manual pending descriptor");
            check(control_state===3'd2,"KEY_QUEUED while active remains locked");
        end
    endtask

    task read_full;
        input [7:0] seed;
        integer address;
        reg [7:0] want;
        reg [31:0] actual_crc,expected_crc;
        begin
            actual_crc=32'hffffffff;expected_crc=32'hffffffff;
            for(address=0;address<BYTES;address=address+1)begin
                @(negedge clk);read_addr=address;
                // No extra pipeline wait: one rising RAM edge must suffice.
                @(posedge clk);#2;
                want=expected_byte(seed,address);
                if(read_data!==want)
                    $fatal(1,"full RAM mismatch frame=%0d seed=%h addr=%0d got=%h want=%h",
                        frame_id,seed,address,read_data,want);
                actual_crc=crc32_byte(actual_crc,read_data);
                expected_crc=crc32_byte(expected_crc,want);
                byte_checks=byte_checks+1;
            end
            @(negedge clk);read_addr=BYTES;
            @(posedge clk);#2;
            check(read_data===8'd0,"address 43200 must return zero after one RAM edge");
            boundary_checks=boundary_checks+1;
            check(actual_crc===expected_crc,"actual/expected whole-frame CRC32");
            scans=scans+1;
            $display("FULL_SCAN scan=%0d frame=%0d epoch=%0d manual=%0d bank=%0d seed=%h bytes=%0d crc_actual=%08h crc_expected=%08h",
                scans,frame_id,frame_epoch,frame_manual,dut.sys_bank,seed,BYTES,~actual_crc,~expected_crc);
        end
    endtask

    task retire_active;
        integer timeout;
        begin
            @(negedge clk);watch_descriptor=0;release_frame=1;
            @(negedge clk);release_frame=0;
            // Keep busy high until both domains consumed the retire reply.
            timeout=0;
            while((dut.sys_owned!==1'b0 || dut.locked!==1'b0 ||
                   dut.command_wait!==1'b0) && timeout<1000)begin
                @(negedge clk);timeout=timeout+1;
            end
            check(dut.sys_owned===1'b0 && dut.locked===1'b0 &&
                dut.command_wait===1'b0 && ready===1'b0,"retire ACK before busy falls");
            check({frame_id,frame_manual,frame_epoch}===
                {expected_id,expected_manual,expected_epoch},"retire preserves descriptor");
            retired=retired+1;
            @(negedge clk);tx_busy=0;
        end
    endtask

    initial begin
        for(i=1;i<=4;i=i+1)begin writes_per_frame[i]=0;banks_per_frame[i]=0;end
        repeat(12)@(negedge cap_clk);
        rst_n=1;settle(30);
        check(!ready && !mode_enabled && mode_epoch===32'd0,"default reset OFF");
        check(dut.WIDTH==WIDTH && dut.HEIGHT==HEIGHT && dut.PIXELS==PIXELS &&
            $size(dut.pixels0)==PIXELS && $size(dut.pixels1)==PIXELS,"default full RAM geometry");
        set_mode(1,1);

        camera_frame(1,8'h12,0);
        claim(1,0,1,0);bank_first=dut.sys_bank;
        read_full(8'h12);

        press_key;
        fork
            camera_frame(2,8'h5a,!bank_first);
            read_full(8'h12);
        join
        check_pending(2,1,!bank_first);
        press_key;
        fork
            camera_frame(3,8'ha7,!bank_first);
            read_full(8'h12);
        join
        check_pending(3,1,!bank_first);
        read_full(8'h12);
        retire_active;
        claim(3,1,1,!bank_first);bank_third=dut.sys_bank;
        read_full(8'ha7);
        check(control_state===3'd3,"current manual transaction is KEY_RUNNING");

        set_mode(0,2);
        check(control_state===3'd0,"OFF clears old manual UI");watch_control_zero=1;
        read_full(8'ha7);
        set_mode(1,3);
        check(control_state===3'd0 && frame_epoch===32'd1 && frame_manual===1'b1,
            "ON preserves old manual descriptor but starts AUTO/WAIT");
        read_full(8'ha7);
        @(negedge clk);watch_control_zero=0;
        press_key;
        fork
            camera_frame(4,8'he1,!bank_third);
            read_full(8'ha7);
        join
        check_pending(4,3,!bank_third);
        read_full(8'ha7);
        retire_active;
        claim(4,1,3,!bank_third);
        read_full(8'he1);

        check(source_beats==4*SRC_WORDS*SRC_LINES && ram_writes==4*PIXELS,
            "four full source frames and exact sampled write count");
        check(scans==10 && byte_checks==10*BYTES && boundary_checks==10,
            "all ten full-address scans and boundaries executed");
        check(retired==2 && dut.source_frame_id===32'd4 && dut.version_counter===32'd4,
            "two retire ACKs and four capture versions");
        check(banks_per_frame[1]===2'b01 && banks_per_frame[2]===2'b10 &&
            banks_per_frame[3]===2'b10 && banks_per_frame[4]===2'b01,"both full banks exercised");
        $display("PASS tb_ai_snapshot_full_L10 source_frames=4 source_beats=%0d ram_writes=%0d scans=%0d byte_checks=%0d boundary_checks=%0d descriptor_checks=%0d retire_ACK=%0d checks=%0d writes_per_frame=%0d,%0d,%0d,%0d",
            source_beats,ram_writes,scans,byte_checks,boundary_checks,descriptor_checks,retired,checks,
            writes_per_frame[1],writes_per_frame[2],writes_per_frame[3],writes_per_frame[4]);
        $finish;
    end

    initial begin
        repeat(3000000)@(posedge cap_clk);
        $fatal(1,"full snapshot watchdog source_frame=%0d scans=%0d bytes=%0d",
            drive_frame,scans,byte_checks);
    end
endmodule
