`timescale 1ns / 1ps

module InstructionMemory(
    input [31:0] pc,
    output reg [31:0] instr
    );

    reg [31:0] i_memory[0:1023];
	 
	initial begin
		$readmemh("IFStage/IMemory.mem", i_memory);
	end

    always @(*) begin
        instr = i_memory[pc[31:2]];
    end
    
endmodule