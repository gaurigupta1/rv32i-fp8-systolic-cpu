`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 01:08:29 PM
// Design Name: 
// Module Name: processing_element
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


module PE(

    input wire clk,
    input wire cycle_en,
    input wire clear,
    input wire [5:0] bias,

    input wire [7:0] a_in,
    input wire [7:0] b_in,

    output reg [7:0] a_out,
    output reg [7:0] b_out,
    output reg [7:0] acc
    
    );
    
    wire [7:0] p;
    wire [7:0] acc_next;

    // Floating-point multiplication
    CF8Mul cf8mul(
        .a(a_in),
        .b(b_in),
        .bias(bias),
        .p(p)
    );

    // Floating-point accumulation
    CF8Add cf8add(
        .x(acc),
        .y(p),
        .bias(bias),
        .s(acc_next)
    );

    // Propagation and accumulation
    always @(posedge clk) begin
        if (clear) begin
            a_out <= 8'h00;
            b_out <= 8'h00;
            acc <= 8'h00;
        end
        else if (cycle_en) begin
            a_out <= a_in;
            b_out <= b_in;
            acc <= acc_next;
        end
    end
    
endmodule

module CF8Decode(
    input wire [7:0] x,

    output wire sign,
    output wire [3:0] exp,
    output wire [3:0] sig,
    output wire is_zero
);

    assign sign = x[7];
    assign exp = x[6:3];

    assign is_zero = (x[6:3] == 4'd0);

    assign sig = is_zero ? 4'd0 : {1'b1, x[2:0]};

endmodule


module CF8Mul(
    input wire [7:0] a,
    input wire [7:0] b,
    input wire [5:0] bias,

    output reg [7:0] p
);

    wire sa, sb, za, zb;
    wire [3:0] ea, eb, ma, mb;

    CF8Decode dec_a(
        .x(a),
        .sign(sa),
        .exp(ea),
        .sig(ma),
        .is_zero(za)
    );

    CF8Decode dec_b(
        .x(b),
        .sign(sb),
        .exp(eb),
        .sig(mb),
        .is_zero(zb)
    );

    // Result sign
    wire s = sa ^ sb;

    // Significand multiplication
    wire [7:0] m = ma * mb;

    // Normalization
    wire hi = m[7];

    // Fraction, guard, and sticky bits
    wire [2:0] frac = hi ? m[6:4] : m[5:3];

    wire g = hi ? m[3] : m[2];

    wire st = hi ?
              (m[2] | m[1] | m[0]) :
              (m[1] | m[0]);

    // Round to nearest, ties to even
    wire rup = g & (st | frac[0]);

    wire [3:0] fr = {1'b0, frac} + rup;

    // Result exponent
    wire [8:0] e = ea + eb + hi + fr[3] - bias;

    // Assemble FP8 result
    always @(*) begin

        // Zero
        if (za | zb)
            p = 8'h00;

        // Overflow: saturate
        else if (!e[8] && e > 9'd15)
            p = {s, 7'h7F};

        // Underflow
        else if (e[8] || e == 9'd0)
            p = 8'h00;

        // Normal result
        else
            p = {s, e[3:0], fr[2:0]};

    end

endmodule


module CF8Add(
    input wire [7:0] x,
    input wire [7:0] y,
    input wire [5:0] bias,

    output reg [7:0] s
);

    wire sx, sy, zx, zy;
    wire [3:0] ex, ey, mx, my;

    CF8Decode dec_x(
        .x(x),
        .sign(sx),
        .exp(ex),
        .sig(mx),
        .is_zero(zx)
    );

    CF8Decode dec_y(
        .x(y),
        .sign(sy),
        .exp(ey),
        .sig(my),
        .is_zero(zy)
    );

    // Order operands by magnitude
    wire x_big = (x[6:0] >= y[6:0]);

    wire sl = x_big ? sx : sy;

    wire [3:0] el = x_big ? ex : ey;
    wire [3:0] ml = x_big ? mx : my;

    wire [3:0] es = x_big ? ey : ex;
    wire [3:0] ms = x_big ? my : mx;

    // Align significands
    wire [3:0] d = el - es;

    wire [17:0] L = {ml, 14'b0};
    wire [17:0] S = {ms, 14'b0} >> d;

    // Add or subtract significands
    wire [18:0] R = (sx ^ sy) ?
                    ({1'b0, L} - {1'b0, S}) :
                    ({1'b0, L} + {1'b0, S});

    // Leading-one position
    reg [4:0] lp;

    always @(*) begin
        if      (R[18]) lp = 5'd18;
        else if (R[17]) lp = 5'd17;
        else if (R[16]) lp = 5'd16;
        else if (R[15]) lp = 5'd15;
        else if (R[14]) lp = 5'd14;
        else if (R[13]) lp = 5'd13;
        else if (R[12]) lp = 5'd12;
        else if (R[11]) lp = 5'd11;
        else if (R[10]) lp = 5'd10;
        else if (R[9])  lp = 5'd9;
        else if (R[8])  lp = 5'd8;
        else if (R[7])  lp = 5'd7;
        else if (R[6])  lp = 5'd6;
        else if (R[5])  lp = 5'd5;
        else if (R[4])  lp = 5'd4;
        else if (R[3])  lp = 5'd3;
        else if (R[2])  lp = 5'd2;
        else if (R[1])  lp = 5'd1;
        else            lp = 5'd0;
    end

    // Normalize result
    wire [18:0] Rn = R << (5'd18 - lp);

    wire [2:0] F = Rn[17:15];

    wire g = Rn[14];

    wire st = Rn[13] | Rn[12] | Rn[11] |
              Rn[10] | Rn[9]  | Rn[8]  |
              Rn[7]  | Rn[6]  | Rn[5]  |
              Rn[4]  | Rn[3]  | Rn[2]  |
              Rn[1]  | Rn[0];

    // Round to nearest, ties to even
    wire rup = g & (st | F[0]);

    wire [3:0] fr = {1'b0, F} + rup;

    // Result exponent
    wire [8:0] e = el + lp + fr[3] - 9'd17;

    // Assemble FP8 result
    always @(*) begin

        // Zero
        if (R == 19'd0)
            s = 8'h00;

        // Overflow: saturate
        else if (!e[8] && e > 9'd15)
            s = {sl, 7'h7F};

        // Underflow
        else if (e[8] || e == 9'd0)
            s = 8'h00;

        // Normal result
        else
            s = {sl, e[3:0], fr[2:0]};

    end

endmodule