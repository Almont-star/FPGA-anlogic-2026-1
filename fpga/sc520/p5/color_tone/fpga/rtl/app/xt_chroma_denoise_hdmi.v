// Input sampled on edge k is published on edge k + H_TOTAL + 8.
// RAM is never cleared: frame-local row qualification excludes stale contents.
module xt_chroma_denoise_hdmi #(
    parameter integer IMG_WIDTH=1280, IMG_HEIGHT=720, H_TOTAL=1650,
    parameter integer STRENGTH=0, ROBUST_GATE=0,
    parameter ALL_MODES=1'b0, SC520_SPOT=1'b0,
    parameter integer LUMA_RANGE=24, CHROMA_RANGE=96,
    parameter PROTECT_MIXER_OSD=1'b1,
    parameter integer OUTPUT_LATENCY=H_TOTAL+8
)(
    input wire I_clk, I_rst_n,
    input wire I_bypass,
    input wire I_joint,
    input wire [1:0] I_mode,
    input wire [2:0] I_style,
    input wire I_video_vsync, I_video_hsync, I_video_de,
    input wire [23:0] I_video_data,
    output reg O_video_vsync, O_video_hsync, O_video_de,
    output reg [23:0] O_video_data,
    output reg [19:0] O_stat_eligible, O_stat_accept,
    output reg [19:0] O_stat_luma_reject, O_stat_chroma_reject,
    output reg [19:0] O_stat_range_reject, O_stat_changed
);
    localparam integer RING_DEPTH=H_TOTAL+2;
    localparam integer PTR_BITS=$clog2(RING_DEPTH);
    localparam integer X_BITS=$clog2(IMG_WIDTH+2);
    localparam integer Y_BITS=$clog2(IMG_HEIGHT+2);
    localparam integer STEP_SHIFT=STRENGTH ? 1 : 2;
    localparam integer STEP_LIMIT=STRENGTH ? 16 : 8;

    // F7: remove chroma impulses in locally consistent neighborhoods.
    // Keep exact Y, stream latency and the default F17 algorithm unchanged.
    localparam integer CORE_LOW=SC520_SPOT ? 2 : 1;
    localparam integer CORE_HIGH=SC520_SPOT ? 6 : 7;

    // Exact reversible YCoCg-R lifting. Arithmetic shifts are floor division.
    function [25:0] forward_color;
        input [23:0] rgb;
        reg signed [10:0] co,cg,t,y;
        begin
            co=$signed({3'b0,rgb[23:16]})-$signed({3'b0,rgb[7:0]});
            t=$signed({3'b0,rgb[7:0]})+(co>>>1);
            cg=$signed({3'b0,rgb[15:8]})-t;
            y=t+(cg>>>1);
            forward_color={y[7:0],cg[8:0],co[8:0]};
        end
    endfunction
    function signed [10:0] correction;
        input signed [8:0] med,center;
        reg signed [10:0] delta;
        begin
            delta=$signed(med)-$signed(center);
            // Symmetric rounding toward zero avoids a negative-color DC bias.
            if(!SC520_SPOT) begin
                if(delta<0) delta=-((-delta)>>>STEP_SHIFT);
                else delta=delta>>>STEP_SHIFT;
                if(delta>STEP_LIMIT) delta=STEP_LIMIT;
                if(delta< -STEP_LIMIT) delta=-STEP_LIMIT;
            end
            correction=delta;
        end
    endfunction
    function [24:0] inverse_color;
        input [7:0] y;
        input signed [8:0] co,cg,medco,medcg;
        reg signed [10:0] a,b,t,r,g,blue;
        begin
            a=$signed(co)+correction(medco,co);
            b=$signed(cg)+correction(medcg,cg);
            t=$signed({3'b0,y})-(b>>>1);
            g=b+t; blue=t-(a>>>1); r=blue+a;
            if(r<0 || r>255 || g<0 || g>255 || blue<0 || blue>255)
                inverse_color=25'b0;
            else inverse_color={1'b1,r[7:0],g[7:0],blue[7:0]};
        end
    endfunction
    function osd_protected;
        input integer x,y;
        begin
            osd_protected=PROTECT_MIXER_OSD &&
                ((x<161 && y<161) ||
                 (x>=374 && x<576 && y>=119 && y<145));
        end
    endfunction

    reg [23:0] row1 [0:IMG_WIDTH-1];
    reg [23:0] row2 [0:IMG_WIDTH-1];
    reg [27:0] delay_ring [0:RING_DEPTH-1];
    reg [PTR_BITS-1:0] ring_ptr;
    wire [PTR_BITS-1:0] ring_next=(ring_ptr==RING_DEPTH-1) ? 0 : ring_ptr+1'b1;
    reg [PTR_BITS:0] warm_count;
    reg [27:0] raw_read;
    reg raw_read_valid;
    reg [23:0] row1_read,row2_read,low_read;
    reg [X_BITS-1:0] read_x;
    reg [Y_BITS-1:0] read_y;
    reg read_de,read_good;
    reg [23:0] top_west1,top_west2,mid_west1,mid_west2,low_west1,low_west2;

    reg last_vs,last_de,frame_enable,have_frame,fault;
    reg row_ok1,row_ok2,have_start;
    reg [X_BITS-1:0] x_count;
    reg [Y_BITS-1:0] y_count;
    reg [31:0] line_cycles;
    wire sof=I_video_vsync && !last_vs;
    wire de_start=I_video_de && !last_de;
    // Display-domain color correction only. Gray/binary pixels have zero
    // chroma and remain exact; detection and style mapping are upstream.
    wire eligible=ALL_MODES || (I_mode==0 && I_style==0);
    wire eligible_now=sof ? eligible : frame_enable;
    wire [X_BITS-1:0] x_now=de_start ? 0 : x_count;
    wire [Y_BITS-1:0] y_now=sof ? 0 : y_count;
    wire bad_period=de_start && have_start && !sof && line_cycles!=H_TOTAL-1;

    // One synchronous read per row RAM; row2's write uses the preceding
    // row1 read, at its recorded address. Read/write are independent ports.
    always @(posedge I_clk) begin
        if(I_video_de && x_now<IMG_WIDTH) begin
            row1_read<=row1[x_now]; row2_read<=row2[x_now];
            row1[x_now]<=I_video_data;
        end
        if(read_de && read_x<IMG_WIDTH) row2[read_x]<=row1_read;
        delay_ring[ring_ptr]<={eligible_now,I_video_vsync,I_video_hsync,I_video_de,
                                I_video_de ? I_video_data : 24'b0};
        raw_read<=delay_ring[ring_next];
    end

    integer i,j,p,n;
    reg [25:0] converted [0:8];
    reg signed [8:0] co_pipe [0:53];
    reg signed [8:0] cg_pipe [0:53];
    reg [7:0] y_window [0:8];
    reg [27:0] raw_pipe [0:5];
    reg [7:0] ys_pipe [0:53],sort_y [0:8];
    reg [7:0] y_pipe [0:5];
    reg bypass_frame,joint_frame,stat_vs_d;
    wire bypass_sof=raw_pipe[5][26] && !stat_vs_d;
    wire bypass_now=bypass_sof ? (I_bypass===1'b1):bypass_frame;
    wire joint_now=bypass_sof ? (I_joint===1'b1):joint_frame;
    reg connected_pipe [0:5];
    reg connected;
    wire [8:0] y_distance=(y_pipe[5]>=ys_pipe[49]) ?
        {1'b0,y_pipe[5]}-{1'b0,ys_pipe[49]}:
        {1'b0,ys_pipe[49]}-{1'b0,y_pipe[5]};
    wire detail_protected=joint_now && connected_pipe[5] && y_distance>24;
    reg gate_pipe [0:5];
    reg [1:0] reject_pipe [0:5];
    reg [7:0] temp_y;
    reg signed [8:0] center_co [0:5],center_cg [0:5];
    reg signed [8:0] sort_co [0:8],sort_cg [0:8];
    reg signed [8:0] temp;
    reg signed [8:0] co_min,co_max,cg_min,cg_max;
    reg [7:0] y_min,y_max;
    reg luma_ok,chroma_ok;
    reg [24:0] reconstructed;

    // Balanced three-element min/max, repeated over the three rows.
    function signed [8:0] min3s;
        input signed [8:0] a,b,c;
        reg signed [8:0] ab;
        begin ab=(a<b)?a:b; min3s=(ab<c)?ab:c; end
    endfunction
    function signed [8:0] max3s;
        input signed [8:0] a,b,c;
        reg signed [8:0] ab;
        begin ab=(a>b)?a:b; max3s=(ab>c)?ab:c; end
    endfunction
    function [7:0] min3u;
        input [7:0] a,b,c;
        reg [7:0] ab;
        begin ab=(a<b)?a:b; min3u=(ab<c)?ab:c; end
    endfunction
    function [7:0] max3u;
        input [7:0] a,b,c;
        reg [7:0] ab;
        begin ab=(a>b)?a:b; max3u=(ab>c)?ab:c; end
    endfunction
    always @* begin
        converted[0]=forward_color(top_west2); converted[1]=forward_color(top_west1);
        converted[2]=forward_color(row2_read);
        converted[3]=forward_color(mid_west2); converted[4]=forward_color(mid_west1);
        converted[5]=forward_color(row1_read);
        converted[6]=forward_color(low_west2); converted[7]=forward_color(low_west1);
        converted[8]=forward_color(low_read);
        co_min=min3s(min3s(co_pipe[0],co_pipe[1],co_pipe[2]),
                    min3s(co_pipe[3],co_pipe[4],co_pipe[5]),
                    min3s(co_pipe[6],co_pipe[7],co_pipe[8]));
        co_max=max3s(max3s(co_pipe[0],co_pipe[1],co_pipe[2]),
                    max3s(co_pipe[3],co_pipe[4],co_pipe[5]),
                    max3s(co_pipe[6],co_pipe[7],co_pipe[8]));
        cg_min=min3s(min3s(cg_pipe[0],cg_pipe[1],cg_pipe[2]),
                    min3s(cg_pipe[3],cg_pipe[4],cg_pipe[5]),
                    min3s(cg_pipe[6],cg_pipe[7],cg_pipe[8]));
        cg_max=max3s(max3s(cg_pipe[0],cg_pipe[1],cg_pipe[2]),
                    max3s(cg_pipe[3],cg_pipe[4],cg_pipe[5]),
                    max3s(cg_pipe[6],cg_pipe[7],cg_pipe[8]));
        y_min=min3u(min3u(y_window[0],y_window[1],y_window[2]),
                    min3u(y_window[3],y_window[4],y_window[5]),
                    min3u(y_window[6],y_window[7],y_window[8]));
        y_max=max3u(max3u(y_window[0],y_window[1],y_window[2]),
                    max3u(y_window[3],y_window[4],y_window[5]),
                    max3u(y_window[6],y_window[7],y_window[8]));
        luma_ok=({1'b0,y_max}-{1'b0,y_min}<=LUMA_RANGE);
        chroma_ok=($signed({co_max[8],co_max})-$signed({co_min[8],co_min})<=CHROMA_RANGE) &&
                 ($signed({cg_max[8],cg_max})-$signed({cg_min[8],cg_min})<=CHROMA_RANGE);
        // A connected high-contrast stroke keeps its original RGB. Isolated
        // bright/dark outliers have no such neighbor and may use the median.
        connected=1'b0;
        for(n=0;n<9;n=n+1) begin
            if(n!=4 && ((converted[n][25:18]>=converted[4][25:18]) ?
                ({1'b0,converted[n][25:18]}-{1'b0,converted[4][25:18]}<=8):
                ({1'b0,converted[4][25:18]}-{1'b0,converted[n][25:18]}<=8)))
                connected=1'b1;
        end
        reconstructed=inverse_color(joint_now ? ys_pipe[49]:y_pipe[5],center_co[5],center_cg[5],
                                     co_pipe[49],cg_pipe[49]);
    end

    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            ring_ptr<=0; warm_count<=0; raw_read_valid<=0;
            read_de<=0; read_good<=0; read_x<=0; read_y<=0; low_read<=0;
            top_west1<=0;top_west2<=0;mid_west1<=0;mid_west2<=0;low_west1<=0;low_west2<=0;
            last_vs<=0;last_de<=0;frame_enable<=0;have_frame<=0;fault<=0;
            row_ok1<=0;row_ok2<=0;have_start<=0;x_count<=0;y_count<=0;line_cycles<=0;
            O_video_vsync<=0;O_video_hsync<=0;O_video_de<=0;O_video_data<=0;
            bypass_frame<=0;joint_frame<=0;
            for(i=0;i<6;i=i+1) begin
                connected_pipe[i]<=0;
                raw_pipe[i]<=0;gate_pipe[i]<=0;reject_pipe[i]<=0;y_pipe[i]<=0;center_co[i]<=0;center_cg[i]<=0;
                for(j=0;j<9;j=j+1) begin co_pipe[i*9+j]<=0;cg_pipe[i*9+j]<=0;ys_pipe[i*9+j]<=0;end
            end
            for(i=0;i<9;i=i+1) y_window[i]<=0;
        end else begin
            if(bypass_sof) bypass_frame<=I_bypass===1'b1;
            if(bypass_sof) joint_frame<=I_joint===1'b1;
            ring_ptr<=ring_next;
            if(warm_count<RING_DEPTH) warm_count<=warm_count+1'b1;
            raw_read_valid<=warm_count>=RING_DEPTH-1;
            last_vs<=I_video_vsync; last_de<=I_video_de;
            if(sof) begin
                frame_enable<=eligible; have_frame<=1; fault<=0;
                row_ok1<=0;row_ok2<=0;y_count<=0;have_start<=0;line_cycles<=0;
            end else if(have_frame) begin
                if(bad_period || (I_video_de && x_now>=IMG_WIDTH)) fault<=1;
                if(last_de && !I_video_de) begin
                    row_ok2<=row_ok1;
                    row_ok1<=x_count==IMG_WIDTH && !fault;
                    if(x_count!=IMG_WIDTH) fault<=1;
                    if(y_count<IMG_HEIGHT+1) y_count<=y_count+1'b1;
                end
            end
            if(de_start) begin
                have_start<=1;line_cycles<=0;
            end else line_cycles<=line_cycles+1'b1;
            if(I_video_de) begin
                if(x_now<IMG_WIDTH+1) x_count<=x_now+1'b1;
            end else x_count<=0;
            read_x<=x_now;read_y<=y_now;read_de<=I_video_de;
            low_read<=I_video_data;
            read_good<=I_video_de && have_frame && !sof && !fault && !bad_period &&
                       row_ok1 && row_ok2 && y_now>=2 && y_now<IMG_HEIGHT &&
                       x_now>=2 && x_now<IMG_WIDTH;
            if(read_de) begin
                if(read_x==0) begin
                    top_west2<=0;mid_west2<=0;low_west2<=0;
                end else begin
                    top_west2<=top_west1;mid_west2<=mid_west1;low_west2<=low_west1;
                end
                top_west1<=row2_read;mid_west1<=row1_read;low_west1<=low_read;
            end
            raw_pipe[0]<=raw_read_valid ? raw_read : 28'b0;
            gate_pipe[0]<=raw_read_valid && raw_read[27] && raw_read[24] && read_good &&
                           !osd_protected(read_x-1,read_y-1);
            reject_pipe[0]<=0;
            y_pipe[0]<=converted[4][25:18];
            center_co[0]<=converted[4][8:0]; center_cg[0]<=converted[4][17:9];
            connected_pipe[0]<=connected;
            for(i=0;i<9;i=i+1) begin
                co_pipe[i]<=converted[i][8:0];cg_pipe[i]<=converted[i][17:9];
                y_window[i]<=converted[i][25:18];
                ys_pipe[i]<=converted[i][25:18];
            end
            // Nine odd-even compare phases in five registered groups.
            for(p=1;p<6;p=p+1) begin
                for(i=0;i<9;i=i+1) begin sort_co[i]=co_pipe[(p-1)*9+i];sort_cg[i]=cg_pipe[(p-1)*9+i];sort_y[i]=ys_pipe[(p-1)*9+i];end
                for(j=0;j<2;j=j+1) begin
                    if(2*(p-1)+j<9) begin
                        for(i=j;i<8;i=i+2) begin
                            if(sort_co[i]>sort_co[i+1]) begin temp=sort_co[i];sort_co[i]=sort_co[i+1];sort_co[i+1]=temp;end
                            if(sort_cg[i]>sort_cg[i+1]) begin temp=sort_cg[i];sort_cg[i]=sort_cg[i+1];sort_cg[i+1]=temp;end
                            if(sort_y[i]>sort_y[i+1]) begin temp_y=sort_y[i];sort_y[i]=sort_y[i+1];sort_y[i+1]=temp_y;end
                        end
                    end
                end
                for(i=0;i<9;i=i+1) begin co_pipe[p*9+i]<=sort_co[i];cg_pipe[p*9+i]<=sort_cg[i];ys_pipe[p*9+i]<=sort_y[i];end
                raw_pipe[p]<=raw_pipe[p-1];
                // Eligibility is separate from mutually exclusive rejection causes.
                gate_pipe[p]<=gate_pipe[p-1];
                connected_pipe[p]<=connected_pipe[p-1];
                reject_pipe[p]<=reject_pipe[p-1];
                if(!ROBUST_GATE && p==1) reject_pipe[p]<={!luma_ok,!chroma_ok};
                if(ROBUST_GATE && p==5) begin
                    // F17 trims one extreme per end; SC520 trims two. Thresholds
                    // stay 24 Y / 96 chroma, rejecting genuine split edges.
                    reject_pipe[p]<={
                        ({1'b0,sort_y[CORE_HIGH]}-{1'b0,sort_y[CORE_LOW]}>LUMA_RANGE),
                        (($signed({sort_co[CORE_HIGH][8],sort_co[CORE_HIGH]})-$signed({sort_co[CORE_LOW][8],sort_co[CORE_LOW]})>CHROMA_RANGE) ||
                         ($signed({sort_cg[CORE_HIGH][8],sort_cg[CORE_HIGH]})-$signed({sort_cg[CORE_LOW][8],sort_cg[CORE_LOW]})>CHROMA_RANGE))};
                end
                y_pipe[p]<=y_pipe[p-1];center_co[p]<=center_co[p-1];center_cg[p]<=center_cg[p-1];
            end
            O_video_vsync<=raw_pipe[5][26];O_video_hsync<=raw_pipe[5][25];O_video_de<=raw_pipe[5][24];
            if(!raw_pipe[5][24]) O_video_data<=0;
            else if(!bypass_now && !detail_protected && gate_pipe[5] && reject_pipe[5]==0 && reconstructed[24]) O_video_data<=reconstructed[23:0];
            else O_video_data<=raw_pipe[5][23:0];
        end
    end

    // Same HDMI clock as the filter and HUD: no new CDC. Publish a single
    // completed-frame snapshot on output SOF; the HUD latches it afterward.
    reg [19:0] eligible_count,accept_count,luma_count,chroma_count,range_count,changed_count;
    wire stat_sample=raw_pipe[5][24] && gate_pipe[5] && !bypass_now;
    wire stat_luma=stat_sample && (reject_pipe[5][1] || detail_protected);
    wire stat_chroma=stat_sample && !stat_luma && reject_pipe[5][0];
    wire stat_range=stat_sample && !detail_protected && reject_pipe[5]==0 && !reconstructed[24];
    wire stat_accept=stat_sample && !detail_protected && reject_pipe[5]==0 && reconstructed[24];
    wire stat_changed=stat_accept && reconstructed[23:0]!=raw_pipe[5][23:0];
    always @(posedge I_clk) begin
        if(!I_rst_n) begin
            stat_vs_d<=0;
            eligible_count<=0;accept_count<=0;luma_count<=0;chroma_count<=0;range_count<=0;changed_count<=0;
            O_stat_eligible<=0;O_stat_accept<=0;O_stat_luma_reject<=0;
            O_stat_chroma_reject<=0;O_stat_range_reject<=0;O_stat_changed<=0;
        end else begin
            stat_vs_d<=raw_pipe[5][26];
            if(raw_pipe[5][26] && !stat_vs_d) begin
                O_stat_eligible<=eligible_count;O_stat_accept<=accept_count;
                O_stat_luma_reject<=luma_count;O_stat_chroma_reject<=chroma_count;
                O_stat_range_reject<=range_count;O_stat_changed<=changed_count;
                // Even an unusual SOF+DE sample belongs to the new frame.
                eligible_count<=stat_sample;accept_count<=stat_accept;
                luma_count<=stat_luma;chroma_count<=stat_chroma;
                range_count<=stat_range;changed_count<=stat_changed;
            end else begin
                if(stat_sample) eligible_count<=eligible_count+1'b1;
                if(stat_accept) accept_count<=accept_count+1'b1;
                if(stat_luma) luma_count<=luma_count+1'b1;
                if(stat_chroma) chroma_count<=chroma_count+1'b1;
                if(stat_range) range_count<=range_count+1'b1;
                if(stat_changed) changed_count<=changed_count+1'b1;
            end
        end
    end
endmodule
