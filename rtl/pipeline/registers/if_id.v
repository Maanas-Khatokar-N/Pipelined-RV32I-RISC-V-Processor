module if_id (
    input clk,
    input rst,

    input stall,
    input flush,

    input [31:0] pc_in,
    input [31:0] pc_plus4_in,
    input [31:0] inst_in,
    input valid_in,

    output reg [31:0] pc_out,
    output reg [31:0] pc_plus4_out,
    output reg [31:0] inst_out,
    output reg valid_out                // 0 = bubble
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_out       <= 32'b0;
            pc_plus4_out <= 32'b0;
            inst_out     <= 32'h00000013;   // NOP: addi x0, x0, 0
            valid_out    <= 1'b0;
        end

        else if (flush) begin
            pc_out       <= 32'b0;
            pc_plus4_out <= 32'b0;
            inst_out     <= 32'h00000013;   // remove wrong instruction
            valid_out    <= 1'b0;
        end

        else if (!stall) begin
            pc_out       <= pc_in;
            pc_plus4_out <= pc_plus4_in;
            inst_out     <= inst_in;
            valid_out    <= valid_in;
        end
    end

endmodule
