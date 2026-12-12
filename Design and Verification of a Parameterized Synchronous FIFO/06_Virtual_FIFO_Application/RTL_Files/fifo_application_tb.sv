
`timescale 1ns / 1ps

module fifo_application_tb;

    wire [15:0] received_data_0;
    wire low_data_warning_0;

    // Device Under Test
    fifo_application_bd_wrapper DUT (
        .received_data_0(received_data_0),
        .low_data_warning_0(low_data_warning_0)
    );

    initial begin
        $display("FIFO APPLICATION SIMULATION STARTED");

        $monitor("Time=%0t | Received Data=%h | Low Data Warning=%b",
                 $time, received_data_0, low_data_warning_0);

        #2000;

        $display("FIFO APPLICATION SIMULATION COMPLETED");
        $finish;
    end

endmodule
