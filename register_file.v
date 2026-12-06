module register_file(

    input wire clk,
    input wire reset,
    input wire cycle_en,
    input wire reg_write,

    input wire [4:0] rs1,
    input wire [4:0] rs2,
    input wire [4:0] rd,
    input wire [31:0] write_data,

    output wire [31:0] rs1_data,
    output wire [31:0] rs2_data

);

    reg [31:0] regs [0:31];
    
    integer i;

    // Combinational read ports
    assign rs1_data = (rs1 == 5'd0) ? 32'd0 : regs[rs1];
    assign rs2_data = (rs2 == 5'd0) ? 32'd0 : regs[rs2];

    // Sequential write port and reset
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1) begin
                regs[i] <= 32'd0;
            end
        end
        else if (cycle_en) begin
            if (reg_write && rd != 5'd0) begin
                regs[rd] <= write_data;
            end
        end
    end

endmodule
