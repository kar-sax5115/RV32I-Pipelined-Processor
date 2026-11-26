`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 10:43:58 PM
// Design Name: 
// Module Name: EX_MEM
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


module EX_MEM(
    input clk, rst,
    
    //Data
    input [31:0] alu_out_ex, store_data_ex,
    input [31:0] pc_plus4_ex, imm_ex,
    input [4:0]  rd_ex,
    input [2:0]  funct3_ex,
    
    //Control
    input MemRead_ex, MemWrite_ex,
    input RegWrite_ex,
    input [1:0] WBSel_ex,
    
    
    // Data
    output reg [31:0] alu_out_mem, store_data_mem,
    output reg [31:0] pc_plus4_mem, imm_mem,
    output reg [4:0]  rd_mem,
    output reg [2:0]  funct3_mem,
        
    //Control
    output reg MemRead_mem, MemWrite_mem,
    output reg RegWrite_mem,
    output reg [1:0] WBSel_mem    
    );
    
    always @(posedge clk or posedge rst) begin
            if (rst) begin
                alu_out_mem    <= 32'd0;  store_data_mem <= 32'd0;
                pc_plus4_mem   <= 32'd0;  imm_mem        <= 32'd0;
                rd_mem         <= 5'd0;
                funct3_mem     <= 3'd0;
                MemRead_mem    <= 1'b0;   MemWrite_mem   <= 1'b0;
                RegWrite_mem   <= 1'b0;
                WBSel_mem      <= 2'd0;
            end else begin
                alu_out_mem    <= alu_out_ex;   store_data_mem <= store_data_ex;
                pc_plus4_mem   <= pc_plus4_ex;  imm_mem        <= imm_ex;
                rd_mem         <= rd_ex;
                funct3_mem     <= funct3_ex;
                MemRead_mem    <= MemRead_ex;   MemWrite_mem   <= MemWrite_ex;
                RegWrite_mem   <= RegWrite_ex;
                WBSel_mem      <= WBSel_ex;
            end
        end
endmodule
