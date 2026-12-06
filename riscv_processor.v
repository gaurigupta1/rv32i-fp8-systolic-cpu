`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 12:06:43 PM
// Design Name: 
// Module Name: riscv_processor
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


module riscv_processor(
    input wire clk,
    input wire reset,
    input wire cycle_en,

    // Captured writeback information for Basys 3
    output reg wb_valid_out,
    output reg [4:0] wb_rd_out,
    output reg [31:0] wb_data_out
);

    // Fetch stage signals (IF)
    wire [31:0] if_pc;
    wire [31:0] if_pc_plus_4;
    wire [31:0] if_instruction;

    // Decode stage signals (ID)
    wire id_valid;

    wire [31:0] id_pc;
    wire [31:0] id_pc_plus_4;
    wire [31:0] id_instruction;

    wire [4:0] id_rs1;
    wire [4:0] id_rs2;
    wire [4:0] id_rd;

    wire [31:0] id_rs1_data;
    wire [31:0] id_rs2_data;
    wire [31:0] id_imm;

    wire [2:0] id_alu_op;
    wire id_alu_src;

    wire id_reg_write;
    wire id_mem_read;
    wire id_mem_write;
    wire [1:0] id_wb_sel;

    wire id_branch;
    wire [2:0] id_branch_type;
    wire id_jal;
    wire id_jalr;
    wire id_matmul;

    wire id_use_rs1;
    wire id_use_rs2;

    // Execute stage signals (EX)
    wire ex_valid;

    wire [31:0] ex_pc;
    wire [31:0] ex_pc_plus_4;

    wire [31:0] ex_rs1_data;
    wire [31:0] ex_rs2_data;
    wire [31:0] ex_imm;

    wire [4:0] ex_rd;

    wire [2:0] ex_alu_op;
    wire ex_alu_src;

    wire ex_reg_write;
    wire ex_mem_read;
    wire ex_mem_write;
    wire [1:0] ex_wb_sel;

    wire ex_branch;
    wire [2:0] ex_branch_type;
    wire ex_jal;
    wire ex_jalr;
    wire ex_matmul;

    wire [31:0] ex_alu_result;
    wire [31:0] ex_store_data;

    wire ex_branch_taken;
    wire ex_redirect;
    wire [31:0] ex_redirect_pc;

    // Memory stage signals (MEM)
    wire mem_valid;

    wire [31:0] mem_alu_result;
    wire [31:0] mem_store_data;
    wire [31:0] mem_pc_plus_4;

    wire [4:0] mem_rd;

    wire mem_mem_read;
    wire mem_mem_write;
    wire mem_reg_write;
    wire [1:0] mem_wb_sel;

    wire [31:0] mem_read_data;

    // Writeback stage signals (WB)
    wire wb_valid;

    wire [31:0] wb_alu_result;
    wire [31:0] wb_read_data;
    wire [31:0] wb_pc_plus_4;

    wire [4:0] wb_rd;

    wire wb_reg_write;
    wire [1:0] wb_wb_sel;

    wire [31:0] wb_write_data;
    wire [4:0] wb_write_rd;
    wire wb_write_enable;

    // Pipeline control signals
    wire raw_stall;
    wire pc_stall;

    wire if_id_stall;
    wire if_id_flush;

    wire id_ex_stall;
    wire id_ex_flush;

    wire ex_mem_stall;
    wire ex_mem_flush;

    wire mem_wb_stall;
    wire mem_wb_flush;

    // MATMUL wrapper signals
    wire matmul_start;
    wire matmul_busy;
    wire matmul_done;

    wire matmul_mem_select;

    wire [31:0] matmul_mem_address;
    wire [31:0] matmul_mem_write_data;

    wire matmul_mem_read;
    wire matmul_mem_write;

    // Shared data memory signals
    wire shared_mem_valid;
    wire shared_mem_read;
    wire shared_mem_write;

    wire [31:0] shared_mem_address;
    wire [31:0] shared_mem_write_data;

    // Fetch Stage
    fetch_stage fetch_unit(.clk(clk), .reset(reset), .cycle_en(cycle_en), .stall(pc_stall), .redirect(ex_redirect), .redirect_pc(ex_redirect_pc), .pc(if_pc), .pc_plus_4(if_pc_plus_4), .instruction(if_instruction));

    // IF/ID Pipeline Register
    if_id if_id_reg(.clk(clk), .reset(reset), .cycle_en(cycle_en), .stall(if_id_stall), .flush(if_id_flush), .valid_in(1'b1), .pc_in(if_pc), .pc_plus_4_in(if_pc_plus_4), .instruction_in(if_instruction), 
    .valid_out(id_valid), .pc_out(id_pc), .pc_plus_4_out(id_pc_plus_4), .instruction_out(id_instruction));

    // Decode Stage
    decode_stage decode_unit(
        .instruction(id_instruction),

        .rs1(id_rs1),
        .rs2(id_rs2),
        .rd(id_rd),

        .imm(id_imm),
        .alu_op(id_alu_op),
        .alu_src(id_alu_src),

        .reg_write(id_reg_write),
        .mem_read(id_mem_read),
        .mem_write(id_mem_write),
        .wb_sel(id_wb_sel),

        .branch(id_branch),
        .branch_type(id_branch_type),
        .jal(id_jal),
        .jalr(id_jalr),
        .matmul(id_matmul),

        .use_rs1(id_use_rs1),
        .use_rs2(id_use_rs2)
    );

    // Register File
    register_file reg_file(
        .clk(clk),
        .reset(reset),
        .cycle_en(cycle_en),

        .reg_write(wb_write_enable),

        .rs1(id_rs1),
        .rs2(id_rs2),
        .rd(wb_write_rd),
        .write_data(wb_write_data),

        .rs1_data(id_rs1_data),
        .rs2_data(id_rs2_data)
    );


    // ID/EX Pipeline Register
    id_ex id_ex_reg(
        .clk(clk),
        .reset(reset),
        .cycle_en(cycle_en),

        .stall(id_ex_stall),
        .flush(id_ex_flush),

        .valid_in(id_valid),

        .pc_in(id_pc),
        .pc_plus_4_in(id_pc_plus_4),

        .rs1_data_in(id_rs1_data),
        .rs2_data_in(id_rs2_data),
        .imm_in(id_imm),
        .rd_in(id_rd),

        .alu_op_in(id_alu_op),
        .alu_src_in(id_alu_src),

        .reg_write_in(id_reg_write),
        .mem_read_in(id_mem_read),
        .mem_write_in(id_mem_write),
        .wb_sel_in(id_wb_sel),

        .branch_in(id_branch),
        .branch_type_in(id_branch_type),
        .jal_in(id_jal),
        .jalr_in(id_jalr),
        .matmul_in(id_matmul),

        .valid_out(ex_valid),

        .pc_out(ex_pc),
        .pc_plus_4_out(ex_pc_plus_4),

        .rs1_data_out(ex_rs1_data),
        .rs2_data_out(ex_rs2_data),
        .imm_out(ex_imm),
        .rd_out(ex_rd),

        .alu_op_out(ex_alu_op),
        .alu_src_out(ex_alu_src),

        .reg_write_out(ex_reg_write),
        .mem_read_out(ex_mem_read),
        .mem_write_out(ex_mem_write),
        .wb_sel_out(ex_wb_sel),

        .branch_out(ex_branch),
        .branch_type_out(ex_branch_type),
        .jal_out(ex_jal),
        .jalr_out(ex_jalr),
        .matmul_out(ex_matmul)
    );

    // Execute Stage
    execute_stage execute_unit(
        .valid(ex_valid),

        .pc(ex_pc),
        .pc_plus_4(ex_pc_plus_4),

        .rs1_data(ex_rs1_data),
        .rs2_data(ex_rs2_data),
        .imm(ex_imm),

        .alu_op(ex_alu_op),
        .alu_src(ex_alu_src),

        .branch(ex_branch),
        .branch_type(ex_branch_type),
        .jal(ex_jal),
        .jalr(ex_jalr),

        .alu_result(ex_alu_result),
        .store_data(ex_store_data),

        .branch_taken(ex_branch_taken),
        .redirect(ex_redirect),
        .redirect_pc(ex_redirect_pc)
    );

    // EX/MEM Pipeline Register
    ex_mem ex_mem_reg(
        .clk(clk),
        .reset(reset),
        .cycle_en(cycle_en),

        .stall(ex_mem_stall),
        .flush(ex_mem_flush),

        .valid_in(ex_valid),

        .alu_result_in(ex_alu_result),
        .store_data_in(ex_store_data),
        .pc_plus_4_in(ex_pc_plus_4),
        .rd_in(ex_rd),

        .mem_read_in(ex_mem_read),
        .mem_write_in(ex_mem_write),
        .reg_write_in(ex_reg_write),
        .wb_sel_in(ex_wb_sel),

        .valid_out(mem_valid),

        .alu_result_out(mem_alu_result),
        .store_data_out(mem_store_data),
        .pc_plus_4_out(mem_pc_plus_4),
        .rd_out(mem_rd),

        .mem_read_out(mem_mem_read),
        .mem_write_out(mem_mem_write),
        .reg_write_out(mem_reg_write),
        .wb_sel_out(mem_wb_sel)
    );


    // MATMUL Wrapper
    matmul_wrapper matmul_unit(
        .clk(clk),
        .reset(reset),
        .cycle_en(cycle_en),

        .start(matmul_start),

        .base_address(ex_rs1_data),
        .bias(ex_rs2_data[5:0]),

        .mem_read_data(mem_read_data),

        .mem_address(matmul_mem_address),
        .mem_write_data(matmul_mem_write_data),

        .mem_read(matmul_mem_read),
        .mem_write(matmul_mem_write),

        .busy(matmul_busy),
        .done(matmul_done)
    );

    // Shared Data Memory Arbitration
    // Select memory address
    assign shared_mem_address = matmul_mem_select ?
                                matmul_mem_address :
                                mem_alu_result;

    // Select memory write data
    assign shared_mem_write_data = matmul_mem_select ?
                                   matmul_mem_write_data :
                                   mem_store_data;

    // Select memory read control
    assign shared_mem_read = matmul_mem_select ?
                             matmul_mem_read :
                             mem_mem_read;

    // Select memory write control
    assign shared_mem_write = matmul_mem_select ?
                              matmul_mem_write :
                              mem_mem_write;

    // Select memory access validity
    assign shared_mem_valid = matmul_mem_select ?
                              1'b1 : mem_valid;

    // Memory Stage
    memory_stage memory_unit(
        .clk(clk),
        .reset(reset),
        .cycle_en(cycle_en),

        .valid(shared_mem_valid),

        .mem_read(shared_mem_read),
        .mem_write(shared_mem_write),

        .alu_result(shared_mem_address),
        .store_data(shared_mem_write_data),

        .read_data(mem_read_data)
    );

    // 1MEM/WB Pipeline Register
    mem_wb mem_wb_reg(
        .clk(clk),
        .reset(reset),
        .cycle_en(cycle_en),

        .stall(mem_wb_stall),
        .flush(mem_wb_flush),

        .valid_in(mem_valid),

        .alu_result_in(mem_alu_result),
        .read_data_in(mem_read_data),
        .pc_plus_4_in(mem_pc_plus_4),
        .rd_in(mem_rd),

        .reg_write_in(mem_reg_write),
        .wb_sel_in(mem_wb_sel),

        .valid_out(wb_valid),

        .alu_result_out(wb_alu_result),
        .read_data_out(wb_read_data),
        .pc_plus_4_out(wb_pc_plus_4),
        .rd_out(wb_rd),

        .reg_write_out(wb_reg_write),
        .wb_sel_out(wb_wb_sel)
    );

    // Writeback Stage
    writeback_stage writeback_unit(
        .valid(wb_valid),
        .reg_write(wb_reg_write),

        .rd(wb_rd),
        .wb_sel(wb_wb_sel),

        .alu_result(wb_alu_result),
        .read_data(wb_read_data),
        .pc_plus_4(wb_pc_plus_4),

        .write_data(wb_write_data),
        .write_rd(wb_write_rd),
        .write_enable(wb_write_enable)
    );

    // Dependency Checker
    dependency_check dependency_unit(
        .id_valid(id_valid),
        .id_rs1(id_rs1),
        .id_rs2(id_rs2),
        .id_use_rs1(id_use_rs1),
        .id_use_rs2(id_use_rs2),

        .ex_valid(ex_valid),
        .ex_reg_write(ex_reg_write),
        .ex_rd(ex_rd),

        .mem_valid(mem_valid),
        .mem_reg_write(mem_reg_write),
        .mem_rd(mem_rd),

        .wb_valid(wb_valid),
        .wb_reg_write(wb_reg_write),
        .wb_rd(wb_rd),

        .stall(raw_stall)
    );


    // Pipeline Controller
    pipeline_control control_unit(
        .raw_stall(raw_stall),

        .id_valid(id_valid),
        .id_branch(id_branch),
        .id_jal(id_jal),
        .id_jalr(id_jalr),

        .ex_valid(ex_valid),
        .ex_redirect(ex_redirect),
        .ex_matmul(ex_matmul),

        .mem_valid(mem_valid),
        .wb_valid(wb_valid),

        .matmul_busy(matmul_busy),
        .matmul_done(matmul_done),

        .pc_stall(pc_stall),

        .if_id_stall(if_id_stall),
        .if_id_flush(if_id_flush),

        .id_ex_stall(id_ex_stall),
        .id_ex_flush(id_ex_flush),

        .ex_mem_stall(ex_mem_stall),
        .ex_mem_flush(ex_mem_flush),

        .mem_wb_stall(mem_wb_stall),
        .mem_wb_flush(mem_wb_flush),

        .matmul_start(matmul_start),
        .matmul_mem_select(matmul_mem_select)
    );


    // Capture Writeback Information
    always @(posedge clk) begin

        if (reset) begin
            wb_valid_out <= 1'b0;
            wb_rd_out    <= 5'd0;
            wb_data_out  <= 32'd0;
        end

        else if (cycle_en) begin

            wb_valid_out <= wb_write_enable;

            if (wb_write_enable) begin
                wb_rd_out   <= wb_write_rd;
                wb_data_out <= wb_write_data;
            end

            else begin
                wb_rd_out   <= 5'd0;
                wb_data_out <= 32'd0;
            end

        end

    end

endmodule
