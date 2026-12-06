`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 12:19:52 PM
// Design Name: 
// Module Name: top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module top(
    input wire clk,
    input wire btnC,
    input wire [1:0] sw,

    output wire [15:0] led,
    output wire [6:0] seg,
    output wire [3:0] an,
    output wire dp
);


    wire reset;
    wire button_debounced;
    wire cycle_en;

    // Captured writeback information
    wire wb_valid_out;
    wire [4:0] wb_rd_out;
    wire [31:0] wb_data_out;

    // Selected 16-bit display value
    wire [15:0] display_data;

    assign reset = sw[1];
    
    debouncer debounce_unit(.clk(clk), .reset(reset), .button_in(btnC), .button_out(button_debounced));
    single_pulser pulse_unit(.clk(clk), .reset(reset), .button_in(button_debounced), .pulse_out(cycle_en));
    riscv_processor processor_unit(.clk(clk), .reset(reset), .cycle_en(cycle_en), .wb_valid_out(wb_valid_out), .wb_rd_out(wb_rd_out), .wb_data_out(wb_data_out));

    assign display_data = sw[0] ? wb_data_out[31:16] : wb_data_out[15:0];

    display_mux display_unit(.clk(clk), .reset(1'b0), .valid(wb_valid_out), .display_data(display_data), .seg(seg), .an(an), .dp(dp));

    // Destination register number
    assign led[4:0] = wb_valid_out ? wb_rd_out : 5'd0;

    // Selected half of writeback value
    assign led[6] = sw[0];

    // Valid register write indicator
    assign led[15] = wb_valid_out;

    // Disable unused LEDs
    assign led[5] = 1'b0;
    assign led[14:7] = 8'd0;

endmodule