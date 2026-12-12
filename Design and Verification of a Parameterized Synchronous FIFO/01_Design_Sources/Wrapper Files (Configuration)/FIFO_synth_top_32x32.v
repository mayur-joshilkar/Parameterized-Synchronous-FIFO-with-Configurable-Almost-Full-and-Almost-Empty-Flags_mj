`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: DBATU,Lonere
// Engineer: Mayur Prabhakar Joshilkar 
// 
// Create Date: 01.10.2026 22:39:47
// Design Name: FIFO
// Module Name: FIFO
// Project Name: Parameterized Synchronous 
//FIFO with Configurable Almost-Full and Almost-Empty Flags
// Target Devices: FPGA Artix 7
// Tool Versions: Xilink Vivado 2025.2
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
// Synthesis wrapper: 32-bit data width x 32-word FIFO.
module FIFO_synth_top_32x32 (
    input  wire                 clk,
    input  wire                 reset,
    input  wire                 wr_en,
    input  wire                 rd_en,
    input  wire [31:0]   data_in,
    output wire [31:0]   data_out,
    output wire                 full,
    output wire                 empty,
    output wire                 almost_full,
    output wire                 almost_empty
);

    FIFO #(
        .data_width(32),
        .fifo_width(32),
        .ALMOST_FULL_THRESHOLD(28),
        .ALMOST_EMPTY_THRESHOLD(4)
    ) fifo_inst (
        .clk(clk),
        .reset(reset),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty),
        .almost_full(almost_full),
        .almost_empty(almost_empty)
    );

endmodule
