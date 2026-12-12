
module fifo_producer (
    input  wire        clk,
    input  wire        reset,
    input  wire        full,
    input  wire        almost_full,
    output wire        wr_en,
    output reg  [15:0] data_in
);

    assign wr_en = !(full || almost_full);

    always @(posedge clk) begin
        if (reset)
            data_in <= 16'd1;
        else if (wr_en)
            data_in <= data_in + 1'b1;
    end

endmodule
