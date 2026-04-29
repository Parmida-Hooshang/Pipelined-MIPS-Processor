`timescale 1ns / 1ps

module Hazard3(
    input clk,
    input reg_write_e,
    input mem_to_reg_e,
    input mem_write_e,
    input [31:0] alu_out_e,
    input [31:0] write_data_e,
    input [4:0] write_reg_e,
    input en,

    output reg reg_write_m,
    output reg mem_to_reg_m,
    output reg mem_write_m,
    output reg [31:0] alu_out_m,
    output reg [31:0] write_data_m,
    output reg [4:0] write_reg_m
    );

    always @(posedge clk) begin
        if (en) begin
           reg_write_m <= reg_write_e; 
            mem_to_reg_m <= mem_to_reg_e; 
            mem_write_m <= mem_write_e; 
            alu_out_m <= alu_out_e; 
            write_data_m <= write_data_e; 
            write_reg_m <= write_reg_e;          
        end
    end
    
endmodule