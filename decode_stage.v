module decode_stage(

    input wire [31:0] instruction,

    output wire [4:0] rs1,
    output wire [4:0] rs2,
    output wire [4:0] rd,

    output reg [31:0] imm,
    output reg [2:0] alu_op,
    output reg alu_src,

    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg [1:0] wb_sel,

    output reg branch,
    output reg [2:0] branch_type,
    output reg jal,
    output reg jalr,
    output reg matmul,

    output reg use_rs1,
    output reg use_rs2
    
);

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [6:0] funct7;

    // Extract instruction fields
    assign opcode = instruction[6:0];
    assign rd     = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1    = instruction[19:15];
    assign rs2    = instruction[24:20];
    assign funct7 = instruction[31:25];

    // ALU operation encodings
    localparam ADD = 3'b000;
    localparam SUB = 3'b001;
    localparam AND = 3'b010;
    localparam OR  = 3'b011;
    localparam XOR = 3'b100;
    localparam SLL = 3'b101;
    localparam SRL = 3'b110;
    localparam SRA = 3'b111;
    
    always @(*) begin

        // Default values
        imm         = 32'd0;
        alu_op      = ADD;
        alu_src     = 1'b0;

        reg_write   = 1'b0;
        mem_read    = 1'b0;
        mem_write   = 1'b0;
        wb_sel      = 2'b00;

        branch      = 1'b0;
        branch_type = 3'b000;
        jal         = 1'b0;
        jalr        = 1'b0;
        matmul      = 1'b0;

        use_rs1     = 1'b0;
        use_rs2     = 1'b0;

        case (opcode)

            // R-type arithmetic and logical instructions
            7'b0110011: begin
                use_rs1   = 1'b1;
                use_rs2   = 1'b1;
                reg_write = 1'b1;

                case (funct3)
                    3'b000: begin
                        if (funct7 == 7'b0100000)
                            alu_op = SUB;
                        else
                            alu_op = ADD;
                    end

                    3'b111: alu_op = AND;
                    3'b110: alu_op = OR;
                    3'b100: alu_op = XOR;
                    3'b001: alu_op = SLL;

                    3'b101: begin
                        if (funct7 == 7'b0100000)
                            alu_op = SRA;
                        else
                            alu_op = SRL;
                    end

                    default: reg_write = 1'b0;
                endcase
            end

            // I-type arithmetic and logical instructions
            7'b0010011: begin
                use_rs1   = 1'b1;
                reg_write = 1'b1;
                alu_src   = 1'b1;

                imm = {{20{instruction[31]}},
                        instruction[31:20]};

                case (funct3)
                    3'b000: alu_op = ADD;
                    3'b111: alu_op = AND;
                    3'b110: alu_op = OR;
                    3'b100: alu_op = XOR;

                    3'b001: begin
                        alu_op = SLL;
                        imm = {27'd0, instruction[24:20]};
                    end

                    3'b101: begin
                        if (funct7 == 7'b0100000)
                            alu_op = SRA;
                        else
                            alu_op = SRL;

                        imm = {27'd0, instruction[24:20]};
                    end

                    default: reg_write = 1'b0;
                endcase
            end

            // LW
            7'b0000011: begin
                if (funct3 == 3'b010) begin
                    use_rs1   = 1'b1;
                    reg_write = 1'b1;
                    mem_read  = 1'b1;
                    alu_src   = 1'b1;
                    alu_op    = ADD;
                    wb_sel    = 2'b01;

                    imm = {{20{instruction[31]}},
                            instruction[31:20]};
                end
            end

            // SW
            7'b0100011: begin
                if (funct3 == 3'b010) begin
                    use_rs1   = 1'b1;
                    use_rs2   = 1'b1;
                    mem_write = 1'b1;
                    alu_src   = 1'b1;
                    alu_op    = ADD;

                    imm = {{20{instruction[31]}},
                            instruction[31:25],
                            instruction[11:7]};
                end
            end

            // B-type branch instructions
            7'b1100011: begin
                use_rs1     = 1'b1;
                use_rs2     = 1'b1;
                branch      = 1'b1;
                branch_type = funct3;

                imm = {{19{instruction[31]}},
                        instruction[31],
                        instruction[7],
                        instruction[30:25],
                        instruction[11:8],
                        1'b0};
            end

            // JAL
            7'b1101111: begin
                jal       = 1'b1;
                reg_write = 1'b1;
                wb_sel    = 2'b10;

                imm = {{11{instruction[31]}},
                        instruction[31],
                        instruction[19:12],
                        instruction[20],
                        instruction[30:21],
                        1'b0};
            end

            // JALR
            7'b1100111: begin
                if (funct3 == 3'b000) begin
                    jalr      = 1'b1;
                    use_rs1   = 1'b1;
                    reg_write = 1'b1;
                    wb_sel    = 2'b10;

                    imm = {{20{instruction[31]}},
                            instruction[31:20]};
                end
            end

            // Custom MATMUL instruction
            7'b0001011: begin
                if (funct3 == 3'b000 &&
                    funct7 == 7'b0000000) begin

                    matmul    = 1'b1;
                    use_rs1   = 1'b1;
                    use_rs2   = 1'b1;
                    reg_write = 1'b1;
                    wb_sel    = 2'b11;
                end
            end

            default: begin
                // No operation
            end

        endcase
    end

endmodule
