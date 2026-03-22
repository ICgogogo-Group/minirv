module RegisterFile #(
    parameter ADDR_WIDTH = 5, 
    parameter DATA_WIDTH = 32
) 
(
  input clk,
  input [DATA_WIDTH-1:0] wdata,
  input [ADDR_WIDTH-1:0] waddr,
  input wen,

  output [DATA_WIDTH-1:0] rdata1,
  input [ADDR_WIDTH-1:0] raddr1,

  output [DATA_WIDTH-1:0] rdata2,
  input [ADDR_WIDTH-1:0] raddr2
);
  reg [DATA_WIDTH-1:0] rf [2**ADDR_WIDTH-1:0];
  always @(posedge clk) begin
    if (wen&&waddr!=0) rf[waddr] <= wdata;
    $display("x0=%d x1=%d x2=%d x3=%d\n", rf[0], rf[1], rf[2], rf[3]);
    $display("x1(ra)=%d x10(a0)=%d\n", rf[1], rf[10]);
  end
  assign rdata1=(raddr1==0)?0:rf[raddr1];
  assign rdata2=(raddr2==0)?0:rf[raddr2];
endmodule