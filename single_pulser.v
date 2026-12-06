`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 12:11:09 PM
// Design Name: 
// Module Name: single_pulser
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


module single_pulser(
    input wire clk,
    input wire reset,
    input wire button_in,

    output wire pulse_out
);

    // Store previous button state
    reg button_prev;

    // Update previous state on every clock cycle
    always @(posedge clk) begin
        if (reset) begin
            button_prev <= 1'b0;
        end
        else begin
            button_prev <= button_in;
        end
    end

    // Detect rising edge of button signal
    assign pulse_out = !reset && button_in && !button_prev;

endmodule
