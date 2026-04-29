`timescale 1ns / 1ps

module MUX5b(
    input [4:0] in_0,
    input [4:0] in_1,
    input sel,
    output reg [4:0] out
    );

    always @(*) begin
        out = (sel ? in_1 : in_0);
    end
    
endmodule