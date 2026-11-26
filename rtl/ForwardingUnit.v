`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 05:31:57 PM
// Design Name: 
// Module Name: ForwardingUnit
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//fwdA & fwdB select what feeds the ALU operand:
//   00 = value from ID/EX (register file)
//   01 = result of the instruction in MEM (one ahead)
//   10 = write-back value (two ahead)

module ForwardingUnit(
    input [4:0] rs1_ex, rs2_ex,
    input [4:0] rd_mem, rd_wb,
    input RegWrite_mem, RegWrite_wb,
    output reg [1:0] fwdA, fwdB
    );
    
    always @ (*) begin
    // operand A (rs1)
    if (RegWrite_mem && (rd_mem != 5'd0) && (rd_mem == rs1_ex))
                fwdA = 2'b01;
    else if (RegWrite_wb && (rd_wb != 5'd0) && (rd_wb == rs1_ex))
                fwdA = 2'b10;
    else
                fwdA = 2'b00;
    
    // operand B (rs2)
    if (RegWrite_mem && (rd_mem != 5'd0) && (rd_mem == rs2_ex))
                fwdB = 2'b01;
    else if (RegWrite_wb && (rd_wb != 5'd0) && (rd_wb == rs2_ex))
                fwdB = 2'b10;
    else
                fwdB = 2'b00;
    end
endmodule
