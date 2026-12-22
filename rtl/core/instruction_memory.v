module instruction_memory (
    input clk,

    // Core port (fetch)
    input [31:0] pc,
    output [31:0] inst,

    // Outside port: owns the memory while ext_sel is high
    input ext_sel,
    input ext_we,
    input [7:0] ext_addr,           // word index, not a byte address
    input [31:0] ext_write_data,
    output [31:0] ext_read_data
);
    
    reg [31:0] memory [0:255];

    //RISC-V addresses bytes. But here memory array is word-based (4 bytes).
    //So pc[9:2] is used instead of pc. The PC wraps every 256 words.

    // One shared address keeps this a single-port memory (LUTRAM on Xilinx)
    wire [7:0] index = ext_sel ? ext_addr : pc[9:2];

    // Asynchronous Read
    assign inst = memory[index];
    assign ext_read_data = memory[index];

    // Synchronous Write (outside port only)
    always @(posedge clk) begin

        if (ext_sel && ext_we)
            memory[index] <= ext_write_data;

    end

endmodule
