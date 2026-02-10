`timescale 1ns / 1ps

module ALUControl(
    input [1:0] op_sel,
    input [5:0] func,
    output reg [2:0] ctrl
    );
	
	always @(*) begin
		case (op_sel)
			2'b00: ctrl = 3'b000;
			2'b01: ctrl = 3'b001;
			2'b10: begin
				case (func) 
					6'b001000: ctrl = 3'b000;
					6'b001001: ctrl = 3'b001;
					6'b001010: ctrl = 3'b010;
					6'b010000: ctrl = 3'b011;
					6'b010001: ctrl = 3'b100;
					6'b010010: ctrl = 3'b101;
					6'b011000: ctrl = 3'b110;
					6'b011001: ctrl = 3'b111;
					default: ctrl = 3'b000;
				endcase
			end
			default: ctrl = 3'b000;
		endcase
	end
	
endmodule
