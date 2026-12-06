module execute_stage(

    input wire valid,

    input wire [31:0] pc,
    input wire [31:0] pc_plus_4,
    input wire [31:0] rs1_data,
    input wire [31:0] rs2_data,
    input wire [31:0] imm,

    input wire [2:0] alu_op,
    input wire alu_src,

    input wire branch,
    input wire [2:0] branch_type,
    input wire jal,
    input wire jalr,

    output reg [31:0] alu_result,
    output wire [31:0] store_data,

    output reg branch_taken,
    output wire redirect,
    output reg [31:0] redirect_pc

);

    wire [31:0] operand_a;
    wire [31:0] operand_b;

    // ALU operation encodings
    localparam ADD = 3'b000;
    localparam SUB = 3'b001;
    localparam AND = 3'b010;
    localparam OR  = 3'b011;
    localparam XOR = 3'b100;
    localparam SLL = 3'b101;
    localparam SRL = 3'b110;
    localparam SRA = 3'b111;

    // ALU operand selection
    assign operand_a = rs1_data;
    assign operand_b = alu_src ? imm : rs2_data;

    // Data to be stored for SW
    assign store_data = rs2_data;

    // Arithmetic Logic Unit
    always @(*) begin
        case (alu_op)
            ADD: alu_result = operand_a + operand_b;
            SUB: alu_result = operand_a - operand_b;
            AND: alu_result = operand_a & operand_b;
            OR:  alu_result = operand_a | operand_b;
            XOR: alu_result = operand_a ^ operand_b;
            SLL: alu_result = operand_a << operand_b[4:0];
            SRL: alu_result = operand_a >> operand_b[4:0];
            SRA: alu_result = $signed(operand_a) >>> operand_b[4:0];

            default: alu_result = 32'd0;
        endcase
    end

    // Branch condition evaluation
    always @(*) begin
        branch_taken = 1'b0;

        if (valid && branch) begin
            case (branch_type)

                // BEQ
                3'b000: branch_taken =
                        (rs1_data == rs2_data);

                // BNE
                3'b001: branch_taken =
                        (rs1_data != rs2_data);

                // BLT
                3'b100: branch_taken =
                        ($signed(rs1_data) < $signed(rs2_data));

                // BGE
                3'b101: branch_taken =
                        ($signed(rs1_data) >= $signed(rs2_data));

                // BLTU
                3'b110: branch_taken =
                        (rs1_data < rs2_data);

                // BGEU
                3'b111: branch_taken =
                        (rs1_data >= rs2_data);

                default: branch_taken = 1'b0;

            endcase
        end
    end

    // Indicates a valid resolved branch or jump
    assign redirect = valid && (branch || jal || jalr);

    // Next PC calculation
    always @(*) begin
        redirect_pc = pc_plus_4;

        if (valid) begin
            if (jal) begin
                redirect_pc = pc + imm;
            end
            else if (jalr) begin
                redirect_pc = (rs1_data + imm) & 32'hFFFFFFFE;
            end
            else if (branch && branch_taken) begin
                redirect_pc = pc + imm;
            end
        end
    end

endmodule
