//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025
//Date        : Sat Dec 12 00:04:05 2026
//Host        : SOFTWARE running 64-bit major release  (build 9200)
//Command     : generate_target fifo_application_bd_wrapper.bd
//Design      : fifo_application_bd_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module fifo_application_bd_wrapper
   (low_data_warning_0,
    received_data_0);
  output low_data_warning_0;
  output [15:0]received_data_0;

  wire low_data_warning_0;
  wire [15:0]received_data_0;

  fifo_application_bd fifo_application_bd_i
       (.low_data_warning_0(low_data_warning_0),
        .received_data_0(received_data_0));
endmodule
