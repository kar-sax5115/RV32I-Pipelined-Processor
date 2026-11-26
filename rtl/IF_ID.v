`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 05:17:09 PM
// Design Name: 
// Module Name: IF_ID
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


module IF_ID(
    input clk,
    input rst,
    input stall,
    input flush,
    input [31:0] pc_in,
    input [31:0] instr_in,
    output reg [31:0] pc_out,
    output reg [31:0] instr_out
    );
    
    localparam NOP = 32'h00000013; // addi x0, x0, 0
    
    always @ (posedge clk or posedge rst) 
    begin
    if(rst)begin
    pc_out <= 32'h0;
    instr_out <= NOP;
    end
    
    else if (flush)begin
    pc_out <=32'h0;
    instr_out <= NOP;
    end
    
    else if (!stall) begin
    pc_out <= pc_in;
    instr_out <= instr_in;
    end
    end
    
endmodule
