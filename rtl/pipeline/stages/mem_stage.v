module mem_stage (
    input clk,
    input MemRead,
    input MemWrite,
    input [31:0] alu_result,
    input [31:0] write_data,

    output [31:0] mem_read_data,

    // Outside port to data memory
    input ext_sel,
    input ext_we,
    input [7:0] ext_addr,
    input [31:0] ext_write_data,
    output [31:0] ext_read_data
);

    data_memory dm (
        .clk(clk),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .addr(alu_result),
        .write_data(write_data),
        .read_data(mem_read_data),

        .ext_sel(ext_sel),
        .ext_we(ext_we),
        .ext_addr(ext_addr),
        .ext_write_data(ext_write_data),
        .ext_read_data(ext_read_data)
    );

endmodule
