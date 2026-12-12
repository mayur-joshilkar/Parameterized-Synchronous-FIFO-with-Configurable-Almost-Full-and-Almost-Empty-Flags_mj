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
module fifo_randomized_tb;

    parameter DATA_WIDTH = 32;
    parameter FIFO_DEPTH = 32;
    parameter ALMOST_FULL_THRESHOLD = 28;
    parameter ALMOST_EMPTY_THRESHOLD = 4;
    parameter RANDOM_CYCLES = 1000;

    reg clk;
    reg reset;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;
    wire almost_full;
    wire almost_empty;

    FIFO #(
        .data_width(DATA_WIDTH),
        .fifo_width(FIFO_DEPTH),
        .ALMOST_FULL_THRESHOLD(ALMOST_FULL_THRESHOLD),
        .ALMOST_EMPTY_THRESHOLD(ALMOST_EMPTY_THRESHOLD)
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

    // Independent software reference FIFO
    reg [DATA_WIDTH-1:0] reference_mem [0:FIFO_DEPTH-1];
    integer ref_head;
    integer ref_tail;
    integer ref_count;

    integer i;
    integer errors;
    integer accepted_writes;
    integer accepted_reads;
    integer seed;
    integer random_value;
    reg do_write;
    reg do_read;
    reg [DATA_WIDTH-1:0] expected_data;

    always #5 clk = ~clk;

    // Drive one randomized transaction on each falling edge.
    initial begin
        clk = 0;
        reset = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        ref_head = 0;
        ref_tail = 0;
        ref_count = 0;
        errors = 0;
        accepted_writes = 0;
        accepted_reads = 0;
        seed = 32'h13579BDF;

        repeat (2) @(negedge clk);
        reset = 0;
        @(negedge clk);

        if (empty !== 1'b1 || full !== 1'b0 ||
            almost_empty !== 1'b1 || almost_full !== 1'b0) begin
            $display("FAIL: Reset flags incorrect.");
            errors = errors + 1;
        end else begin
            $display("PASS: Reset flags.");
        end

        // Directed fill to exercise FULL and ALMOST_FULL boundaries.
        $display("---- Directed fill to full ----");
        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
            @(negedge clk);
            wr_en = 1;
            rd_en = 0;
            data_in = 32'h51000000 + i;
            check_transaction();
        end

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        // Directed drain to exercise ALMOST_EMPTY and EMPTY boundaries.
        $display("---- Directed drain to empty ----");
        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
            @(negedge clk);
            wr_en = 0;
            rd_en = 1;
            check_transaction();
        end

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        // Randomized read/write combinations.
        $display("---- Randomized testing: %0d cycles ----", RANDOM_CYCLES);
        for (i = 0; i < RANDOM_CYCLES; i = i + 1) begin
            @(negedge clk);
            random_value = $random(seed);
            wr_en = random_value[0];
            rd_en = random_value[1];
            data_in = $random(seed);
            check_transaction();
        end

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        $display("----------------------------------------");
        $display("Randomized verification finished.");
        $display("Accepted writes = %0d", accepted_writes);
        $display("Accepted reads  = %0d", accepted_reads);
        $display("Remaining model occupancy = %0d", ref_count);

        if (errors == 0) begin
            $display("========== ALL RANDOMIZED FIFO TESTS PASSED ==========");
        end else begin
            $display("========== FIFO TEST FAILED: %0d ERRORS ==========", errors);
        end

        #10;
        $finish;
    end

    // Compare each accepted DUT operation with the reference FIFO.
    task check_transaction;
        begin
            @(posedge clk);

            // Determine acceptance using the model state BEFORE this edge.
            do_write = wr_en && (ref_count < FIFO_DEPTH);
            do_read  = rd_en && (ref_count > 0);

            if (do_read)
                expected_data = reference_mem[ref_head];

            // Update reference model for accepted operations.
            if (do_write) begin
                reference_mem[ref_tail] = data_in;
                ref_tail = (ref_tail + 1) % FIFO_DEPTH;
                accepted_writes = accepted_writes + 1;
            end

            if (do_read) begin
                ref_head = (ref_head + 1) % FIFO_DEPTH;
                accepted_reads = accepted_reads + 1;
            end

            if (do_write && !do_read)
                ref_count = ref_count + 1;
            else if (!do_write && do_read)
                ref_count = ref_count - 1;

            #1;

            if (do_read && data_out !== expected_data) begin
                $display("ERROR at %0t: Expected data=%h, DUT data=%h",
                         $time, expected_data, data_out);
                errors = errors + 1;
            end

            if (full !== (ref_count == FIFO_DEPTH)) begin
                $display("ERROR at %0t: FULL mismatch. Model count=%0d, DUT full=%b",
                         $time, ref_count, full);
                errors = errors + 1;
            end

            if (empty !== (ref_count == 0)) begin
                $display("ERROR at %0t: EMPTY mismatch. Model count=%0d, DUT empty=%b",
                         $time, ref_count, empty);
                errors = errors + 1;
            end

            if (almost_full !== (ref_count >= ALMOST_FULL_THRESHOLD)) begin
                $display("ERROR at %0t: ALMOST_FULL mismatch. Model count=%0d, DUT AF=%b",
                         $time, ref_count, almost_full);
                errors = errors + 1;
            end

            if (almost_empty !== (ref_count <= ALMOST_EMPTY_THRESHOLD)) begin
                $display("ERROR at %0t: ALMOST_EMPTY mismatch. Model count=%0d, DUT AE=%b",
                         $time, ref_count, almost_empty);
                errors = errors + 1;
            end
        end
    endtask

endmodule
