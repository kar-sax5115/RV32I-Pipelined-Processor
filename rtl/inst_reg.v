`timescale 1ns / 1ps

module inst_reg (
    input [31:0] pc,
    output reg [31:0] inst
);

    reg [31:0] mem [0:1023];    // 1024 words = 4 KB

    integer i;
    initial begin
        for (i = 0; i < 1024; i = i + 1)
            mem[i] = 32'h00000013;           // fill with NOP
        $readmemh("program.mem", mem);       // load the program
    end

    always @(*) begin
        inst = mem[pc[11:2]];
    end

endmodule