// IF / ID pipeline register

`timescale 1ns / 1ps

module Hazard1(
    input [31:0] instr,
    input [31:0] pc_plus4,
    input clk,
    input en,
    input clr,
    output reg [31:0] instr_d,
    output reg [31:0] pc_plus4_d
    );

    always @(posedge clk) begin
        if (clr) begin
            // nop
            instr_d <= -1;
        end
        else if (en) begin                                                                                                                                                                                                                                                                                                                                                                              
            instr_d <= instr;
            pc_plus4_d <= pc_plus4;
        end
    end
    
endmodule