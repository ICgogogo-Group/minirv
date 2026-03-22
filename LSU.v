import "DPI-C" function int pmem_read(input int raddr);
import "DPI-C" function void pmem_write(
  input int waddr, input int wdata, input byte wmask);

module LSU(
    input clk,
    input valid,
    input wen,
    input [31:0] waddr,
    input [31:0] wdata,
    input [31:0] raddr,
    input [1:0] mem_type,
    output reg [31:0] rdata
);
wire [1:0] offset=waddr[1:0];
reg [7:0] wmask;

always @(*) begin
    case (mem_type)
        2'b00:wmask=8'b1111;
        2'b01:wmask=8'b0001<<offset;
        default:wmask=8'b0000;
    endcase
end
wire [31:0] word;
assign word=pmem_read(raddr);

wire [31:0] shifted;
wire [7:0] rbyte;
assign shifted=word >> (8 * raddr[1:0]);
assign rbyte=shifted[7:0];

always @(*) begin
  if (valid) begin // 有读写请求时
    if (wen) begin // 有写请求时
      pmem_write(waddr, wdata, wmask);
    end
    else begin
        case (mem_type)
            2'b00:rdata=word;
            2'b01:rdata={24'b0,rbyte};
            default:rdata=0;
        endcase
    end
  end
  else begin
    rdata = 0;
  end
end

endmodule