`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/26/2026 12:10:11 PM
// Design Name: 
// Module Name: debouncer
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


module debouncer(
    input wire clk,
    input wire reset,
    input wire button_in,

    output reg button_out
);

    // Synchronization registers
    reg sync_1;
    reg sync_2;

    // Debounce counter
    reg [19:0] counter;

    localparam MAX_COUNT = 20'd999999;

    // Synchronize the asynchronous button input
    always @(posedge clk) begin
        if (reset) begin
            sync_1 <= 1'b0;
            sync_2 <= 1'b0;
        end
        else begin
            sync_1 <= button_in;
            sync_2 <= sync_1;
        end
    end

    // Debounce logic
    always @(posedge clk) begin
        if (reset) begin
            counter    <= 20'd0;
            button_out <= 1'b0;
        end
        else begin

            // Input matches current stable output
            if (sync_2 == button_out) begin
                counter <= 20'd0;
            end

            // Input has remained stable long enough
            else if (counter == MAX_COUNT) begin
                button_out <= sync_2;
                counter    <= 20'd0;
            end

            // Wait for input to stabilize
            else begin
                counter <= counter + 20'd1;
            end

        end
    end

endmodule