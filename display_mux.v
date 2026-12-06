`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 12:16:46 PM
// Design Name: 
// Module Name: display_mux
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


module display_mux(
    input wire clk,
    input wire reset,
    input wire valid,

    input wire [15:0] display_data,

    output wire [6:0] seg,
    output reg [3:0] an,
    output wire dp
);

    // Display refresh counter
    reg [17:0] refresh_counter;

    // Current hexadecimal digit
    reg [3:0] hex_digit;

    wire [1:0] digit_select;

    // Continuously increment refresh counter
    always @(posedge clk) begin
        if (reset) begin
            refresh_counter <= 18'd0;
        end
        else begin
            refresh_counter <= refresh_counter + 18'd1;
        end
    end

    // Select one of the four digits
    assign digit_select = refresh_counter[17:16];

    // Digit selection and anode control
    always @(*) begin
        case (digit_select)

            // Rightmost digit
            2'b00: begin
                an = 4'b1110;
                hex_digit = display_data[3:0];
            end

            // Second digit from right
            2'b01: begin
                an = 4'b1101;
                hex_digit = display_data[7:4];
            end

            // Third digit from right
            2'b10: begin
                an = 4'b1011;
                hex_digit = display_data[11:8];
            end

            // Leftmost digit
            2'b11: begin
                an = 4'b0111;
                hex_digit = display_data[15:12];
            end

            default: begin
                an = 4'b1111;
                hex_digit = 4'd0;
            end

        endcase
    end

    // Seven-segment decoder
    seven_seg_decoder decoder_unit(.hex(hex_digit), .valid(valid), .seg(seg));

    // Disable decimal point
    assign dp = 1'b1;

endmodule