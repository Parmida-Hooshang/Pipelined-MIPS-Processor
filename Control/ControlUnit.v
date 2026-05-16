`timescale 1ns / 1ps

module ControlUnit(
    input [5:0] opcode,
    input [5:0] funct,
    input lw_stall,
    output reg reg_write,
    output reg mem_to_reg,
    output reg mem_write,
    output reg [1:0] alu_op,
    output reg alu_src,
    output reg reg_dst,
    output reg branch
    );

	 
	always @(*) begin
		case (opcode)
			6'b000000: begin // R-type
				reg_write = (!lw_stall); reg_dst = 1; alu_src = 0;
                branch = 0; mem_write = 0; mem_to_reg = 0;
                alu_op = 2'b10;
			end
			
			6'b100011: begin // lw
				reg_write = 1; reg_dst = 0; alu_src = 1;
                branch = 0; mem_write = 0; mem_to_reg = 1;
                alu_op = 2'b00;
			end
			
			6'b101011: begin // sw
				reg_write = 0; reg_dst = 1'bx; alu_src = 1;
                branch = 0; mem_write = 1; mem_to_reg = 0;
                alu_op = 2'b00;
			end
			
			6'b000100: begin // beq
				reg_write = 0; reg_dst = 1'bx; alu_src = 0;
                branch = 1; mem_write = 0; mem_to_reg = 0;
                alu_op = 2'b01;
			end

            6'b001000: begin // addi
				reg_write = (!lw_stall); reg_dst = 0; alu_src = 1;
                branch = 0; mem_write = 0; mem_to_reg = 0;
                alu_op = 2'b00;
			end
		
			default: begin // nop
				reg_write = 0; reg_dst = 1'bx; alu_src = 1'bx;
                branch = 0; mem_write = 0; mem_to_reg = 0;
                alu_op = 2'bxx;
			end
			
		endcase
	end


endmodule
