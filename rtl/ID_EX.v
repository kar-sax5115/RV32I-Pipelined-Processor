`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 09:14:50 PM
// Design Name: 
// Module Name: ID_EX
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


module ID_EX( 
    input clk, rst,
    input bubble,  // bubble = 1 : load a "do nothing" instruction (all controls 0).
                  // Used for a load-use stall and for flushing after a taken branch/jump.
    //Data
    
    input [31:0] pc_id, pc_plus_4_id,
    input [31:0] rs1data_id, rs2data_id, 
    input [31:0] imm_id,
    input [4:0] rs1_id, rs2_id, rd_id,
    input [2:0] funct3_id,
    
    //Control
    
    input ALUSrcA_id, ALUSrcB_id,
    input RegWrite_id,
    input [1:0] WBSel_id,
    input MemRead_id, MemWrite_id,
    input Branch_id, Jal_id, jalr_id, 
    input [3:0] ALUop_id,
    
    //Data
        
    output reg [31:0] pc_ex, pc_plus_4_ex,
    output reg [31:0] rs1data_ex, rs2data_ex, 
    output reg [31:0] imm_ex,
    output reg [4:0] rs1_ex, rs2_ex, rd_ex,
    output reg [2:0] funct3_ex,
        
    //Control
        
    output reg ALUSrcA_ex, ALUSrcB_ex,
    output reg RegWrite_ex,
    output reg [1:0] WBSel_ex,
    output reg MemRead_ex, MemWrite_ex,
    output reg Branch_ex, Jal_ex, jalr_ex, 
    output reg [3:0] ALUop_ex
        
    );
    
    always @ (posedge clk or posedge rst)
    begin
    if(rst)
     begin
     pc_ex <= 32'h0; pc_plus_4_ex <= 32'h0;
     rs1data_ex <= 32'h0; rs2data_ex <= 32'h0;
     imm_ex <= 32'h0;
     rs1_ex <= 5'h0; rs2_ex <= 5'h0; rd_ex <= 5'h0;
     funct3_ex <= 3'h0;
     
     ALUSrcA_ex <= 1'b0; ALUSrcB_ex <=1'b0;
     RegWrite_ex <= 1'b0;
     WBSel_ex <= 2'b0;
     MemRead_ex <= 1'b0; MemWrite_ex <= 1'b0;
     Branch_ex <= 1'b0; Jal_ex <= 1'b0; jalr_ex <= 1'b0;
     ALUop_ex <= 4'b0;
     end
     
     else if (bubble)
     begin 
     pc_ex <= 32'h0; pc_plus_4_ex <= 32'h0;
     rs1data_ex <= 32'h0; rs2data_ex <= 32'h0;
     imm_ex <= 32'h0;
     rs1_ex <= 5'h0; rs2_ex <= 5'h0; rd_ex <= 5'h0;
     funct3_ex <= 3'h0;
          
     ALUSrcA_ex <= 1'b0; ALUSrcB_ex <=1'b0;
     RegWrite_ex <= 1'b0;
     WBSel_ex <= 2'b0;
     MemRead_ex <= 1'b0; MemWrite_ex <= 1'b0;
     Branch_ex <= 1'b0; Jal_ex <= 1'b0; jalr_ex <= 1'b0;
     ALUop_ex <= 1'b0;
     end
     
     else 
     begin
     pc_ex <= pc_id; pc_plus_4_ex <= pc_plus_4_id;
     rs1data_ex <= rs1data_id; rs2data_ex <= rs2data_id;
     imm_ex <= imm_id;
     rs1_ex <= rs1_id; rs2_ex <= rs2_id; rd_ex <= rd_id;
     funct3_ex <= funct3_id;
          
     ALUSrcA_ex <= ALUSrcA_id; ALUSrcB_ex <= ALUSrcB_id;
     RegWrite_ex <= RegWrite_id;
     WBSel_ex <= WBSel_id;
     MemRead_ex <= MemRead_id; MemWrite_ex <= MemWrite_id;
     Branch_ex <= Branch_id; Jal_ex <= Jal_id; jalr_ex <= jalr_id;
     ALUop_ex <= ALUop_id;
     end
     end
          
endmodule
