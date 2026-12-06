`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 12:39:50 PM
// Design Name: 
// Module Name: riscv_processor_tb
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


module riscv_processor_tb;

    // Processor inputs
    reg clk;
    reg reset;
    reg cycle_en;

    // Processor outputs
    wire wb_valid_out;
    wire [4:0] wb_rd_out;
    wire [31:0] wb_data_out;

    integer cycle_count;

    // Instantiate processor
    riscv_processor dut(.clk(clk), .reset(reset), .cycle_en(cycle_en), .wb_valid_out(wb_valid_out), .wb_rd_out(wb_rd_out), .wb_data_out(wb_data_out));

    // Generate 100 MHz clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin

        // Initialize inputs
        reset = 1'b1;
        cycle_en = 1'b0;

        // Reset processor
        repeat (3) @(negedge clk);

        reset = 1'b0;
        cycle_en = 1'b1;

        // Run processor for 500 enabled cycles
        repeat (500) @(negedge clk);

        // Pause processor
        cycle_en = 1'b0;

        repeat (10) @(negedge clk);

        // Resume processor
        cycle_en = 1'b1;

        repeat (100) @(negedge clk);

        // Stop processor
        cycle_en = 1'b0;

        $display("Simulation completed.");
        $finish;

    end

    // Monitor processor writeback
    always @(posedge clk) begin

        if (reset) begin
            cycle_count = 0;
        end

        else if (cycle_en) begin

            cycle_count = cycle_count + 1;

            // Wait for register updates
            #1;

            if (wb_valid_out) begin
                $display(
                    "Cycle %0d: x%0d = 0x%08h",
                    cycle_count,
                    wb_rd_out,
                    wb_data_out
                );
            end

            else begin
                $display(
                    "Cycle %0d: No register write",
                    cycle_count
                );
            end

        end

    end

endmodule