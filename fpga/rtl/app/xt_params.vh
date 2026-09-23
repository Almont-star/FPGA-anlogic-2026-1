`ifndef XT_PARAMS_VH
`define XT_PARAMS_VH

`define XT_MODE_RAW       2'd0
`define XT_MODE_GRAY      2'd1
`define XT_MODE_EDGE      2'd2
`define XT_MODE_SECURITY  2'd3

`define XT_IMG_WIDTH      12'd1280
`define XT_IMG_HEIGHT     12'd720
`define XT_ROI_X0         12'd320
`define XT_ROI_X1         12'd959
`define XT_ROI_Y0         12'd180
`define XT_ROI_Y1         12'd539
`define XT_MIN_RED_PIXELS 20'd300
`define XT_MIN_ROI_RED_PIXELS 20'd16
`define XT_INTRUSION_CONFIRM_FRAMES 3
`define XT_MIN_BOX_SIZE   12'd12
`define XT_MOTION_DELTA   12'd12
`define XT_EDGE_THRESHOLD 8'd80
`define XT_RED_LOW_R      8'd120
`define XT_RED_LOW_DELTA  8'd40
`define XT_RED_MID_R      8'd150
`define XT_RED_MID_DELTA  8'd60
`define XT_RED_HIGH_R     8'd180
`define XT_RED_HIGH_DELTA 8'd80

`endif
