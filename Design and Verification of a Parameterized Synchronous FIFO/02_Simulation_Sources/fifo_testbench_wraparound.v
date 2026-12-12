`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////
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
//FIFO Circular Pointer Wraparound Verification
// Configuration: 16-bit data, FIFO depth 32
// Tests write-pointer and read-pointer wraparound, data ordering and flags.
//////////////////////////////////////////////////////////////////////////////////
module fifo_testbench_wraparound;

parameter data_width = 16;
parameter fifo_width = 32;
parameter ALMOST_FULL_THRESHOLD = 28;
parameter ALMOST_EMPTY_THRESHOLD = 4;

reg [data_width-1:0] data_in;
reg wr_en, rd_en, clk, reset;
wire [data_width-1:0] data_out;
wire full, empty, almost_full, almost_empty;

integer i;
integer errors;

FIFO #(
    .data_width(data_width),
    .fifo_width(fifo_width),
    .ALMOST_FULL_THRESHOLD(ALMOST_FULL_THRESHOLD),
    .ALMOST_EMPTY_THRESHOLD(ALMOST_EMPTY_THRESHOLD)
) dut (
    .data_out(data_out),
    .data_in(data_in),
    .full(full),
    .empty(empty),
    .almost_full(almost_full),
    .almost_empty(almost_empty),
    .rd_en(rd_en),
    .wr_en(wr_en),
    .reset(reset),
    .clk(clk)
);

// Clock: 10 ns period
initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

// Drive operations on falling edges; sample registered outputs after rising edges.
initial begin
    reset = 1'b1;
    wr_en = 1'b0;
    rd_en = 1'b0;
    data_in = {data_width{1'b0}};
    errors = 0;

    repeat (2) @(negedge clk);
    reset = 1'b0;
    @(negedge clk);
    #1;

    if (empty !== 1'b1 || full !== 1'b0)
        begin $display("FAIL: Reset status incorrect."); errors = errors + 1; end
    else
        $display("PASS: Reset status.");

    // PHASE 1: Write 32 words. Write pointer must wrap from 31 to 0.
    $display("---- PHASE 1: Fill FIFO; write pointer wraps ----");
    for (i = 0; i < fifo_width; i = i + 1) begin
        @(negedge clk);
        wr_en = 1'b1;
        data_in = 16'h1000 + i;
    end
    @(negedge clk);
    wr_en = 1'b0;
    #1;

    if (full !== 1'b1 || almost_full !== 1'b1)
        begin $display("FAIL: Full/almost-full after initial fill."); errors = errors + 1; end
    else
        $display("PASS: FIFO full; write pointer has completed one wrap.");

    // PHASE 2: Read 20 words. Read pointer advances to index 20.
    $display("---- PHASE 2: Read 20 words ----");
    for (i = 0; i < 20; i = i + 1) begin
        @(negedge clk);
        rd_en = 1'b1;
        @(posedge clk);
        #1;
        if (data_out !== (16'h1000 + i)) begin
            $display("FAIL: Initial read %0d expected %h got %h", i, (16'h1000+i), data_out);
            errors = errors + 1;
        end
    end
    @(negedge clk);
    rd_en = 1'b0;
    #1;

    if (empty !== 1'b0 || full !== 1'b0)
        begin $display("FAIL: Status after reading 20 words."); errors = errors + 1; end
    else
        $display("PASS: 12 old words remain; read pointer is at index 20.");

    // PHASE 3: Write 20 new words. Write pointer starts at 0 and advances to 20.
    // This reuses locations freed by the reads and verifies write-pointer wraparound.
    $display("---- PHASE 3: Write 20 new words across wrapped locations ----");
    for (i = 0; i < 20; i = i + 1) begin
        @(negedge clk);
        wr_en = 1'b1;
        data_in = 16'hA000 + i;
    end
    @(negedge clk);
    wr_en = 1'b0;
    #1;

    if (full !== 1'b1 || almost_full !== 1'b1)
        begin $display("FAIL: FIFO did not become full after refill."); errors = errors + 1; end
    else
        $display("PASS: FIFO refilled to 32; write pointer wrapped and reused freed slots.");

    // PHASE 4: Read remaining 32 words in FIFO order.
    // Expected order: old 12 words (1014..101F), then new 20 words (A000..A013).
    $display("---- PHASE 4: Verify FIFO ordering after pointer wraparound ----");
    for (i = 0; i < 28; i = i + 1) begin
        @(negedge clk);
        rd_en = 1'b1;
        @(posedge clk);
        #1;
        if (i < 12) begin
            if (data_out !== (16'h1014 + i)) begin
                $display("FAIL: Wrapped read %0d expected %h got %h", i, (16'h1014+i), data_out);
                errors = errors + 1;
            end
        end
        else begin
            if (data_out !== (16'hA000 + (i-12))) begin
                $display("FAIL: Wrapped read %0d expected %h got %h", i, (16'hA000+(i-12)), data_out);
                errors = errors + 1;
            end
        end
    end
    @(negedge clk);
    rd_en = 1'b0;
    #1;

    if (almost_empty !== 1'b1 || empty !== 1'b0)
        begin $display("FAIL: Almost-empty status at 4 remaining words."); errors = errors + 1; end
    else
        $display("PASS: Almost-empty asserted with 4 words remaining.");

    // Read final four new words.
    for (i = 16; i < 20; i = i + 1) begin
        @(negedge clk);
        rd_en = 1'b1;
        @(posedge clk);
        #1;
        if (data_out !== (16'hA000 + i)) begin
            $display("FAIL: Final read expected %h got %h", (16'hA000+i), data_out);
            errors = errors + 1;
        end
    end
    @(negedge clk);
    rd_en = 1'b0;
    #1;

    if (empty !== 1'b1 || full !== 1'b0)
        begin $display("FAIL: FIFO did not become empty after final read."); errors = errors + 1; end
    else
        $display("PASS: FIFO empty after all wrapped data was read.");

    if (errors == 0)
        $display("========== ALL WRAPAROUND TESTS PASSED ==========");
    else
        $display("========== WRAPAROUND TESTS FAILED: %0d errors ==========", errors);

    #10;
    $finish;
end

initial begin
    $monitor("T=%0t reset=%b wr=%b rd=%b din=%h dout=%h full=%b empty=%b AF=%b AE=%b",
             $time, reset, wr_en, rd_en, data_in, data_out,
             full, empty, almost_full, almost_empty);
end

endmodule
