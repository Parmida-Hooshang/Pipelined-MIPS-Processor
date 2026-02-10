`timescale 1ns / 1ps

module MUX3(
    input [31:0] in_0,
    input [31:0] in_1,
    input [31:0] in_2,
    input [1:0] sel,
    output reg [31:0] out
    );

    always @(*) begin
        case (sel)
            2'b00: out = in_0;
            2'b01: out = in_1; 
            default: out = in_2;
        endcase
    end
    
endmodule