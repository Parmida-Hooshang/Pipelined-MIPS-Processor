`timescale 1ns / 1ps

module Hazard4(
    input clk,
    input reg_write_m,
    input mem_to_reg_m,
    input [31:0] read_data_m,
    input [31:0] alu_out_m,
    input [4:0] write_reg_m,
    input en,

    output reg reg_write_w,
    output reg mem_to_reg_w,
    output reg [31:0] read_data_w,
    output reg [31:0] alu_out_w,
    output reg [4:0] write_reg_w
    );

    always @(posedge clk) begin
        if (en) begin
            reg_write_w <= reg_write_m; 
            mem_to_reg_w <= mem_to_reg_m; 
            read_data_w <= read_data_m; 
            alu_out_w <= alu_out_m;
            write_reg_w <= write_reg_m; 
        end 
    end
    
endmodule