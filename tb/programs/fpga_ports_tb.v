`timescale 1ns/1ps

// Runs all 5 programs the way the FPGA will: every load, run and read goes
// through the ports of pipelined_top. The single-cycle core runs the same
// program next to it as the reference for registers, data memory and the
// retired instruction count.

module fpga_ports_tb;

    reg clk;
    reg rst;

    reg         imem_we, dmem_we;
    reg  [7:0]  imem_addr, dmem_addr;
    reg  [31:0] imem_wdata, dmem_wdata;
    wire [31:0] imem_rdata, dmem_rdata;

    reg  [4:0]  reg_addr;
    wire [31:0] reg_data;

    wire        in_reset, halted;
    wire [31:0] dbg_pc, cycle_count, instret_count;

    pipelined_top dut (
        .clk(clk),
        .rst(rst),

        .imem_ext_we(imem_we),
        .imem_ext_addr(imem_addr),
        .imem_ext_write_data(imem_wdata),
        .imem_ext_read_data(imem_rdata),

        .dmem_ext_we(dmem_we),
        .dmem_ext_addr(dmem_addr),
        .dmem_ext_write_data(dmem_wdata),
        .dmem_ext_read_data(dmem_rdata),

        .dbg_reg_addr(reg_addr),
        .dbg_reg_data(reg_data),

        .in_reset(in_reset),
        .halted(halted),
        .dbg_pc(dbg_pc),
        .cycle_count(cycle_count),
        .instret_count(instret_count)
    );

    // Reference model
    reg ref_rst;

    single_cycled_top ref_core (
        .clk(clk),
        .rst(ref_rst)
    );

    integer i, errors, ref_instret;
    integer stalls, taken;
    reg [31:0] program_words [0:255];
    reg [31:0] saved_cycles, saved_instret;

    always #5 clk = ~clk;

    // Lost cycles, counted until the halt jump reaches EX
    always @(posedge clk) begin
        if (in_reset) begin
            stalls = 0;
            taken  = 0;
        end
        else if (!dut.ex_mem_halt && !dut.mem_wb_halt && !halted) begin
            if (dut.stall)                    stalls = stalls + 1;
            if (dut.pc_src && !dut.ex_halt)   taken  = taken + 1;
        end
    end

    task check;
        input [31:0] actual;
        input [31:0] expected;
        input [8*24:1] name;
        begin
            if (actual !== expected) begin
                errors = errors + 1;
                $display("FAIL: %0s = %0d, expected %0d", name, actual, expected);
            end
        end
    endtask

    task write_imem;
        input [7:0] addr;
        input [31:0] data;
        begin
            @(negedge clk);
            imem_we = 1; imem_addr = addr; imem_wdata = data;
            @(negedge clk);
            imem_we = 0;
        end
    endtask

    task write_dmem;
        input [7:0] addr;
        input [31:0] data;
        begin
            @(negedge clk);
            dmem_we = 1; dmem_addr = addr; dmem_wdata = data;
            @(negedge clk);
            dmem_we = 0;
            ref_core.dm.memory[addr] = data;
        end
    endtask

    // Hold the core in reset, load the program and clear data memory
    task load_program;
        input [8*40:1] file;
        begin
            @(negedge clk);
            rst = 1;
            ref_rst = 1;

            for (i = 0; i < 256; i = i + 1)
                program_words[i] = 32'h00000013;
            $readmemh(file, program_words);

            for (i = 0; i < 256; i = i + 1) begin
                write_imem(i[7:0], program_words[i]);
                write_dmem(i[7:0], 32'd0);
                ref_core.inst_mem.memory[i] = program_words[i];
            end

            // Read the program back
            for (i = 0; i < 256; i = i + 1) begin
                imem_addr = i[7:0];
                #1 check(imem_rdata, program_words[i], "IMEM readback");
            end
        end
    endtask

    // Run to halt, then compare everything visible with the reference core
    task run_program;
        input [8*20:1] name;
        input [7:0] result_addr;
        input [31:0] expected;
        begin
            // Reference: count instructions up to and including the self-jump
            @(negedge clk);
            ref_rst = 0;
            ref_instret = 1;
            #1;
            while (!(ref_core.Jump && ref_core.pc_target == ref_core.pc) && ref_instret < 5000) begin
                @(negedge clk);
                ref_instret = ref_instret + 1;
            end

            // Release away from the clock edge, as a real reset could
            #2 rst = 0;

            i = 0;
            while (!halted && i < 5000) begin
                @(posedge clk);
                #1 i = i + 1;
            end
            check({31'b0, halted}, 32'd1, "halted");

            check(instret_count, ref_instret, "instret_count");
            // 4 cycles fill the pipeline; a taken branch or jump costs 2,
            // a load-use stall costs 1
            check(cycle_count, ref_instret + 4 + 2 * taken + stalls, "cycle_count");

            $display("%-18s result=%0d expected=%0d  cycles=%0d instructions=%0d CPI=%0.2f",
                     name, dut.MEM.dm.memory[result_addr], expected,
                     cycle_count, instret_count,
                     $itor(cycle_count) / $itor(instret_count));

            // Registers are readable right at halt, without a reset
            for (i = 0; i < 32; i = i + 1) begin
                reg_addr = i[4:0];
                #0.1 check(reg_data, ref_core.rf.registers[i], "register");
            end

            // Nothing moves after halt
            saved_cycles  = cycle_count;
            saved_instret = instret_count;
            repeat (20) @(negedge clk);
            check({31'b0, halted}, 32'd1, "halted (held)");
            check(cycle_count, saved_cycles, "cycle_count (frozen)");
            check(instret_count, saved_instret, "instret_count (frozen)");
            if (dbg_pc < 4 || dbg_pc > 32'd1023) begin
                errors = errors + 1;
                $display("FAIL: dbg_pc = %h", dbg_pc);
            end

            // Outside writes must be ignored while the core is running
            imem_we = 1; imem_addr = 8'd0; imem_wdata = 32'hDEADBEEF;
            dmem_we = 1; dmem_addr = result_addr; dmem_wdata = 32'hDEADBEEF;
            @(negedge clk);
            imem_we = 0;
            dmem_we = 0;

            // Back in reset: the outside port owns the memories again
            rst = 1;
            #1;
            check({31'b0, in_reset}, 32'd1, "in_reset");
            check({31'b0, halted}, 32'd0, "halted (cleared)");
            check(cycle_count, 32'd0, "cycle_count (cleared)");
            check(instret_count, 32'd0, "instret_count (cleared)");
            check(imem_rdata, program_words[0], "IMEM[0] (protected)");
            check(dmem_rdata, expected, "result");
            for (i = 0; i < 256; i = i + 1) begin
                dmem_addr = i[7:0];
                #0.1 check(dmem_rdata, ref_core.dm.memory[i], "DMEM word");
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        ref_rst = 1;
        errors = 0;
        imem_we = 0; imem_addr = 0; imem_wdata = 0;
        dmem_we = 0; dmem_addr = 0; dmem_wdata = 0;
        reg_addr = 0;

        $dumpfile("sim/waveforms/fpga_ports_tb.vcd");
        $dumpvars(0, fpga_ports_tb);

        $display("");
        $display("================ FPGA PORT TEST ================");

        // Reset asserts without a clock edge and releases two edges later
        @(negedge clk);
        #1 rst = 0;
        #1 check({31'b0, in_reset}, 32'd1, "release waits (0 edges)");
        @(negedge clk);
        check({31'b0, in_reset}, 32'd1, "release waits (1 edge)");
        @(negedge clk);
        check({31'b0, in_reset}, 32'd0, "released (2 edges)");
        #1 rst = 1;
        #1 check({31'b0, in_reset}, 32'd1, "asserts at once");

        load_program("programs/fibonacci.mem");
        write_dmem(8'd10, 32'd7);
        run_program("fibonacci", 8'd11, 32'd13);

        // Same program, new input, without reloading IMEM
        write_dmem(8'd10, 32'd10);
        write_dmem(8'd11, 32'd0);
        ref_rst = 1;
        run_program("fibonacci (N=10)", 8'd11, 32'd55);

        load_program("programs/array_sum.mem");
        write_dmem(8'd40, 32'd10);
        write_dmem(8'd41, 32'd20);
        write_dmem(8'd42, 32'd30);
        write_dmem(8'd43, 32'd40);
        write_dmem(8'd44, 32'd50);
        run_program("array_sum", 8'd27, 32'd150);

        load_program("programs/gcd_subtraction.mem");
        write_dmem(8'd25, 32'd48);
        write_dmem(8'd26, 32'd18);
        run_program("gcd_subtraction", 8'd27, 32'd6);

        load_program("programs/max_array.mem");
        write_dmem(8'd40, 32'd12);
        write_dmem(8'd41, 32'd45);
        write_dmem(8'd42, 32'd7);
        write_dmem(8'd43, 32'd30);
        write_dmem(8'd44, 32'd21);
        run_program("max_array", 8'd27, 32'd45);

        load_program("programs/forwarding_stress.mem");
        run_program("forwarding_stress", 8'd27, 32'd10);

        if (errors == 0)
            $display("PASS: all programs match the reference core");
        else
            $display("FAIL: %0d checks failed", errors);

        $display("================================================");
        $display("");

        $finish;
    end

endmodule
