`timescale 1ns / 1ps

module DataMem(
    input clk,
    input MemRead,
    input MemWrite,
    input [2:0] funct3,
    input [31:0] ALUout,
    input [31:0] wdata,
    output reg [31:0] rdata
    );

    localparam F3_BYTE = 3'b000,
               F3_HALF = 3'b001,
               F3_WORD = 3'b010,
               F3_LBU  = 3'b100,
               F3_LHU  = 3'b101;

    // four byte-wide memories = 1024 words = 4 KB
    (* ram_style = "distributed" *) reg [7:0] mem0 [0:1023];   // bits 7:0
    (* ram_style = "distributed" *) reg [7:0] mem1 [0:1023];   // bits 15:8
    (* ram_style = "distributed" *) reg [7:0] mem2 [0:1023];   // bits 23:16
    (* ram_style = "distributed" *) reg [7:0] mem3 [0:1023];   // bits 31:24

    wire [9:0] addr = ALUout[11:2];
    wire [1:0] Byte = ALUout[1:0];

    // ---------- write control ----------
    reg [3:0]  we;      // one write enable per byte
    reg [31:0] din;     // store data placed on the correct byte lanes

    always @(*) begin
        we  = 4'b0000;
        din = wdata;
        case (funct3)
            F3_BYTE: begin we = 4'b0001 << Byte;               din = {4{wdata[7:0]}};  end
            F3_HALF: begin we = Byte[1] ? 4'b1100 : 4'b0011;   din = {2{wdata[15:0]}}; end
            F3_WORD: begin we = 4'b1111;                                               end
            default:       we = 4'b0000;
        endcase
        if (!MemWrite) we = 4'b0000;
    end

    always @(posedge clk) begin
        if (we[0]) mem0[addr] <= din[7:0];
        if (we[1]) mem1[addr] <= din[15:8];
        if (we[2]) mem2[addr] <= din[23:16];
        if (we[3]) mem3[addr] <= din[31:24];
    end

    // ---------- read ----------
    wire [31:0] word = {mem3[addr], mem2[addr], mem1[addr], mem0[addr]};
    wire [15:0] h    = Byte[1] ? word[31:16] : word[15:0];
    reg  [7:0]  b;

    always @(*) begin
        case (Byte)
            2'b00: b = word[7:0];
            2'b01: b = word[15:8];
            2'b10: b = word[23:16];
            2'b11: b = word[31:24];
        endcase

        rdata = 32'b0;
        if (MemRead) begin
            case (funct3)
                F3_BYTE: rdata = {{24{b[7]}},  b};
                F3_HALF: rdata = {{16{h[15]}}, h};
                F3_WORD: rdata = word;
                F3_LBU : rdata = {24'b0, b};
                F3_LHU : rdata = {16'b0, h};
                default: rdata = 32'b0;
            endcase
        end
    end

endmodule