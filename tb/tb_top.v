`timescale 1ns / 1ps
// Self-checking testbench for the 5-stage pipeline (module top).
// The program stores each result in data memory starting at word 64.

module tb_top;
    reg clk = 1'b0;
    reg rst = 1'b1;

    top dut (.clk(clk), .rst(rst));

    always #5 clk = ~clk;                       // 100 MHz

    integer i, cycles, errors, stalls, redirects;

    task check(input integer n, input [31:0] expected, input [8*40-1:0] name);
        reg [31:0] got;
        begin
            got = {dut.datamem_mod.mem3[64 + n], dut.datamem_mod.mem2[64 + n], dut.datamem_mod.mem1[64 + n], dut.datamem_mod.mem0[64 + n]};
            if (got !== expected) begin
                errors = errors + 1;
                $display("FAIL #%0d %0s : expected %h, got %h", n, name, expected, got);
            end
        end
    endtask

    initial begin
        for (i = 0; i < 1024; i = i + 1) begin
            {dut.datamem_mod.mem3[i], dut.datamem_mod.mem2[i], dut.datamem_mod.mem1[i], dut.datamem_mod.mem0[i]} = 32'hDEADBEEF;     // "never written"
        end

        cycles = 0; errors = 0; stalls = 0; redirects = 0;
        repeat (3) @(negedge clk);
        rst = 1'b0;

        // run until the program writes the DONE word
        while ({dut.datamem_mod.mem3[508], dut.datamem_mod.mem2[508], dut.datamem_mod.mem1[508], dut.datamem_mod.mem0[508]} !== 32'h600D0000 && cycles < 2000) begin
            if (dut.stall    === 1'b1) stalls    = stalls + 1;
            if (dut.redirect === 1'b1) redirects = redirects + 1;
            @(negedge clk);
            cycles = cycles + 1;
        end

        if (cycles >= 2000) begin
            errors = errors + 1;
            $display("FAIL: program never finished (PC = %h)", dut.pc);
        end

        check(  0, 32'hFFFFFFFB, "add");
        check(  1, 32'hFFFFFFF5, "sub");
        check(  2, 32'hFFFFFFFB, "xor");
        check(  3, 32'hFFFFFFFB, "or");
        check(  4, 32'h00000000, "and");
        check(  5, 32'hFFFFFFC0, "sll");
        check(  6, 32'h1FFFFFFF, "srl");
        check(  7, 32'hFFFFFFFF, "sra");
        check(  8, 32'h00000001, "slt");
        check(  9, 32'h00000000, "sltu");
        check( 10, 32'hFFFFFFF3, "addi");
        check( 11, 32'hFFFFFFAD, "xori");
        check( 12, 32'hFFFFFFFF, "ori");
        check( 13, 32'h00000038, "andi");
        check( 14, 32'h00000001, "slti");
        check( 15, 32'h00000001, "sltiu");
        check( 16, 32'hFFFFFF80, "slli");
        check( 17, 32'h0FFFFFFF, "srli");
        check( 18, 32'hFFFFFFFF, "srai");
        check( 19, 32'hABCDE000, "lui");
        check( 20, 32'h000010AC, "auipc");
        check( 21, 32'h0000000A, "forward from MEM to both operands");
        check( 22, 32'h0000000E, "forward from WB to both operands");
        check( 23, 32'h00000012, "register file write-first bypass");
        check( 24, 32'h00000002, "newest value wins (MEM over WB)");
        check( 25, 32'h0000000E, "MEM and WB forwarding together");
        check( 26, 32'h00000000, "x0 is never forwarded");
        check( 27, 32'h12345678, "forward LUI result");
        check( 28, 32'h89ABCDEF, "sw then lw");
        check( 29, 32'hFFFFFFEF, "lb offset 0");
        check( 30, 32'h000000EF, "lbu offset 0");
        check( 31, 32'hFFFFFFCD, "lb offset 1");
        check( 32, 32'h000000CD, "lbu offset 1");
        check( 33, 32'hFFFFFFAB, "lb offset 2");
        check( 34, 32'h000000AB, "lbu offset 2");
        check( 35, 32'hFFFFFF89, "lb offset 3");
        check( 36, 32'h00000089, "lbu offset 3");
        check( 37, 32'hFFFFCDEF, "lh offset 0");
        check( 38, 32'h0000CDEF, "lhu offset 0");
        check( 39, 32'hFFFF89AB, "lh offset 2");
        check( 40, 32'h000089AB, "lhu offset 2");
        check( 41, 32'h44332211, "sb to all four bytes");
        check( 42, 32'hFFFE05A5, "sh to both halves");
        check( 43, 32'h13579BDE, "load then use (stall)");
        check( 44, 32'h44332211, "load then store it");
        check( 45, 32'h44332212, "load, gap, use");
        check( 46, 32'h0000004D, "load used as next load address");
        check( 47, 32'h00000004, "load then branch on it");
        check( 48, 32'h00000004, "beq taken");
        check( 49, 32'h00000007, "beq not taken");
        check( 50, 32'h00000004, "bne taken");
        check( 51, 32'h00000007, "bne not taken");
        check( 52, 32'h00000004, "blt taken");
        check( 53, 32'h00000007, "blt not taken");
        check( 54, 32'h00000004, "bge taken");
        check( 55, 32'h00000007, "bge not taken");
        check( 56, 32'h00000004, "bltu taken");
        check( 57, 32'h00000007, "bltu not taken");
        check( 58, 32'h00000004, "bgeu taken");
        check( 59, 32'h00000007, "bgeu not taken");
        check( 60, 32'h00000004, "bge with equal values");
        check( 61, 32'h00000004, "bgeu with equal values");
        check( 62, 32'h00000000, "wrong-path store is flushed");
        check( 63, 32'h00000037, "loop sum 1..10");
        check( 64, 32'h000003D4, "jal link value (forwarded)");
        check( 65, 32'h00000004, "jal flushes wrong path");
        check( 66, 32'h000003F8, "jalr link value");
        check( 67, 32'h00000004, "jalr flushes wrong path");
        check( 68, 32'h00000004, "jalr clears target bit 0");
        check( 69, 32'h00000004, "load then jalr");

        $display("--------------------------------------------");
        $display("cycles = %0d, stalls = %0d, taken branches/jumps = %0d", cycles, stalls, redirects);
        if (errors == 0) $display("ALL 70 TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $display("--------------------------------------------");
        $finish;
    end
endmodule