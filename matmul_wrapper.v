module matmul_wrapper(

    input wire clk,
    input wire reset,
    input wire cycle_en,
    input wire start,

    input wire [31:0] base_address,
    input wire [5:0] bias,

    input wire [31:0] mem_read_data,

    output reg [31:0] mem_address,
    output reg [31:0] mem_write_data,
    output reg mem_read,
    output reg mem_write,

    output wire busy,
    output wire done
    
);

    localparam IDLE      = 3'd0;
    localparam LOAD_A    = 3'd1;
    localparam LOAD_B    = 3'd2;
    localparam START_MAT = 3'd3;
    localparam WAIT_MAT  = 3'd4;
    localparam STORE_C   = 3'd5;
    localparam DONE      = 3'd6;

    reg [2:0] state;

    // Matrix element counter
    reg [3:0] index;

    // Saved instruction operands
    reg [31:0] saved_base;
    reg [5:0] saved_bias;

    // Matrix storage
    reg [7:0] matrix_a [0:8];
    reg [7:0] matrix_b [0:8];
    reg [7:0] matrix_c [0:8];

    // Systolic array outputs
    wire [7:0] c00, c01, c02;
    wire [7:0] c10, c11, c12;
    wire [7:0] c20, c21, c22;

    wire matrix_start;
    wire matrix_busy;
    wire matrix_done;

    // Status signals
    assign busy = (state != IDLE && state != DONE);
    assign done = (state == DONE);

    assign matrix_start = (state == START_MAT);
    
    Matrix matrix_unit(
        .clk(clk),
        .reset(reset),
        .cycle_en(cycle_en),
        .start(matrix_start),
        .bias(saved_bias),

        .a00(matrix_a[0]),
        .a01(matrix_a[1]),
        .a02(matrix_a[2]),
        .a10(matrix_a[3]),
        .a11(matrix_a[4]),
        .a12(matrix_a[5]),
        .a20(matrix_a[6]),
        .a21(matrix_a[7]),
        .a22(matrix_a[8]),

        .b00(matrix_b[0]),
        .b01(matrix_b[1]),
        .b02(matrix_b[2]),
        .b10(matrix_b[3]),
        .b11(matrix_b[4]),
        .b12(matrix_b[5]),
        .b20(matrix_b[6]),
        .b21(matrix_b[7]),
        .b22(matrix_b[8]),

        .busy(matrix_busy),
        .done(matrix_done),

        .c00(c00),
        .c01(c01),
        .c02(c02),
        .c10(c10),
        .c11(c11),
        .c12(c12),
        .c20(c20),
        .c21(c21),
        .c22(c22)
    );

    // Combinational memory control
    always @(*) begin

        mem_address    = 32'd0;
        mem_write_data = 32'd0;
        mem_read       = 1'b0;
        mem_write      = 1'b0;

        case (state)

            LOAD_A: begin
                mem_address = saved_base + (index * 32'd4);
                mem_read = 1'b1;
            end

            LOAD_B: begin
                mem_address = saved_base + 32'd36
                              + (index * 32'd4);
                mem_read = 1'b1;
            end

            STORE_C: begin
                mem_address = saved_base + 32'd72
                              + (index * 32'd4);

                mem_write_data = {24'd0, matrix_c[index]};
                mem_write = 1'b1;
            end

            default: begin
                mem_read  = 1'b0;
                mem_write = 1'b0;
            end

        endcase
    end

    // Sequential FSM
    always @(posedge clk) begin
        if (reset) begin
            state      <= IDLE;
            index      <= 4'd0;
            saved_base <= 32'd0;
            saved_bias <= 6'd0;
        end

        else if (cycle_en) begin

            case (state)

                // Wait for MATMUL instruction
                IDLE: begin
                    if (start) begin
                        saved_base <= base_address;
                        saved_bias <= bias;
                        index <= 4'd0;
                        state <= LOAD_A;
                    end
                end

                // Load matrix A
                LOAD_A: begin
                    matrix_a[index] <= mem_read_data[7:0];

                    if (index == 4'd8) begin
                        index <= 4'd0;
                        state <= LOAD_B;
                    end
                    else begin
                        index <= index + 4'd1;
                    end
                end

                // Load matrix B
                LOAD_B: begin
                    matrix_b[index] <= mem_read_data[7:0];

                    if (index == 4'd8) begin
                        index <= 4'd0;
                        state <= START_MAT;
                    end
                    else begin
                        index <= index + 4'd1;
                    end
                end

                // Start systolic array
                START_MAT: begin
                    state <= WAIT_MAT;
                end

                // Wait for computation to finish
                WAIT_MAT: begin
                    if (matrix_done) begin

                        matrix_c[0] <= c00;
                        matrix_c[1] <= c01;
                        matrix_c[2] <= c02;
                        matrix_c[3] <= c10;
                        matrix_c[4] <= c11;
                        matrix_c[5] <= c12;
                        matrix_c[6] <= c20;
                        matrix_c[7] <= c21;
                        matrix_c[8] <= c22;

                        index <= 4'd0;
                        state <= STORE_C;
                    end
                end

                // Store matrix C
                STORE_C: begin
                    if (index == 4'd8) begin
                        index <= 4'd0;
                        state <= DONE;
                    end
                    else begin
                        index <= index + 4'd1;
                    end
                end

                // Notify processor of completion
                DONE: begin
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule
