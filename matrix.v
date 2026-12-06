`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 01:06:29 PM
// Design Name: 
// Module Name: matrix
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


module Matrix(

    input wire clk,
    input wire reset,
    input wire cycle_en,
    input wire start,
    input wire [5:0] bias,

    input wire [7:0] a00, a01, a02,
                     a10, a11, a12,
                     a20, a21, a22,

    input wire [7:0] b00, b01, b02,
                     b10, b11, b12,
                     b20, b21, b22,

    output wire busy,
    output wire done,

    output wire [7:0] c00, c01, c02,
                      c10, c11, c12,
                      c20, c21, c22

    );
    
    wire clear;

    // Input values for systolic array
    reg [7:0] a_row0, a_row1, a_row2;
    reg [7:0] b_col0, b_col1, b_col2;

    // Horizontal connections
    wire [7:0] ah_0_1, ah_0_2;
    wire [7:0] ah_1_1, ah_1_2;
    wire [7:0] ah_2_1, ah_2_2;

    // Vertical connections
    wire [7:0] bv_1_0, bv_1_1, bv_1_2;
    wire [7:0] bv_2_0, bv_2_1, bv_2_2;

    reg [5:0] bias_r;

    reg busy_r = 1'b0;
    reg done_r = 1'b0;

    reg [2:0] cnt;

    // Latched matrices
    reg [7:0] A00, A01, A02;
    reg [7:0] A10, A11, A12;
    reg [7:0] A20, A21, A22;

    reg [7:0] B00, B01, B02;
    reg [7:0] B10, B11, B12;
    reg [7:0] B20, B21, B22;

    // Accept new operation only when enabled and idle
    wire accept;

    assign accept = cycle_en && start && !busy_r;
    assign clear = reset || accept;

    assign busy = busy_r;
    assign done = done_r;

    // Processing element accumulators
    wire [7:0] acc00, acc01, acc02;
    wire [7:0] acc10, acc11, acc12;
    wire [7:0] acc20, acc21, acc22;

    // Row 0
    PE pe00(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(a_row0),
        .b_in(b_col0),
        .a_out(ah_0_1),
        .b_out(bv_1_0),
        .acc(acc00)
    );

    PE pe01(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(ah_0_1),
        .b_in(b_col1),
        .a_out(ah_0_2),
        .b_out(bv_1_1),
        .acc(acc01)
    );

    PE pe02(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(ah_0_2),
        .b_in(b_col2),
        .a_out(),
        .b_out(bv_1_2),
        .acc(acc02)
    );

    // Row 1
    PE pe10(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(a_row1),
        .b_in(bv_1_0),
        .a_out(ah_1_1),
        .b_out(bv_2_0),
        .acc(acc10)
    );

    PE pe11(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(ah_1_1),
        .b_in(bv_1_1),
        .a_out(ah_1_2),
        .b_out(bv_2_1),
        .acc(acc11)
    );

    PE pe12(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(ah_1_2),
        .b_in(bv_1_2),
        .a_out(),
        .b_out(bv_2_2),
        .acc(acc12)
    );

    // Row 2
    PE pe20(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(a_row2),
        .b_in(bv_2_0),
        .a_out(ah_2_1),
        .b_out(),
        .acc(acc20)
    );

    PE pe21(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(ah_2_1),
        .b_in(bv_2_1),
        .a_out(ah_2_2),
        .b_out(),
        .acc(acc21)
    );

    PE pe22(
        .clk(clk),
        .cycle_en(cycle_en),
        .clear(clear),
        .bias(bias_r),
        .a_in(ah_2_2),
        .b_in(bv_2_2),
        .a_out(),
        .b_out(),
        .acc(acc22)
    );

    // Systolic array input scheduling
    always @(*) begin

        a_row0 = 8'h00;
        a_row1 = 8'h00;
        a_row2 = 8'h00;

        b_col0 = 8'h00;
        b_col1 = 8'h00;
        b_col2 = 8'h00;

        if (busy_r) begin
            case (cnt)

                3'd1: begin
                    a_row0 = A00;
                    b_col0 = B00;
                end

                3'd2: begin
                    a_row0 = A01;
                    a_row1 = A10;

                    b_col0 = B10;
                    b_col1 = B01;
                end

                3'd3: begin
                    a_row0 = A02;
                    a_row1 = A11;
                    a_row2 = A20;

                    b_col0 = B20;
                    b_col1 = B11;
                    b_col2 = B02;
                end

                3'd4: begin
                    a_row1 = A12;
                    a_row2 = A21;

                    b_col1 = B21;
                    b_col2 = B12;
                end

                3'd5: begin
                    a_row2 = A22;
                    b_col2 = B22;
                end

                default: begin
                    // Cycles 6 and 7: zero inputs
                end

            endcase
        end
    end

    // Sequential control
    always @(posedge clk) begin
        if (reset) begin
            busy_r <= 1'b0;
            done_r <= 1'b0;
            cnt <= 3'd0;

            A00 <= 8'h00;
            A01 <= 8'h00;
            A02 <= 8'h00;
            A10 <= 8'h00;
            A11 <= 8'h00;
            A12 <= 8'h00;
            A20 <= 8'h00;
            A21 <= 8'h00;
            A22 <= 8'h00;

            B00 <= 8'h00;
            B01 <= 8'h00;
            B02 <= 8'h00;
            B10 <= 8'h00;
            B11 <= 8'h00;
            B12 <= 8'h00;
            B20 <= 8'h00;
            B21 <= 8'h00;
            B22 <= 8'h00;
        end

        else if (cycle_en) begin

            // Setup cycle
            if (accept) begin
                busy_r <= 1'b1;
                done_r <= 1'b0;
                cnt <= 3'd1;

                A00 <= a00;
                A01 <= a01;
                A02 <= a02;
                A10 <= a10;
                A11 <= a11;
                A12 <= a12;
                A20 <= a20;
                A21 <= a21;
                A22 <= a22;

                B00 <= b00;
                B01 <= b01;
                B02 <= b02;
                B10 <= b10;
                B11 <= b11;
                B12 <= b12;
                B20 <= b20;
                B21 <= b21;
                B22 <= b22;
            end

            // Computation cycles
            else if (busy_r) begin
                if (cnt == 3'd7) begin
                    busy_r <= 1'b0;
                    done_r <= 1'b1;
                    cnt <= 3'd0;
                end
                else begin
                    cnt <= cnt + 3'd1;
                end
            end

        end
    end

    // Capture exponent bias
    always @(posedge clk) begin
        if (reset)
            bias_r <= 6'd0;

        else if (accept)
            bias_r <= bias;
    end

    // Matrix outputs
    assign c00 = done_r ? acc00 : 8'h00;
    assign c01 = done_r ? acc01 : 8'h00;
    assign c02 = done_r ? acc02 : 8'h00;

    assign c10 = done_r ? acc10 : 8'h00;
    assign c11 = done_r ? acc11 : 8'h00;
    assign c12 = done_r ? acc12 : 8'h00;

    assign c20 = done_r ? acc20 : 8'h00;
    assign c21 = done_r ? acc21 : 8'h00;
    assign c22 = done_r ? acc22 : 8'h00;

endmodule
