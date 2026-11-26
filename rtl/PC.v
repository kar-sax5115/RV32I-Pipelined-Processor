`timescale 1ns / 1ps

module PC(
    input rst, clk,
    input stall,
    input [31:0] nextPC,
    output reg [31:0] pc
);
    always @(posedge clk or posedge rst) begin
        if (rst)           pc <= 32'd0;
        else if (!stall)   pc <= nextPC;
    end
endmodule