module data_memory (
    input clk,

    // Core port (load / store)
    input MemRead, MemWrite, 
    input [31:0] addr, write_data,

    output reg [31:0] read_data,

    // Outside port: owns the memory while ext_sel is high
    input ext_sel,
    input ext_we,
    input [7:0] ext_addr,           // word index, not a byte address
    input [31:0] ext_write_data,
    output [31:0] ext_read_data
);

    reg [31:0] memory [0:255];

    //RISC-V addresses bytes. But here the memory array is word-based (4 bytes).
    //So addr[9:2] is used instead of addr. Addresses wrap every 256 words.

    // One shared address keeps this a single-port memory (LUTRAM on Xilinx)
    wire [7:0]  index = ext_sel ? ext_addr       : addr[9:2];
    wire        we    = ext_sel ? ext_we         : MemWrite;
    wire [31:0] wdata = ext_sel ? ext_write_data : write_data;

    // Asynchronous Read
    assign ext_read_data = memory[index];

    always @(*) begin

        if (MemRead)
            read_data = ext_read_data;

        else read_data = 32'b0;
    end


    // Synchronous Write
    always @(posedge clk) begin

       if (we)
            memory[index] <= wdata;

    end

endmodule
