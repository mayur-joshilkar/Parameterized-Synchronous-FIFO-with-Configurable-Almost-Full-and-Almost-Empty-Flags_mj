`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer:Mayur Joshilkar
// 
// Create Date: 01.10.2026 23:51:01
// Design Name: FIFO Project final year 
// Module Name: fifo_testbench_32x32
// Project Name: 
// Target Devices: FPGA (communication module)
// Description: 
// 
//////////////////////////////////////////////////////////////////////////////////
module fifo_testbench_32x32;
parameter data_width=32;
parameter fifo_width=32;
reg [data_width-1:0] data_in;
reg wr_en;
reg rd_en;
reg clk;
reg reset;
wire [data_width-1:0] data_out;
wire full ;
wire empty;
wire almost_full;
wire almost_empty;
FIFO #(
    .data_width(data_width),
    .fifo_width(fifo_width),
    .ALMOST_FULL_THRESHOLD(28),
    .ALMOST_EMPTY_THRESHOLD(4)
)
dut(.data_out(data_out),
    .data_in(data_in),
    .full(full),
    .empty(empty),
    .almost_full(almost_full),
    .almost_empty(almost_empty),
    .rd_en(rd_en),
    .wr_en(wr_en),
    .reset(reset),
    .clk(clk));
// clock generation
initial begin 

clk=0;
forever #5clk = ~clk;
end

always @(posedge clk) begin   ///assertionnnnnnnnnns
    if (full && empty)
        $display("ASSERTION FAIL: FIFO cannot be FULL and EMPTY at the same time!");
end

always @(posedge clk) begin
    if (full && wr_en && !rd_en)
        $display("INFO: Write attempted while FIFO is FULL.");
end

always @(posedge clk) begin
    if (empty && rd_en && !wr_en)
        $display("INFO: Read attempted while FIFO is EMPTY.");
end

// test sequence 
integer i;

initial begin
    // Initial values
    reset = 1;
    wr_en = 0;
    rd_en = 0;
    data_in = 0;

    // Reset FIFO
    #20;
    reset = 0;
    
    #5;

if (empty !== 1'b1 || almost_empty !== 1'b1)
    $display("FAIL: Reset flags are incorrect!");
else
    $display("PASS: Reset flags are correct.");

    // Write 28 values
    // Write first 4 values
for (i = 0; i < 28; i = i + 1) begin
    @(negedge clk);
    wr_en = 1;
    data_in = 32'h00001000 + i;
end

@(negedge clk);
wr_en = 0;

#1;

// Check Almost-Full condition
if (almost_full !== 1'b1 || full !== 1'b0)
    $display("FAIL: Almost-Full flag is incorrect!");
else
    $display("PASS: Almost-Full flag is correct.");
    
    // Write remaining 4 values to make FIFO full
for (i = 28; i < 32; i = i + 1) begin
    @(negedge clk);
    wr_en = 1;
    data_in = 32'h00001000 + i;
end

@(negedge clk);
wr_en = 0;
    // Stop writing
    
#5;

if (full !== 1'b1)
    $display("FAIL: Full flag is incorrect!");
else
    $display("PASS: Full flag is correct.");
    
// --------------------
// OVERFLOW TEST HERE
// --------------------
@(negedge clk);
wr_en = 1;
data_in = 32'hFFFFFFFF;

@(negedge clk);
wr_en = 0;


#5;

if (full !== 1'b1)
    $display("FAIL: Overflow protection failed!");
else
    $display("PASS: Overflow protection is correct.");

/// Read first 28 values
for (i = 0; i < 28; i = i + 1) begin
    @(negedge clk);
    rd_en = 1;

    @(posedge clk);
    #1; // Wait for data_out to update

    if (data_out !== (32'h00001000 + i))
        $display("FAIL: Data mismatch! Expected=%h, Got=%h", (32'h00001000 + i), data_out);
    else
        $display("PASS: Data correct. Expected=%h, Got=%h", (32'h00001000 + i), data_out);
end

@(negedge clk);
rd_en = 0;

#1;

// Check Almost-Empty condition
if (almost_empty !== 1'b1 || empty !== 1'b0)
    $display("FAIL: Almost-Empty flag is incorrect!");
else
    $display("PASS: Almost-Empty flag is correct.");
    
// Read remaining 4 values
for (i = 28; i < 32; i = i + 1) begin
    @(negedge clk);
    rd_en = 1;

    @(posedge clk);
    #1;

    if (data_out !== (32'h00001000 + i))
        $display("FAIL: Data mismatch! Expected=%h, Got=%h", (32'h00001000 + i), data_out);
    else
        $display("PASS: Data correct. Expected=%h, Got=%h", (32'h00001000 + i), data_out);
end

@(negedge clk);
rd_en = 0;

#5;

// Check Empty flag
if (empty !== 1'b1)
    $display("FAIL: Empty flag is incorrect!");
else
    $display("PASS: Empty flag is correct.");
    

// UNDERFLOW TEST: try reading when FIFO is empty
@(negedge clk);
rd_en = 1;

@(negedge clk);
rd_en = 0;

#5;

if (empty !== 1'b1)
    $display("FAIL: Underflow protection failed!");
else
    $display("PASS: Underflow protection is correct.");

// -----------------------------
// SIMULTANEOUS READ + WRITE TEST
// -----------------------------

// Write 4 values into FIFO
for (i = 0; i < 4; i = i + 1) begin
    @(negedge clk);
    wr_en = 1;
    data_in = 32'hA0000000 + i;
end

@(negedge clk);
wr_en = 0;

// Perform simultaneous read and write
@(negedge clk);
wr_en = 1;
rd_en = 1;
data_in = 32'hFFFFFFFF;

@(negedge clk);
wr_en = 0;
rd_en = 0;

#5;
if (data_out !== 32'hA0000000)
    $display("FAIL: Simultaneous read data is incorrect!");
else
    $display("PASS: Simultaneous read data is correct.");

// Verify remaining FIFO data, including FFFF
for (i = 1; i <= 4; i = i + 1) begin
    @(negedge clk);
    rd_en = 1;

    @(posedge clk);
    #1;

    if (data_out !== ((i < 4) ? (32'hA0000000 + i) : 32'hFFFFFFFF))
        $display("FAIL: Remaining FIFO data mismatch!");
    else
        $display("PASS: Remaining FIFO data is correct. Got=%h", data_out);
end

@(negedge clk);
rd_en = 0;

#1;

if (empty !== 1'b1)
    $display("FAIL: FIFO is not empty after final read!");
else
    $display("PASS: FIFO is empty after final read.");

#10;
$finish;

end
      
       initial begin
        $monitor("Time=%0t | reset=%b | wr_en=%b | rd_en=%b | data_in=%h | data_out=%h | full=%b | empty=%b | almost_full=%b | almost_empty=%b",
         $time, reset, wr_en, rd_en, data_in, data_out,
         full, empty, almost_full, almost_empty);
    end
 
 


endmodule
