`timescale 1ns / 1ps

module Hazard2(
    input clk,
    input reg_write_d,
    input mem_to_reg_d,
    input mem_write_d,
    input [2:0] alu_ctrl_d,
    input alu_src_d,
    input reg_dst_d,
    input [31:0] rd1,
    input [31:0] rd2,
    input [4:0] rs_d,
    input [4:0] rt_d,
    input [4:0] rd_d,
    input [31:0] imm_d,
    input clr,
    input stall,

    output reg reg_write_e,
    output reg mem_to_reg_e,
    output reg mem_write_e,
    output reg [2:0] alu_ctrl_e,
    output reg alu_src_e,
    output reg reg_dst_e,
    output reg [31:0] rd1_e,
    output reg [31:0] rd2_e,
    output reg [4:0] rs_e,
    output reg [4:0] rt_e,
    output reg [4:0] rd_e,
    output reg [31:0] imm_e
    );

    reg reg_write_e_prev;
    reg mem_to_reg_e_prev;
    reg mem_write_e_prev;
    reg [2:0] alu_ctrl_e_prev;
    reg alu_src_e_prev;
    reg reg_dst_e_prev;

    reg [31:0] rd1_e_prev;
    reg [31:0] rd2_e_prev;

    reg [4:0] rs_e_prev;
    reg [4:0] rt_e_prev;
    reg [4:0] rd_e_prev;

    reg [31:0] imm_e_prev;

    always @(posedge clk) begin
        if(stall) begin
            // nop
        end
        else if(clr) begin
            // clear
            
            reg_write_e = reg_write_e_prev;
            mem_to_reg_e = mem_to_reg_e_prev;
            mem_write_e = mem_write_e_prev;
            alu_ctrl_e = alu_ctrl_e_prev;
            alu_src_e = alu_src_e_prev;
            reg_dst_e = reg_dst_e_prev;

            rd1_e = rd1_e_prev;
            rd2_e = rd2_e_prev;

            rs_e = rs_e_prev;
            rt_e = rt_e_prev;
            rd_e = rd_e_prev;

            imm_e = imm_e_prev;


            reg_write_e <= reg_write_d;
            mem_to_reg_e <= mem_to_reg_d;
            mem_write_e <= mem_write_d;
            alu_ctrl_e <= alu_ctrl_d;
            alu_src_e <= alu_src_d;
            reg_dst_e <= reg_dst_d;

            rd1_e <= rd1;
            rd2_e <= rd2;

            rs_e <= rs_d;
            rt_e <= rt_d;
            rd_e <= rd_d;

            imm_e <= imm_d;
        end
        else begin
            reg_write_e <= reg_write_d;
            mem_to_reg_e <= mem_to_reg_d;
            mem_write_e <= mem_write_d;
            alu_ctrl_e <= alu_ctrl_d;
            alu_src_e <= alu_src_d;
            reg_dst_e <= reg_dst_d;

            rd1_e <= rd1;
            rd2_e <= rd2;

            rs_e <= rs_d;
            rt_e <= rt_d;
            rd_e <= rd_d;

            imm_e <= imm_d; 



            reg_write_e_prev <= reg_write_e;
            mem_to_reg_e_prev <= mem_to_reg_e;
            mem_write_e_prev <= mem_write_e;
            alu_ctrl_e_prev <= alu_ctrl_e;
            alu_src_e_prev <= alu_src_e;
            reg_dst_e_prev <= reg_dst_e;

            rd1_e_prev <= rd1;
            rd2_e_prev <= rd2;

            rs_e_prev <= rs_e;
            rt_e_prev <= rt_e;
            rd_e_prev <= rd_e;

            imm_e_prev <= imm_e; 
        end
    end
    
endmodule