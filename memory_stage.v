module memory_stage(

    input wire clk,
    input wire reset,
    input wire cycle_en,
    input wire valid,

    input wire mem_read,
    input wire mem_write,

    input wire [31:0] alu_result,
    input wire [31:0] store_data,

    output wire [31:0] read_data
    
);

    reg [31:0] dmem [0:255];

    wire [7:0] word_address;

    // Convert byte address to word address
    assign word_address = alu_result[9:2];

    // Combinational memory read
    assign read_data = (valid && mem_read) ?
                        dmem[word_address] : 32'd0;

    // Sequential memory write
    always @(posedge clk) begin
        if (!reset && cycle_en && valid && mem_write) begin
            dmem[word_address] <= store_data;
        end
    end


endmodule
