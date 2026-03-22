module EXU(
    input [31:0] rs1_val,
    input [31:0] rs2_val,
    input [31:0] imm,
    input alu_src,
    input [2:0] alu_op,

    input [31:0] pc,
    input is_jalr,

    output [31:0] result,
    output [31:0] next_pc
);

wire [31:0] src2; //操作数2
assign src2=alu_src==1?imm:rs2_val;

ALU alu(
    .a(rs1_val),
    .b(src2),
    .alu_op(alu_op),
    .result(result)
);

assign next_pc=is_jalr?(result&~1):pc+4;

endmodule