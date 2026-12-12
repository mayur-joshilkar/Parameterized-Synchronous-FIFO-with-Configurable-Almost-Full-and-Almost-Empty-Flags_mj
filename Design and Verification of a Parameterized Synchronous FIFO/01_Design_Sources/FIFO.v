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


module FIFO #(parameter data_width=16,
             parameter fifo_width=16,
             parameter ALMOST_FULL_THRESHOLD  = 14,
             parameter ALMOST_EMPTY_THRESHOLD = 2
             )(
             output reg [data_width-1:0]data_out,
             output full,
             output empty,
             output almost_full,
             output almost_empty,
             input [data_width-1:0]data_in,
             input rd_en,
             input wr_en,
             input reset,
             input clk) ;
             reg [data_width-1:0] memory[fifo_width-1:0];
             localparam PTR_WIDTH = (fifo_width <= 1) ? 1 : $clog2(fifo_width);

reg [PTR_WIDTH-1:0] rd_ptr, wr_ptr;
reg [$clog2(fifo_width+1)-1:0] depth_cnt;
             //PUSH OPERATION
             always @(posedge clk)
             if (reset)
             wr_ptr='h0;
             else begin
             if (wr_en&&!full)
             begin
             memory[wr_ptr] <= data_in;

if (wr_ptr == fifo_width - 1)
    wr_ptr <= 0;
else
    wr_ptr <= wr_ptr + 1;
             end
             end
             // POP OPERATTION
             always @(posedge clk)
if (reset) begin
    rd_ptr <= 0;
    data_out <= 0;
end
else begin
             if (rd_en&&!empty)
             begin
             data_out <= memory[rd_ptr];

if (rd_ptr == fifo_width - 1)
    rd_ptr <= 0;
else
    rd_ptr <= rd_ptr + 1;
             end
             end
             //DEPTH COUNT
             always @(posedge clk)
             if (reset)
             depth_cnt='h0;
             else begin
            if (wr_en && !full && rd_en && !empty)
    depth_cnt <= depth_cnt;       // Simultaneous read + write
else if (wr_en && !full)
    depth_cnt <= depth_cnt + 1;   // Write only
else if (rd_en && !empty)
    depth_cnt <= depth_cnt - 1;   // Read only
             end
    assign full         = (depth_cnt == fifo_width);
    assign empty        = (depth_cnt == 0);
    assign almost_full  = (depth_cnt >= ALMOST_FULL_THRESHOLD);
    assign almost_empty = (depth_cnt <= ALMOST_EMPTY_THRESHOLD);
             
                         
endmodule



