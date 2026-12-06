module writeback_stage(

    input wire valid,
    input wire reg_write,
    input wire [4:0] rd,
    input wire [1:0] wb_sel,

    input wire [31:0] alu_result,
    input wire [31:0] read_data,
    input wire [31:0] pc_plus_4,

    output reg [31:0] write_data,
    output wire [4:0] write_rd,
    output wire write_enable

);

assign write_rd = rd;

    // Register write enable
    assign write_enable = valid && reg_write && (rd != 5'd0);

    // Writeback result selection
    always @(*) begin
        case (wb_sel)

            // Arithmetic and logical instructions
            2'b00: write_data = alu_result;

            // Load instruction
            2'b01: write_data = read_data;

            // JAL and JALR
            2'b10: write_data = pc_plus_4;

            // MATMUL completion status
            2'b11: write_data = 32'd1;

            default: write_data = 32'd0;

        endcase
    end


endmodule
