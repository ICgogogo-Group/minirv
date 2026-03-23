module top_minirv(
    input clk,
    input rst,
    output [31:0] pc
);

reg [31:0] pc_reg;
reg [31:0] pc_cur;

wire [31:0] next_pc;

assign pc=pc_reg;

wire [4:0] rs1,rs2,rd;
wire [31:0] imm;
wire alu_src;
wire is_jalr;
wire is_ebreak;

wire [31:0] result;
wire [31:0] rs1_val,rs2_val;
wire [31:0] wdata;

wire [31:0] inst;

wire [2:0] alu_op;
wire mem_write;
wire mem_read;
wire reg_write;
wire [1:0] mem_type;
wire [1:0] wb_sel;

wire [31:0] mem_data;
wire [7:0] wmask;

always @(posedge clk) begin
    if (rst) begin
        pc_reg <= 32'h80000000;
        pc_cur <= 32'h80000000;
    end 
    else if(is_ebreak)
        cpu_ebreak();
    else begin
        pc_cur <= pc_reg;     
        pc_reg <= next_pc;    
    end
end

RegisterFile rf(
    .clk(clk),
    .raddr1(rs1),
    .raddr2(rs2),
    .rdata1(rs1_val),
    .rdata2(rs2_val),
    .waddr(rd),
    .wdata(wdata),
    .wen(reg_write)
);

IDU idu(
    .inst(inst),
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .imm(imm),
    .alu_src(alu_src),
    .reg_write(reg_write),
    .is_jalr(is_jalr),
    .is_ebreak(is_ebreak),
    .alu_op(alu_op),
    .mem_write(mem_write),
    .mem_read(mem_read),
    .wb_sel(wb_sel),
    .mem_type(mem_type)
);

EXU exu(
    .rs1_val(rs1_val),
    .rs2_val(rs2_val),
    .imm(imm),
    .pc(pc_reg),
    .alu_op(alu_op),
    .is_jalr(is_jalr),
    .alu_src(alu_src),
    .result(result),
    .next_pc(next_pc)
);

IFU ifu(
    .clk(clk),
    .pc(pc),
    .inst(inst)
);

WBU wbu(
    .clk(clk),
    .alu_result(result),
    .mem_data(mem_data),
    .wb_sel(wb_sel),
    .pc(pc_reg),
    .wdata(wdata)
);

LSU lsu(
    .clk(clk),
    .valid(mem_write|mem_read),
    .wen(mem_write),
    .waddr(result),
    .wdata(rs2_val),
    .raddr(result),
    .mem_type(mem_type),
    .rdata(mem_data)
);

endmodule