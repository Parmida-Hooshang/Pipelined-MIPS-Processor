`timescale 1ns / 1ps

module ALU(
    input [31:0] src_a,
    input [31:0] src_b,
    input [2:0] ctrl,
    output reg [31:0] out,
	output reg zero
    );
	 
	always @(*) begin
		case (ctrl)	
			3'b000: out = src_a + src_b;
			3'b001: out = src_a - src_b;
			3'b010: out = src_a * src_b;
			3'b011: out = src_a & src_b;
			3'b100: out = src_a | src_b;
			3'b101: out = src_a ^ src_b;
			3'b110: out = src_a << src_b[4:0];
			3'b111: out = src_a >> src_b[4:0];
			default: out = 32'b0;
		endcase

        zero = (out == 32'b0);
	end

endmodule