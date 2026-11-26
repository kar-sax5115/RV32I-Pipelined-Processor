`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 06:30:33 PM
// Design Name: 
// Module Name: HazardUnit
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


module HazardUnit(
    input        MemRead_ex,
    input  [4:0] rd_ex,
    input  [4:0] rs1_id, rs2_id,
    output       stall
    );
    assign stall = MemRead_ex && (rd_ex != 5'd0) &&
                       ((rd_ex == rs1_id) || (rd_ex == rs2_id));
endmodule
