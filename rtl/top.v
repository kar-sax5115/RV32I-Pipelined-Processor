`timescale 1ns / 1ps

module top(
input clk, 
input rst
    );
    
    wire stall; 
    wire        redirect;
    wire [31:0] target;
    //IF
    wire [31:0] pc, pc_plus4, next_pc, instr_if;
    
    //ID
    wire [31:0] pc_id, instr_id, pc_plus4_id, rs1data_id, rs2data_id,imm_id;
    wire [4:0] rs1_id, rs2_id, rd_id;
    wire [2:0] funct3_id, imm_sel_id;
    wire [6:0] opcode_id, funct7_id;
    wire [3:0] ALUop_id;
    wire [1:0] WBSel_id;
    wire       RegWrite_id, ALUSrcA_id, ALUSrcB_id, MemRead_id, MemWrite_id,
               Branch_id, Jal_id, jalr_id;
               
    //EX
    wire [31:0] pc_ex, pc_plus4_ex, rs1data_ex, rs2data_ex, imm_ex;
    wire [31:0] rs1_fwd, rs2_fwd, alu_in1, alu_in2, alu_out;
    wire [4:0]  rs1_ex, rs2_ex, rd_ex;
    wire [2:0]  funct3_ex;
    wire [3:0]  ALUop_ex;
    wire [1:0]  WBSel_ex;
    wire        RegWrite_ex, ALUSrcA_ex, ALUSrcB_ex, MemRead_ex, MemWrite_ex,
                Branch_ex, Jal_ex, jalr_ex;
                
    //MEM      
    wire [31:0] alu_out_mem, store_data_mem, pc_plus4_mem, imm_mem, memdata_mem;
    wire [4:0]  rd_mem;
    wire [2:0]  funct3_mem;
    wire [1:0]  WBSel_mem;
    wire        RegWrite_mem, MemRead_mem, MemWrite_mem;
    
    //WB     
    wire [31:0] alu_out_wb, memdata_wb, pc_plus4_wb, imm_wb, WData;
    wire [4:0]  rd_wb;
    wire [1:0]  WBSel_wb;
    wire        RegWrite_wb;
 
     
    assign pc_plus4 = pc + 32'd4;
    assign next_pc = redirect ? target : pc_plus4;
        
    PC pc_mod (.rst(rst), 
               .clk(clk), 
               .nextPC(next_pc),
               .stall(stall),
               .pc(pc));
               
   inst_reg inst_reg_mod (.pc(pc), .inst(instr_if));
   
   IF_ID if_id_mod (.clk(clk), .rst(rst), .stall(stall), .flush(redirect), 
                    .pc_in(pc), .instr_in(instr_if), 
                    .pc_out(pc_id), .instr_out(instr_id));
                    
   assign opcode_id = instr_id[6:0];
   assign funct3_id = instr_id[14:12];
   assign funct7_id = instr_id[31:25];
   assign rs1_id    = instr_id[19:15];
   assign rs2_id    = instr_id[24:20];
   assign rd_id     = instr_id[11:7];
   assign pc_plus4_id= pc_id + 32'd4;
   
   Controller cont_mod (.opcode(opcode_id), .funct3(funct3_id), .funct7(funct7_id),
                        .RegWrite(RegWrite_id), .ALUSrcA(ALUSrcA_id), .ALUSrcB(ALUSrcB_id),
                        .imm_sel(imm_sel_id), .WBSel(WBSel_id),
                        .MemRead(MemRead_id), .MemWrite(MemWrite_id),
                        .Branch(Branch_id), .Jal(Jal_id), .jalr(jalr_id),
                        .ALUop(ALUop_id));
                        
   ImmGen immgen_mod (.instr(instr_id), .imm_sel(imm_sel_id), .imm_out(imm_id));
                        
   Register reg_mod (.clk(clk), .RegWrite(RegWrite_wb),
                     .Rs1Add(rs1_id), .Rs2Add(rs2_id), .RdAdd(rd_wb),
                     .WData(WData),
                     .Rs1Data(rs1data_id), .Rs2Data(rs2data_id));
                        
   ID_EX id_ex_mod (.clk(clk), .rst(rst), .bubble(redirect | stall),
                    .pc_id(pc_id), .pc_plus_4_id(pc_plus4_id),
                    .rs1data_id(rs1data_id), .rs2data_id(rs2data_id), .imm_id(imm_id),
                    .rs1_id(rs1_id), .rs2_id(rs2_id), .rd_id(rd_id), .funct3_id(funct3_id),
                    .ALUSrcA_id(ALUSrcA_id), .ALUSrcB_id(ALUSrcB_id), .RegWrite_id(RegWrite_id),
                    .WBSel_id(WBSel_id), .MemRead_id(MemRead_id), .MemWrite_id(MemWrite_id),
                    .Branch_id(Branch_id), .Jal_id(Jal_id), .jalr_id(jalr_id), .ALUop_id(ALUop_id),
                        
                    .pc_ex(pc_ex), .pc_plus_4_ex(pc_plus4_ex),
                    .rs1data_ex(rs1data_ex), .rs2data_ex(rs2data_ex), .imm_ex(imm_ex),
                    .rs1_ex(rs1_ex), .rs2_ex(rs2_ex), .rd_ex(rd_ex), .funct3_ex(funct3_ex),
                    .ALUSrcA_ex(ALUSrcA_ex), .ALUSrcB_ex(ALUSrcB_ex), .RegWrite_ex(RegWrite_ex),
                    .WBSel_ex(WBSel_ex), .MemRead_ex(MemRead_ex), .MemWrite_ex(MemWrite_ex),
                    .Branch_ex(Branch_ex), .Jal_ex(Jal_ex), .jalr_ex(jalr_ex), .ALUop_ex(ALUop_ex)); 
               
   // forwarding muxes replace these two lines later
   wire [1:0]  fwdA, fwdB;
   
   // value the MEM-stage instruction will write back (loads are handled by the stall later)
   wire [31:0] mem_result = (WBSel_mem == 2'b10) ? pc_plus4_mem :
                            (WBSel_mem == 2'b11) ? imm_mem      : alu_out_mem;
   
   ForwardingUnit fwd_mod (.rs1_ex(rs1_ex), .rs2_ex(rs2_ex),
                           .rd_mem(rd_mem), .rd_wb(rd_wb),
                           .RegWrite_mem(RegWrite_mem), .RegWrite_wb(RegWrite_wb),
                           .fwdA(fwdA), .fwdB(fwdB));
   
   mux4to1 #(.DATAWIDTH(32)) fwd_mux_a (.in1(rs1data_ex), .in2(mem_result), .in3(WData), .in4(32'd0),
                                        .sel(fwdA), .out(rs1_fwd));
   mux4to1 #(.DATAWIDTH(32)) fwd_mux_b (.in1(rs2data_ex), .in2(mem_result), .in3(WData), .in4(32'd0),
                                        .sel(fwdB), .out(rs2_fwd));
   
   mux2to1 #(.DATAWIDTH(32)) alu_mux1 (.in1(rs1_fwd), .in2(pc_ex),  .sel(ALUSrcA_ex), .out(alu_in1));
   mux2to1 #(.DATAWIDTH(32)) alu_mux2 (.in1(rs2_fwd), .in2(imm_ex), .sel(ALUSrcB_ex), .out(alu_in2));
   
   ALU alu_mod (.DataIn1(alu_in1), .DataIn2(alu_in2), .funct(ALUop_ex), .DataOut(alu_out));
   
   wire take_branch = (Branch_ex & alu_out[0]) | Jal_ex;
   assign redirect  = take_branch | jalr_ex;
   assign target    = jalr_ex ? (alu_out & 32'hFFFFFFFE) : (pc_ex + imm_ex);
   
   EX_MEM ex_mem_mod (.clk(clk), .rst(rst),
                      .alu_out_ex(alu_out), .store_data_ex(rs2_fwd),
                      .pc_plus4_ex(pc_plus4_ex), .imm_ex(imm_ex),
                      .rd_ex(rd_ex), .funct3_ex(funct3_ex),
                      .MemRead_ex(MemRead_ex), .MemWrite_ex(MemWrite_ex),
                      .RegWrite_ex(RegWrite_ex), .WBSel_ex(WBSel_ex),
   
                      .alu_out_mem(alu_out_mem), .store_data_mem(store_data_mem),
                      .pc_plus4_mem(pc_plus4_mem), .imm_mem(imm_mem),
                      .rd_mem(rd_mem), .funct3_mem(funct3_mem),
                      .MemRead_mem(MemRead_mem), .MemWrite_mem(MemWrite_mem),
                      .RegWrite_mem(RegWrite_mem), .WBSel_mem(WBSel_mem));
   
   DataMem datamem_mod (.clk(clk), .MemRead(MemRead_mem), .MemWrite(MemWrite_mem),
                                           .funct3(funct3_mem), .ALUout(alu_out_mem),
                                           .wdata(store_data_mem), .rdata(memdata_mem));
                      
   MEM_WB mem_wb_mod (.clk(clk), .rst(rst),
                      .alu_out_mem(alu_out_mem), .memdata_mem(memdata_mem),
                      .pc_plus4_mem(pc_plus4_mem), .imm_mem(imm_mem),
                      .rd_mem(rd_mem), .RegWrite_mem(RegWrite_mem), .WBSel_mem(WBSel_mem),
                      
                      .alu_out_wb(alu_out_wb), .memdata_wb(memdata_wb),
                      .pc_plus4_wb(pc_plus4_wb), .imm_wb(imm_wb),
                      .rd_wb(rd_wb), .RegWrite_wb(RegWrite_wb), .WBSel_wb(WBSel_wb));
                      
   mux4to1 #(.DATAWIDTH(32)) reg_mux (.in1(alu_out_wb), .in2(memdata_wb),
                                      .in3(pc_plus4_wb), .in4(imm_wb),
                                      .sel(WBSel_wb), .out(WData));
   
   HazardUnit hazard_mod (.MemRead_ex(MemRead_ex), .rd_ex(rd_ex), 
                          .rs1_id(rs1_id), .rs2_id(rs2_id), 
                          .stall(stall));  
endmodule
