module IDU(
    input [31:0] inst,
    output [4:0] rs1,
    output [4:0] rs2,
    output [4:0] rd,
    output reg [31:0] imm,
    output reg alu_src, //选择是寄存器还是立即数
    output reg [2:0] alu_op,
    output reg mem_write,
    output reg mem_read,
    output reg [1:0] mem_type,  //byte/word
    output reg reg_write,
    output reg is_jalr,
    output reg is_ebreak,
    output reg [1:0] wb_sel  //写回来源,0:alu,1:内存,2:pc+4
    // output reg pc_sel  //0:pc+4,1:跳转
);
wire [6:0] opcode=inst[6:0];
wire [2:0] funct3=inst[14:12];

assign rs1=inst[19:15];
assign rs2=inst[24:20];
assign rd=inst[11:7];

localparam ALU_ADD=3'b000;
localparam ALU_SUB=3'b001;
localparam ALU_PASS=3'b010;

localparam IMM_I=3'b000;
localparam IMM_S=3'b001;
localparam IMM_U=3'b010;
reg [2:0] imm_type;

localparam WB_ALU=2'b00;
localparam WB_MEM=2'b01;
localparam WB_PC4=2'b10;

wire [31:0] imm_I = {{20{inst[31]}}, inst[31:20]};
wire [31:0] imm_S = {{20{inst[31]}}, inst[31:25], inst[11:7]};
wire [31:0] imm_U = {inst[31:12], 12'b0};

always @(*) begin
    imm_type = IMM_I;
    case (opcode)
        7'b0010011,
        7'b0000011,
        7'b1100111:begin
            imm_type=IMM_I;
        end
        7'b0100011:begin
            imm_type=IMM_S;
        end
        7'b0110111:begin
            imm_type=IMM_U;
        end
        default: begin
            imm_type = IMM_I;
        end
    endcase
end

always @(*) begin
    alu_op=ALU_ADD;
    alu_src=0;
    reg_write=0;
    mem_read=0;
    mem_write=0;
    mem_type=0;
    wb_sel=WB_ALU;
    imm=0;
    alu_src=0;
    is_jalr=0;
    is_ebreak=0;
    
    case (imm_type)
        IMM_I:imm=imm_I;
        IMM_S:imm=imm_S;
        IMM_U:imm=imm_U;
        default:imm=0;
    endcase

    case (opcode)
        7'b0010011:begin  //addi
            alu_op=ALU_ADD;
            reg_write=1;
            wb_sel=WB_ALU;
            alu_src=1;
        end
        7'b0110011:begin  //add
            alu_op=ALU_ADD;
            reg_write=1;
            wb_sel=WB_ALU;
            alu_src=0;
        end
        7'b0110111:begin  //lui
            alu_op=ALU_PASS;
            reg_write=1;
            wb_sel=WB_ALU;
            alu_src=1;
        end
        7'b0000011:begin
            alu_op=ALU_ADD;
            mem_read=1;
            wb_sel=WB_MEM;
            reg_write=1;
            alu_src=1;
            case (funct3)
                3'b010:mem_type=2'b00;  //lw
                3'b100:mem_type=2'b01;  //lbu
                default: mem_type = 2'b00; 
            endcase
        end
        7'b0100011:begin
            alu_op=ALU_ADD;
            mem_write=1;
            alu_src=1;
            case (funct3)
                3'b010:mem_type=2'b00;  //sw
                3'b000:mem_type=2'b01;  //sb
                default: mem_type = 2'b00; 
            endcase
        end
        7'b1100111:begin  //jalr
            alu_op=ALU_ADD;
            reg_write=1;
            wb_sel=WB_PC4;
            alu_src=1;
            is_jalr=1;
        end
        7'b1110011:begin
            is_ebreak=1;
        end
        default:begin
            imm=0;
        end
    endcase
end
endmodule
