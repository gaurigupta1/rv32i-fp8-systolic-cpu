`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 12:01:34 PM
// Design Name: 
// Module Name: dependency_check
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

module dependency_check(
    // Instruction in ID
    input wire id_valid,
    input wire [4:0] id_rs1,
    input wire [4:0] id_rs2,
    input wire id_use_rs1,
    input wire id_use_rs2,

    // Instruction in EX
    input wire ex_valid,
    input wire ex_reg_write,
    input wire [4:0] ex_rd,

    // Instruction in MEM
    input wire mem_valid,
    input wire mem_reg_write,
    input wire [4:0] mem_rd,

    // Instruction in WB
    input wire wb_valid,
    input wire wb_reg_write,
    input wire [4:0] wb_rd,

    output wire stall
);

    wire ex_pending;
    wire mem_pending;
    wire wb_pending;

    wire ex_hazard;
    wire mem_hazard;
    wire wb_hazard;

    // Check whether each stage has a pending register write
    assign ex_pending = ex_valid && ex_reg_write &&
                        (ex_rd != 5'd0);

    assign mem_pending = mem_valid && mem_reg_write &&
                         (mem_rd != 5'd0);

    assign wb_pending = wb_valid && wb_reg_write &&
                        (wb_rd != 5'd0);

    // Check dependencies against EX
    assign ex_hazard = ex_pending &&
                       ((id_use_rs1 && (id_rs1 == ex_rd)) ||
                        (id_use_rs2 && (id_rs2 == ex_rd)));

    // Check dependencies against MEM
    assign mem_hazard = mem_pending &&
                        ((id_use_rs1 && (id_rs1 == mem_rd)) ||
                         (id_use_rs2 && (id_rs2 == mem_rd)));

    // Check dependencies against WB
    assign wb_hazard = wb_pending &&
                       ((id_use_rs1 && (id_rs1 == wb_rd)) ||
                        (id_use_rs2 && (id_rs2 == wb_rd)));

    // Stall if a valid instruction has any RAW dependency
    assign stall = id_valid &&
                   (ex_hazard || mem_hazard || wb_hazard);

endmodule
