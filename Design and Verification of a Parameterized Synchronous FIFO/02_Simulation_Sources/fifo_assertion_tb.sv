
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
module fifo_assertion_tb;

    parameter WIDTH = 16;
    parameter DEPTH = 16;

    reg clk, reset, wr_en, rd_en;
    reg [WIDTH-1:0] data_in;

    wire [WIDTH-1:0] data_out;
    wire full, empty, almost_full, almost_empty;

    FIFO #(
        .data_width(WIDTH),
        .fifo_width(DEPTH),
        .ALMOST_FULL_THRESHOLD(14),
        .ALMOST_EMPTY_THRESHOLD(2)
    ) dut (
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

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

// ASSERTION 1: Full flag
assert property (@(posedge clk) disable iff (reset)
    full == (dut.depth_cnt == DEPTH))
    else $error("FAIL: Full flag");

// ASSERTION 2: Empty flag
assert property (@(posedge clk) disable iff (reset)
    empty == (dut.depth_cnt == 0))
    else $error("FAIL: Empty flag");

// ASSERTION 3: Almost-full flag
assert property (@(posedge clk) disable iff (reset)
    almost_full == (dut.depth_cnt >= 14))
    else $error("FAIL: Almost-full flag");

// ASSERTION 4: Almost-empty flag
assert property (@(posedge clk) disable iff (reset)
    almost_empty == (dut.depth_cnt <= 2))
    else $error("FAIL: Almost-empty flag");
    
   // ASSERTION 5: Overflow protection
assert property (@(posedge clk) disable iff (reset)
    (wr_en && full && !rd_en) |=> $stable(dut.wr_ptr))
    else $error("FAIL: Overflow protection");

// ASSERTION 6: Underflow protection
assert property (@(posedge clk) disable iff (reset)
    (rd_en && empty && !wr_en) |=> $stable(dut.rd_ptr))
    else $error("FAIL: Underflow protection");

    // Test sequence
    initial begin

        reset = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        repeat(3) @(negedge clk);
        reset = 0;

        // Fill FIFO
        for (integer i = 0; i < DEPTH; i = i + 1) begin
            @(negedge clk);
            wr_en = 1;
            data_in = i;
        end

        @(negedge clk);
        wr_en = 0;

        // Overflow attempt
        wr_en = 1;
        data_in = 16'hFFFF;

        @(negedge clk);
        wr_en = 0;

        // Drain FIFO
        for (integer i = 0; i < DEPTH; i = i + 1) begin
            rd_en = 1;
            @(negedge clk);
        end

        rd_en = 0;

        // Underflow attempt
        rd_en = 1;
        @(negedge clk);
        rd_en = 0;

        repeat(3) @(negedge clk);

        $display("SVA TEST COMPLETED");
        $finish;
    end

endmodule
