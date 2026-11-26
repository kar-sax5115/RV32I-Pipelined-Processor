`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 11:01:28 PM
// Design Name: 
// Module Name: MEM_WB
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


module MEM_WB(
    input clk, rst,

    // data
    input  [31:0] alu_out_mem, memdata_mem,
    input  [31:0] pc_plus4_mem, imm_mem,
    input  [4:0]  rd_mem,

    // control
    input         RegWrite_mem,
    input  [1:0]  WBSel_mem,

    // data
    output reg [31:0] alu_out_wb, memdata_wb,
    output reg [31:0] pc_plus4_wb, imm_wb,
    output reg [4:0]  rd_wb,

    // control
    output reg        RegWrite_wb,
    output reg [1:0]  WBSel_wb
    );
    
    always @(posedge clk or posedge rst) begin
            if (rst) begin
                alu_out_wb  <= 32'd0;  memdata_wb <= 32'd0;
                pc_plus4_wb <= 32'd0;  imm_wb     <= 32'd0;
                rd_wb       <= 5'd0;
                RegWrite_wb <= 1'b0;
                WBSel_wb    <= 2'd0;
            end else begin
                alu_out_wb  <= alu_out_mem;   memdata_wb <= memdata_mem;
                pc_plus4_wb <= pc_plus4_mem;  imm_wb     <= imm_mem;
                rd_wb       <= rd_mem;
                RegWrite_wb <= RegWrite_mem;
                WBSel_wb    <= WBSel_mem;
            end
        end 
endmodule
