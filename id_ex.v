`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 11:56:41 AM
// Design Name: 
// Module Name: id_ex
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


module id_ex(
    input wire clk,
    input wire reset,
    input wire cycle_en,
    input wire stall,
    input wire flush,

    // Instruction validity
    input wire valid_in,

    // Instruction addresses
    input wire [31:0] pc_in,
    input wire [31:0] pc_plus_4_in,

    // Register operands and immediate
    input wire [31:0] rs1_data_in,
    input wire [31:0] rs2_data_in,
    input wire [31:0] imm_in,
    input wire [4:0] rd_in,

    // ALU control signals
    input wire [2:0] alu_op_in,
    input wire alu_src_in,

    // Memory and writeback control signals
    input wire reg_write_in,
    input wire mem_read_in,
    input wire mem_write_in,
    input wire [1:0] wb_sel_in,

    // Branch, jump, and MATMUL control signals
    input wire branch_in,
    input wire [2:0] branch_type_in,
    input wire jal_in,
    input wire jalr_in,
    input wire matmul_in,

    // Instruction validity
    output reg valid_out,

    // Instruction addresses
    output reg [31:0] pc_out,
    output reg [31:0] pc_plus_4_out,

    // Register operands and immediate
    output reg [31:0] rs1_data_out,
    output reg [31:0] rs2_data_out,
    output reg [31:0] imm_out,
    output reg [4:0] rd_out,

    // ALU control signals
    output reg [2:0] alu_op_out,
    output reg alu_src_out,

    // Memory and writeback control signals
    output reg reg_write_out,
    output reg mem_read_out,
    output reg mem_write_out,
    output reg [1:0] wb_sel_out,

    // Branch, jump, and MATMUL control signals
    output reg branch_out,
    output reg [2:0] branch_type_out,
    output reg jal_out,
    output reg jalr_out,
    output reg matmul_out
);

    always @(posedge clk) begin

        // Reset or insert pipeline bubble
        if (reset || (cycle_en && flush)) begin

            valid_out     <= 1'b0;

            pc_out        <= 32'd0;
            pc_plus_4_out <= 32'd0;

            rs1_data_out  <= 32'd0;
            rs2_data_out  <= 32'd0;
            imm_out       <= 32'd0;
            rd_out        <= 5'd0;

            alu_op_out    <= 3'd0;
            alu_src_out   <= 1'b0;

            reg_write_out <= 1'b0;
            mem_read_out  <= 1'b0;
            mem_write_out <= 1'b0;
            wb_sel_out    <= 2'd0;

            branch_out      <= 1'b0;
            branch_type_out <= 3'd0;
            jal_out         <= 1'b0;
            jalr_out        <= 1'b0;
            matmul_out      <= 1'b0;

        end

        // Capture decoded instruction
        else if (cycle_en && !stall) begin

            valid_out     <= valid_in;

            pc_out        <= pc_in;
            pc_plus_4_out <= pc_plus_4_in;

            rs1_data_out  <= rs1_data_in;
            rs2_data_out  <= rs2_data_in;
            imm_out       <= imm_in;
            rd_out        <= rd_in;

            alu_op_out    <= alu_op_in;
            alu_src_out   <= alu_src_in;

            reg_write_out <= reg_write_in;
            mem_read_out  <= mem_read_in;
            mem_write_out <= mem_write_in;
            wb_sel_out    <= wb_sel_in;

            branch_out      <= branch_in;
            branch_type_out <= branch_type_in;
            jal_out         <= jal_in;
            jalr_out        <= jalr_in;
            matmul_out      <= matmul_in;

        end

    end

endmodule
