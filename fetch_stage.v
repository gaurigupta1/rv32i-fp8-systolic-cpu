module fetch_stage(
    input wire clk,
    input wire reset,
    input wire cycle_en,
    input wire stall,
    input wire redirect,
    input wire [31:0] redirect_pc,

    output reg [31:0] pc,
    output wire [31:0] pc_plus_4,
    output wire [31:0] instruction
);

    reg [31:0] imem [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            imem[i] = 32'h00000013;
        end

        $readmemh("program.hex", imem);
    end

    // Sequential instruction address
    assign pc_plus_4 = pc + 32'd4;

    // Combinational instruction read
    assign instruction = imem[pc[9:2]];

    // Program counter update
    always @(posedge clk) begin
        if (reset) begin
            pc <= 32'd0;
        end
        else if (cycle_en) begin
            if (redirect) begin
                pc <= redirect_pc;
            end
            else if (!stall) begin
                pc <= pc_plus_4;
            end
        end
    end

endmodule
