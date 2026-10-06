`timescale 1ns/1ps
// SIMULATION ONLY -- NOT AN ANLOGIC SILICON OR TIMING MODEL.
// TD's installed PH1P_LOGIC_ERAM behavior is encrypted and cannot be run by
// Icarus. This restricted, clocked, equal-width dual-port memory stand-in
// checks the equal-width configurations used by signal_delay and demosaic.
// use the SAME model. Physical packing/latency still needs hardware validation.
module PH1P_LOGIC_ERAM #(
    parameter DATA_WIDTH_A=20, ADDR_WIDTH_A=10, DATA_DEPTH_A=1024,
    parameter DATA_WIDTH_B=DATA_WIDTH_A, ADDR_WIDTH_B=ADDR_WIDTH_A, DATA_DEPTH_B=DATA_DEPTH_A,
    parameter MODE="DP", REGMODE_A="NOREG", REGMODE_B="NOREG",
    parameter WRITEMODE_A="NORMAL", WRITEMODE_B="READBEFOREWRITE",
    parameter RESETMODE_A="ASYNC", RESETMODE_B="ASYNC",
    parameter INIT_FILE="NONE", FILL_ALL="NONE", IMPLEMENT="20K(FAST)",
    parameter ECC_ENCODE="DISABLE", ECC_DECODE="DISABLE", CLKMODE="ASYNC",
    parameter SSROVERCE="DISABLE", OREGSET_A="RESET", OREGSET_B="RESET",
    parameter ASYNC_RESET_RELEASE_A="ASYNC", ASYNC_RESET_RELEASE_B="ASYNC"
)(
    input wire [DATA_WIDTH_A-1:0] dia,
    input wire [ADDR_WIDTH_A-1:0] addra,
    input wire cea, ocea, clka, wea, rsta, bea,
    input wire [DATA_WIDTH_B-1:0] dib,
    input wire [ADDR_WIDTH_B-1:0] addrb,
    input wire ceb, oceb, clkb, web, rstb, beb,
    input wire ecc_sbiterrinj, ecc_dbiterrinj,
    output reg [DATA_WIDTH_A-1:0] doa,
    output reg [DATA_WIDTH_B-1:0] dob,
    output wire ecc_sbiterr, ecc_dbiterr
);
    reg [DATA_WIDTH_A-1:0] memory [0:DATA_DEPTH_A-1];
    initial begin
        if((DATA_WIDTH_A!=96 && DATA_WIDTH_A!=32 && DATA_WIDTH_A!=33) ||
           DATA_WIDTH_B!=DATA_WIDTH_A || DATA_DEPTH_A!=DATA_DEPTH_B ||
           ADDR_WIDTH_A!=ADDR_WIDTH_B || DATA_DEPTH_A!=(1<<ADDR_WIDTH_A) ||
           MODE!="DP" || REGMODE_A!="NOREG" || REGMODE_B!="NOREG" ||
           WRITEMODE_A!="NORMAL" || WRITEMODE_B!="READBEFOREWRITE" ||
           INIT_FILE!="NONE" || FILL_ALL!="NONE" || CLKMODE!="ASYNC" ||
           ECC_ENCODE!="DISABLE" || ECC_DECODE!="DISABLE")
            $fatal(1,"unsupported behavioral ERAM configuration");
    end
    // NOREG here means no additional output register beyond the clocked read.
    // Nonblocking writes preserve old data on coincident read/write edges.
    always @(posedge clka) begin
        if(cea) begin
            if(addra>=DATA_DEPTH_A) $fatal(1,"RAM A address out of range");
            if(wea) begin
                memory[addra] <= dia;
                doa <= {DATA_WIDTH_A{1'bx}};
            end else doa <= memory[addra];
        end
    end
    always @(posedge clkb) begin
        if(ceb) begin
            if(addrb>=DATA_DEPTH_B) $fatal(1,"RAM B address out of range");
            dob <= memory[addrb];
            if(web) memory[addrb] <= dib;
        end
    end
    assign ecc_sbiterr=1'b0;
    assign ecc_dbiterr=1'b0;
endmodule
