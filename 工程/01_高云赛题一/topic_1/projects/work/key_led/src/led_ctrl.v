module led_ctrl(
    input    wire    sys_clk,
    input    wire    sys_rstn,
    input    wire    key,
    input    wire    key1,
    input    wire    key2,
    input    wire    key3,
    output    reg        led,
    output    reg        led1,
    output    reg        led2,
    output    reg        led3
);

wire key_flag;
wire key_flag1;
wire key_flag2;
wire key_flag3;

always@(posedge sys_clk or negedge sys_rstn)
    if(sys_rstn==1'b0)
        led <= 1'b1;
    else if(key_flag==1'b1)
        led <= ~led;
    else
        led <= led;

always@(posedge sys_clk or negedge sys_rstn)
    if(sys_rstn==1'b0)
        led1 <= 1'b1;
    else if(key_flag1==1'b1)
        led1 <= ~led1;
    else
        led1 <= led1;

always@(posedge sys_clk or negedge sys_rstn)
    if(sys_rstn==1'b0)
        led2 <= 1'b1;
    else if(key_flag2==1'b1)
        led2 <= ~led2;
    else
        led2 <= led2;

always@(posedge sys_clk or negedge sys_rstn)
    if(sys_rstn==1'b0)
        led3 <= 1'b1;
    else if(key_flag3==1'b1)
        led3 <= ~led3;
    else
        led3 <= led3;

key_filter
#(
    .CNT_MAX(20'd999_999)         //计数器计数最大值
)
key_filter_inst
(
    .sys_clk     (sys_clk    ),   //系统时钟50Mhz
    .sys_rst_n   (sys_rstn    ),   //全局复位
    .key_in      (key        ),   //按键输入信号

    .key_flag    (key_flag    )    //key_flag为1时表示消抖后检测到按键被按下
                                 //key_flag为0时表示没有检测到按键被按下
);


key_filter
#(
    .CNT_MAX(20'd999_999)         //计数器计数最大值
)
key_filter_inst1
(
    .sys_clk     (sys_clk    ),   //系统时钟50Mhz
    .sys_rst_n   (sys_rstn    ),   //全局复位
    .key_in      (key1        ),   //按键输入信号

    .key_flag    (key_flag1    )    //key_flag为1时表示消抖后检测到按键被按下
                                 //key_flag为0时表示没有检测到按键被按下
);

key_filter
#(
    .CNT_MAX(20'd999_999)         //计数器计数最大值
)
key_filter_inst2
(
    .sys_clk     (sys_clk    ),   //系统时钟50Mhz
    .sys_rst_n   (sys_rstn    ),   //全局复位
    .key_in      (key2        ),   //按键输入信号

    .key_flag    (key_flag2    )    //key_flag为1时表示消抖后检测到按键被按下
                                 //key_flag为0时表示没有检测到按键被按下
);

key_filter
#(
    .CNT_MAX(20'd999_999)         //计数器计数最大值
)
key_filter_inst3
(
    .sys_clk     (sys_clk    ),   //系统时钟50Mhz
    .sys_rst_n   (sys_rstn    ),   //全局复位
    .key_in      (key3        ),   //按键输入信号

    .key_flag    (key_flag3    )    //key_flag为1时表示消抖后检测到按键被按下
                                 //key_flag为0时表示没有检测到按键被按下
);


endmodule