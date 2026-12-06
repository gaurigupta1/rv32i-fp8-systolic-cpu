`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 11:58:09 AM
// Design Name: 
// Module Name: ex_mem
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

module ex_mem(
    input wire clk,
    input wire reset,
    input wire cycle_en,
    input wire stall,
    input wire flush,

    // Instruction validity
    input wire valid_in,

    // Execution results
    input wire [31:0] alu_result_in,
    input wire [31:0] store_data_in,
    input wire [31:0] pc_plus_4_in,
    input wire [4:0] rd_in,

    // Memory and writeback control signals
    input wire mem_read_in,
    input wire mem_write_in,
    input wire reg_write_in,
    input wire [1:0] wb_sel_in,

    // Instruction validity
    output reg valid_out,

    // Execution results
    output reg [31:0] alu_result_out,
    output reg [31:0] store_data_out,
    output reg [31:0] pc_plus_4_out,
    output reg [4:0] rd_out,

    // Memory and writeback control signals
    output reg mem_read_out,
    output reg mem_write_out,
    output reg reg_write_out,
    output reg [1:0] wb_sel_out
);

    always @(posedge clk) begin

        // Reset or insert pipeline bubble
        if (reset || (cycle_en && flush)) begin

            valid_out      <= 1'b0;

            alu_result_out <= 32'd0;
            store_data_out <= 32'd0;
            pc_plus_4_out  <= 32'd0;
            rd_out         <= 5'd0;

            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            reg_write_out  <= 1'b0;
            wb_sel_out     <= 2'd0;

        end

        // Capture execution results
        else if (cycle_en && !stall) begin

            valid_out      <= valid_in;

            alu_result_out <= alu_result_in;
            store_data_out <= store_data_in;
            pc_plus_4_out  <= pc_plus_4_in;
            rd_out         <= rd_in;

            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            reg_write_out  <= reg_write_in;
            wb_sel_out     <= wb_sel_in;

        end

    end

endmodule