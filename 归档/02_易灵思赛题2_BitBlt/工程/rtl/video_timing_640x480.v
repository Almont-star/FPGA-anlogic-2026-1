module video_timing_640x480 (
 input wire pixel_clk, input wire resetn,
 output reg hsync, output reg vsync, output reg de, output reg vblank,
 output reg [9:0] x, output reg [9:0] y
);
 reg [9:0] hcount; reg [9:0] vcount;
 always @(posedge pixel_clk or negedge resetn) begin
  if(!resetn) begin hcount<=0;vcount<=0;hsync<=1;vsync<=1;de<=0;vblank<=1;x<=0;y<=0;end
  else begin
   if(hcount==799)begin hcount<=0;if(vcount==524)vcount<=0;else vcount<=vcount+1'b1;end else hcount<=hcount+1'b1;
   hsync<=!((hcount>=656)&&(hcount<752));
   vsync<=!((vcount>=490)&&(vcount<492));
   de<=(hcount<640)&&(vcount<480);
   vblank<=!(vcount<480);
   x<=(hcount<640)?hcount:0;
   y<=(vcount<480)?vcount:0;
  end
 end
endmodule
