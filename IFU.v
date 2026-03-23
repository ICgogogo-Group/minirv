module IFU(
    input clk,
    input [31:0] pc,
    output reg [31:0] inst
);

assign inst = pmem_read(pc);

endmodule