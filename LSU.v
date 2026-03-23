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

always @(*) begin
  if (valid && !wen) begin
    reg [31:0] tmp;
    reg [31:0] shifted;

    tmp = pmem_read({raddr[31:2],2'b00});
    shifted = tmp >> (8 * raddr[1:0]);

    case (mem_type)
      2'b00: rdata = tmp;                      // lw
      2'b01: rdata = {24'b0, shifted[7:0]};    // lbu
      default: rdata = 0;
    endcase
  end else begin
    rdata = 0;
  end
end

always @(posedge clk) begin
  if (valid && wen) begin
    pmem_write({waddr[31:2],2'b00}, wdata, wmask);
  end
end

endmodule