// Constraint-free Ti60F225 synthesis top. Board-specific LPF, PLL, DDR PHY
// and TMDS pad connections remain in the official reference project.
module task2_preboard_top (
 input wire clk,input wire resetn,
 input wire [15:0] apb_paddr,input wire apb_psel,input wire apb_penable,input wire apb_pwrite,input wire [31:0] apb_pwdata,
 output wire [31:0] apb_prdata,output wire apb_pready,output wire apb_pslverror,
 input wire [15:0] functional_mem_rdata,input wire functional_mem_ready,
 output wire functional_mem_valid,output wire functional_mem_write,output wire [31:0] functional_mem_addr,output wire [15:0] functional_mem_wdata,
 input wire video_mem_ready,input wire [15:0] video_mem_rdata,output wire video_mem_valid,output wire [31:0] video_mem_addr,output wire [15:0] video_rgb565,
 output wire hsync,output wire vsync,output wire video_de,output wire [9:0] video_x,output wire [9:0] video_y,output wire [31:0] display_base
);
 wire vblank;wire busy;wire done;wire error;
 bitblt_full u_core(.clk(clk),.resetn(resetn),.vblank(vblank),.apb_paddr(apb_paddr),.apb_psel(apb_psel),.apb_penable(apb_penable),.apb_pwrite(apb_pwrite),.apb_pwdata(apb_pwdata),.apb_prdata(apb_prdata),.apb_pready(apb_pready),.apb_pslverror(apb_pslverror),.mem_valid(functional_mem_valid),.mem_write(functional_mem_write),.mem_addr(functional_mem_addr),.mem_wdata(functional_mem_wdata),.mem_rdata(functional_mem_rdata),.mem_ready(functional_mem_ready),.display_base(display_base),.busy(busy),.done(done),.error(error));
 video_timing_640x480 u_timing(.pixel_clk(clk),.resetn(resetn),.hsync(hsync),.vsync(vsync),.de(video_de),.vblank(vblank),.x(video_x),.y(video_y));
 framebuffer_reader u_reader(.clk(clk),.resetn(resetn),.de(video_de),.x(video_x),.y(video_y),.frame_base(display_base),.mem_valid(video_mem_valid),.mem_write(),.mem_addr(video_mem_addr),.mem_rdata(video_mem_rdata),.mem_ready(video_mem_ready),.rgb565(video_rgb565));
endmodule
