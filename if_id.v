`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 11:54:14 AM
// Design Name: 
// Module Name: if_id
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

module if_id(
    input wire clk,
    input wire reset,
    input wire cycle_en,
    input wire stall,
    input wire flush,

    input wire valid_in,
    input wire [31:0] pc_in,
    input wire [31:0] pc_plus_4_in,
    input wire [31:0] instruction_in,

    output reg valid_out,
    output reg [31:0] pc_out,
    output reg [31:0] pc_plus_4_out,
    output reg [31:0] instruction_out
);

    always @(posedge clk) begin

        // Reset pipeline register
        if (reset) begin
            valid_out       <= 1'b0;
            pc_out          <= 32'd0;
            pc_plus_4_out   <= 32'd0;
            instruction_out <= 32'h00000013;
        end

        else if (cycle_en) begin

            // Insert a bubble
            if (flush) begin
                valid_out       <= 1'b0;
                pc_out          <= 32'd0;
                pc_plus_4_out   <= 32'd0;
                instruction_out <= 32'h00000013;
            end

            // Capture fetched instruction
            else if (!stall) begin
                valid_out       <= valid_in;
                pc_out          <= pc_in;
                pc_plus_4_out   <= pc_plus_4_in;
                instruction_out <= instruction_in;
            end

        end
    end

endmodule