`timescale 1ns / 1ps

module pc_reg (
   input clk,
   input rst,
   input [31:0] pc_next,
   output reg [31:0] pc
);

always @(posedge clk or posedge rst) begin
   if (rst) begin
       pc <= 32'h003FFFFC; // Reset value - first instruction at 0x00400000 after PC+4
   end else begin
       pc <= pc_next;
	end
end

endmodule
