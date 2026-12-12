
module fifo_consumer (
    input  wire        clk,
    input  wire        reset,
    input  wire        empty,
    input  wire        almost_empty,
    input  wire [15:0] data_out,
    output wire        rd_en,
    output reg  [15:0] received_data,
    output reg         low_data_warning
);

    reg rd_pending;

    assign rd_en = !empty;

    always @(posedge clk) begin
        if (reset) begin
            received_data    <= 16'd0;
            low_data_warning <= 1'b0;
            rd_pending       <= 1'b0;
        end
        else begin
            rd_pending       <= rd_en;
            low_data_warning <= almost_empty;

            if (rd_pending)
                received_data <= data_out;
        end
    end

endmodule
