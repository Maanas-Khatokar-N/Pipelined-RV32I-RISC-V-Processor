// 2-flip-flop reset synchronizer.
// Reset asserts immediately (asynchronously) and releases on a clock edge,
// two edges after rst_in goes low, so all flip-flops leave reset together.

module reset_sync (
    input clk,
    input rst_in,

    output rst_out
);

    // ASYNC_REG tells Vivado to place both flip-flops next to each other
    (* ASYNC_REG = "TRUE" *) reg [1:0] sync;

    always @(posedge clk or posedge rst_in) begin

        if (rst_in)
            sync <= 2'b11;

        else
            sync <= {sync[0], 1'b0};

    end

    assign rst_out = sync[1];

endmodule
