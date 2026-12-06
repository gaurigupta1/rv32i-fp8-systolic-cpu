`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 12:04:03 PM
// Design Name: 
// Module Name: pipeline_control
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


module pipeline_control(
    // Data dependency
    input wire raw_stall,

    // Instruction in ID
    input wire id_valid,
    input wire id_branch,
    input wire id_jal,
    input wire id_jalr,

    // Instruction in EX
    input wire ex_valid,
    input wire ex_redirect,
    input wire ex_matmul,

    // Older instructions
    input wire mem_valid,
    input wire wb_valid,

    // MATMUL wrapper status
    input wire matmul_busy,
    input wire matmul_done,

    // Fetch stage control
    output reg pc_stall,

    // IF/ID control
    output reg if_id_stall,
    output reg if_id_flush,

    // ID/EX control
    output reg id_ex_stall,
    output reg id_ex_flush,

    // EX/MEM control
    output reg ex_mem_stall,
    output reg ex_mem_flush,

    // MEM/WB control
    output reg mem_wb_stall,
    output reg mem_wb_flush,

    // MATMUL control
    output reg matmul_start,
    output reg matmul_mem_select
);

    wire id_control_flow;
    wire ex_matmul_active;
    wire older_drained;

    // Branch or jump in decode stage
    assign id_control_flow = id_valid &&
                             (id_branch || id_jal || id_jalr);

    // Valid MATMUL instruction in execute stage
    assign ex_matmul_active = ex_valid && ex_matmul;

    // Check whether older instructions have completed
    assign older_drained = !mem_valid && !wb_valid;

    // Pipeline control logic
    always @(*) begin

        // Default: all pipeline stages advance normally
        pc_stall = 1'b0;

        if_id_stall = 1'b0;
        if_id_flush = 1'b0;

        id_ex_stall = 1'b0;
        id_ex_flush = 1'b0;

        ex_mem_stall = 1'b0;
        ex_mem_flush = 1'b0;

        mem_wb_stall = 1'b0;
        mem_wb_flush = 1'b0;

        matmul_start = 1'b0;
        matmul_mem_select = 1'b0;

        // MATMUL execution
        if (ex_matmul_active && !matmul_done) begin

            // Hold younger instructions
            pc_stall = 1'b1;
            if_id_stall = 1'b1;

            // Hold MATMUL in EX
            id_ex_stall = 1'b1;

            // Prevent MATMUL from advancing prematurely
            ex_mem_flush = 1'b1;

            // Start wrapper after older instructions drain
            if (older_drained && !matmul_busy) begin
                matmul_start = 1'b1;
            end

            // Grant wrapper exclusive data memory access
            if (matmul_busy) begin
                matmul_mem_select = 1'b1;
            end

        end

        // Branch or jump resolving in EX
        else if (ex_valid && ex_redirect) begin

            pc_stall = 1'b1;

            // Prevent younger instructions from advancing
            if_id_flush = 1'b1;
            id_ex_flush = 1'b1;

        end

        // RAW dependency in decode stage
        else if (raw_stall) begin

            // Hold fetch and decode
            pc_stall = 1'b1;
            if_id_stall = 1'b1;

            // Insert bubble into EX
            id_ex_flush = 1'b1;

        end

        // Ready branch or jump in decode stage
        else if (id_control_flow) begin

            // Pause fetching
            pc_stall = 1'b1;

            // Do not accept a younger instruction
            if_id_flush = 1'b1;

            // ID/EX advances normally

        end

    end

endmodule
