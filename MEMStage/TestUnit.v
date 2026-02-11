`timescale 1ns / 1ps
`include "MEMStage/Cache.v"
`include "MEMStage/DataMemory.v"

module TestUnit(
    input clk,
    input [31:0] addr,
    input [31:0] data,
    input read,
    input write
    );

    wire miss, memory_write;
    wire [31:0] data_from_cache, data_from_mem, wb_addr, final_result;

    Cache csh(
        .addr(addr),
        .write_data_cache(data),
        .write_en(write),
        .clk(clk),
        .miss(miss),
        .memory_write(memory_write),
        .data(data_from_cache),
        .write_back_addr(wb_addr)
    );

    DataMemory mem(
        .addr(addr),
        .write_data(data),
        .clk(clk),
        .write_en(write),
        .read(read && miss),
        .read_data(data_from_mem)
    );

    assign final_result = (read && miss) ? data_from_mem : data_from_cache;
    
endmodule