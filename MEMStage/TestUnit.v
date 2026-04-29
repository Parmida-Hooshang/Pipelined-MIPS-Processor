`timescale 1ns / 1ps
`include "MEMStage/Cache.v"
`include "MEMStage/DataMemory.v"
`include "IFStage/MUX.v"

module TestUnit(
    input clk,
    input [31:0] addr,
    input [31:0] data,
    input read,
    input write
    );

    wire miss, memory_write, cache_write, read_signal;
    wire [31:0] data_from_cache, data_from_mem, wb_addr, 
    final_result, mem_addr, data_to_mem, cache_write_data;

    MUX cache_data_in(
        .in_0(data),
        .in_1(data_from_mem),
        .sel((read_signal === 1'bx)? 0 : read_signal),
        .out(cache_write_data)
    );
    
    Cache csh(
        .addr(addr),
        .write_data_cache(cache_write_data),
        .write_en(write || cache_write),
        .read(read),
        .clk(clk),
        .miss(miss),
        .memory_write(memory_write),
        .data(data_from_cache),
        .data_to_mem(data_to_mem),
        .write_back_addr(wb_addr)
    );

    MUX mem_addr_mux(
        .in_0(addr),
        .in_1(wb_addr),
        .sel(memory_write),
        .out(mem_addr)
    );

    DataMemory mem(
        .addr(mem_addr),
        .write_data(data_to_mem),
        .clk(clk),
        .write_en(memory_write),
        .read(read && miss),
        .read_data(data_from_mem),
        .read_signal(read_signal),
        .cache_write(cache_write)
    );

    assign final_result = (read && miss) ? data_from_mem : data_from_cache;
    
endmodule