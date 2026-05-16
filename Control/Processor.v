`timescale 1ns / 1ps
`include "IFStage/InstructionMemory.v"
`include "IFStage/MUX.v"
`include "IFStage/PC.v"
`include "IDStage/RegFile.v"
`include "IDStage/SignExtend.v"
`include "EXStage/ALU.v"
`include "EXStage/ALUControl.v"
`include "EXStage/MUX3.v"
`include "EXStage/MUX5b.v"
`include "MEMStage/Cache.v"
`include "MEMStage/DataMemory.v"
`include "Control/ControlUnit.v"
`include "Hazards/Hazard1.v"
`include "Hazards/Hazard2.v"
`include "Hazards/Hazard3.v"
`include "Hazards/Hazard4.v"
`include "Hazards/HazardUnit.v"

module Processor(
    input clk
    );

    wire [31:0] pc_branch, pc, pc_prime, rd1_d, rd2_d, rd1_e, rd2_e, instr,
                instr_d, pc_plus4_d, result_w, rd1_mux, rd2_mux, imm_d,
                imm_e, alu_out_m, alu_a_e, alu_b_e, write_data_e, alu_out_e,
                write_data_m, data_from_cache, data_to_mem, wb_addr, mem_addr,
                data_from_mem, read_data_w, alu_out_w, read_data_m, cache_write_data;
    wire branch_d, stall_f, stall_d, reg_write_d, reg_write_e,
                reg_write_m, reg_write_w, mem_to_reg_d, mem_to_reg_e, 
                mem_to_reg_m, mem_to_reg_w, mem_write_d, mem_write_e,
                mem_write_m, alu_src_d, alu_src_e, reg_dst_d, reg_dst_e, 
                forward_a_d, forward_b_d, flush_e, miss, memory_write,
                stall_m, stall_w, read_signal, cache_write, stall_e, lw_stall;
    wire [1:0] alu_op, forward_a_e, forward_b_e;
    wire [2:0] alu_ctrl_d, alu_ctrl_e;
    wire [4:0] write_reg_e, write_reg_m, write_reg_w, rs_e, rt_e, rd_e;

    // ----------- IFStage ----------- //
    MUX mux_pc(
        .in_0(pc + 4),
        .in_1(pc_plus4_d + (imm_d * 4)),
        .sel(branch_d && (rd1_d == rd2_d)),
        .out(pc_prime)
    );

    PC pc_(
        .pc_prime(pc_prime),
        .clk(clk),
        .en(!stall_f),
        .pc(pc)
    );

    InstructionMemory imem(
        .pc(pc),
        .instr(instr)
    );

    Hazard1 if_id(
        .instr(instr),
        .pc_plus4(pc + 4),
        .clk(clk),
        .en(!stall_d),
        .clr(branch_d && (rd1_d == rd2_d)),
        .instr_d(instr_d),
        .pc_plus4_d(pc_plus4_d)
    );


    // ----------- IDStage ----------- //
    ControlUnit CU(
        .opcode(instr_d[31:26]),
        .funct(instr_d[5:0]),
        .lw_stall(lw_stall),
        .reg_write(reg_write_d),
        .mem_to_reg(mem_to_reg_d),
        .mem_write(mem_write_d),
        .alu_op(alu_op),
        .alu_src(alu_src_d),
        .reg_dst(reg_dst_d),
        .branch(branch_d)
    );

    ALUControl alu_ctrl(
        .op_sel(alu_op),
        .func(instr_d[5:0]),
        .ctrl(alu_ctrl_d)
    );

    RegFile rf(
        .a1(instr_d[25:21]),
        .a2(instr_d[20:16]),
        .a3(write_reg_w),
        .write_data(result_w),
        .clk(clk),
        .write_en(reg_write_w),
        .rd1(rd1_mux),
        .rd2(rd2_mux)
    );

    SignExtend sign_ext(
    .imm(instr_d[15:0]),
    .sign_imm(imm_d)
    );

    MUX mux_rd1(
        .in_0(rd1_mux),
        .in_1(alu_out_m),
        .sel(forward_a_d),
        .out(rd1_d)
    );

    MUX mux_rd2(
        .in_0(rd2_mux),
        .in_1(alu_out_m),
        .sel(forward_b_d),
        .out(rd2_d)
    );

    Hazard2 id_ex(
        .clk(clk),
        .reg_write_d(reg_write_d),
        .mem_to_reg_d(mem_to_reg_d),
        .mem_write_d(mem_write_d),
        .alu_ctrl_d(alu_ctrl_d),
        .alu_src_d(alu_src_d),
        .reg_dst_d(reg_dst_d),
        .rd1(rd1_d),
        .rd2(rd2_d),
        .rs_d(instr_d[25:21]),
        .rt_d(instr_d[20:16]),
        .rd_d(instr_d[15:11]),
        .imm_d(imm_d),
        .clr(flush_e),
        .stall(stall_e),
        .reg_write_e(reg_write_e),
        .mem_to_reg_e(mem_to_reg_e),
        .mem_write_e(mem_write_e),
        .alu_ctrl_e(alu_ctrl_e),
        .alu_src_e(alu_src_e),
        .reg_dst_e(reg_dst_e),
        .rd1_e(rd1_e),
        .rd2_e(rd2_e),
        .rs_e(rs_e),
        .rt_e(rt_e),
        .rd_e(rd_e),
        .imm_e(imm_e)
    );


    // ----------- EXStage ----------- //
    MUX3 alu_a(
        .in_0(rd1_e),
        .in_1(result_w),
        .in_2(alu_out_m),
        .sel(forward_a_e),
        .out(alu_a_e)
    );

    MUX3 alu_b(
        .in_0(rd2_e),
        .in_1(result_w),
        .in_2(alu_out_m),
        .sel(forward_b_e),
        .out(write_data_e)
    );

    MUX alu_b2(
        .in_0(write_data_e),
        .in_1(imm_e),
        .sel(alu_src_e),
        .out(alu_b_e)
    );

    ALU alu(
        .src_a(alu_a_e),
        .src_b(alu_b_e),
        .ctrl(alu_ctrl_e),
        .out(alu_out_e),
        .zero()
    );

    MUX5b wre(
        .in_0(rt_e),
        .in_1(rd_e),
        .sel(reg_dst_e),
        .out(write_reg_e)
    );

    Hazard3 ex_mem(
        .clk(clk),
        .reg_write_e(reg_write_e),
        .mem_to_reg_e(mem_to_reg_e),
        .mem_write_e(mem_write_e),
        .alu_out_e(alu_out_e),
        .write_data_e(write_data_e),
        .write_reg_e(write_reg_e),
        .en(!stall_m),
        .reg_write_m(reg_write_m),
        .mem_to_reg_m(mem_to_reg_m),
        .mem_write_m(mem_write_m),
        .alu_out_m(alu_out_m),
        .write_data_m(write_data_m),
        .write_reg_m(write_reg_m)
    );


    // ----------- MEMStage ----------- //
    MUX cache_data_in(
        .in_0(write_data_m),
        .in_1(data_from_mem),
        .sel((read_signal === 1'bx)? 0 : read_signal),
        .out(cache_write_data)
    );

    Cache cache(
        .addr(alu_out_m),
        .write_data_cache(cache_write_data),
        .write_en(mem_write_m || cache_write),
        .read(((mem_to_reg_m === 1'bx || mem_to_reg_m === 1'bz) ? 0 : mem_to_reg_m)),
        .clk(clk),
        .miss(miss),
        .memory_write(memory_write),
        .data(data_from_cache),
        .data_to_mem(data_to_mem),
        .write_back_addr(wb_addr)
    );

    MUX mem_addr_mux(
        .in_0(alu_out_m),
        .in_1(wb_addr),
        .sel(memory_write),
        .out(mem_addr)
    );

    DataMemory dmem(
        .addr(mem_addr),
        .write_data(data_to_mem),
        .clk(clk),
        .write_en(memory_write),
        .read(mem_to_reg_m && miss),
        .read_data(data_from_mem),
        .read_signal(read_signal),
        .cache_write(cache_write)
    );

    MUX mem_final(
        .in_0(data_from_cache),
        .in_1(data_from_mem),
        .sel(read_signal),
        .out(read_data_m)
    );

    Hazard4 mem_wb(
        .clk(clk),
        .reg_write_m(reg_write_m),
        .mem_to_reg_m(mem_to_reg_m),
        .read_data_m(read_data_m),
        .alu_out_m(alu_out_m),
        .write_reg_m(write_reg_m),
        .en(!stall_w),
        .reg_write_w(reg_write_w),
        .mem_to_reg_w(mem_to_reg_w),
        .read_data_w(read_data_w),
        .alu_out_w(alu_out_w),
        .write_reg_w(write_reg_w)
    );


    // ----------- WBStage ----------- //
    MUX result(
        .in_0(alu_out_w),
        .in_1(read_data_w),
        .sel(mem_to_reg_w),
        .out(result_w)
    );


    // ----------- Hazard Unit ----------- //
    HazardUnit hzrd(
        .clk(clk),
        .write_reg_w(write_reg_w),
        .reg_write_w(reg_write_w),
        .write_reg_m(write_reg_m),
        .reg_write_m(reg_write_m),
        .mem_to_reg_m(mem_to_reg_m),
        .write_reg_e(write_reg_e),
        .reg_write_e(reg_write_e),
        .mem_to_reg_e(mem_to_reg_e),
        .mem_to_reg_d(mem_to_reg_d),
        .mem_write_d(mem_write_d),
        .rs_e(rs_e),
        .rt_e(rt_e),
        .rs_d(instr_d[25:21]),
        .rt_d(instr_d[20:16]),
        .branch_d(branch_d),
        .read_signal(read_signal),
        .forward_a_e(forward_a_e),
        .forward_b_e(forward_b_e),
        .flush_e(flush_e),
        .forward_a_d(forward_a_d),
        .forward_b_d(forward_b_d),
        .stall_d(stall_d),
        .stall_f(stall_f),
        .stall_e(stall_e),
        .stall_m(stall_m),
        .stall_w(stall_w),
        .lw_stall(lw_stall)
    );

    
endmodule