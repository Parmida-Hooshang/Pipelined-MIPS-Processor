`timescale 1ns / 1ps

module HazardUnit(
    input clk,
    input [4:0] write_reg_w,
    input reg_write_w,
    input [4:0] write_reg_m,
    input reg_write_m,
    input mem_to_reg_m,
    input [4:0] write_reg_e,
    input reg_write_e,
    input mem_to_reg_e,
    input mem_to_reg_d,
    input mem_write_d,
    input [4:0] rs_e,
    input [4:0] rt_e,
    input [4:0] rs_d,
    input [4:0] rt_d,
    input branch_d,
    input read_signal,
    output reg [1:0] forward_a_e,
    output reg [1:0] forward_b_e,
    output reg flush_e,
    output reg forward_a_d,
    output reg forward_b_d,
    output reg stall_d,
    output reg stall_f,
    output reg stall_e,
    output reg stall_m,
    output reg stall_w,
    output reg lw_stall
    );

    reg branch_stall, mem_stall, prev_stall_e;

    always @(*) begin
        // forwarding
        if(rs_e != 0 && rs_e == write_reg_m && reg_write_m) begin
            forward_a_e = 2'b10;
        end
        else if (rs_e != 0 && rs_e == write_reg_w && reg_write_w) begin
            forward_a_e = 2'b01;
        end
        else begin
            forward_a_e = 2'b00;
        end

        if(rt_e != 0 && rt_e == write_reg_m && reg_write_m) begin
            forward_b_e = 2'b10;
        end
        else if (rt_e != 0 && rt_e == write_reg_w && reg_write_w) begin
            forward_b_e = 2'b01;
        end
        else begin
            forward_b_e = 2'b00;
        end


        forward_a_d = (rs_d != 0 && rs_d == write_reg_m && reg_write_m);
        forward_b_d = (rt_d != 0 && rt_d == write_reg_m && reg_write_m);


        // stall
        branch_stall = ((branch_d && reg_write_e && (write_reg_e == rs_d || write_reg_e == rt_d)) ||
                        (branch_d && mem_to_reg_m && (write_reg_m == rs_d || write_reg_m == rt_d)));

        mem_stall = read_signal;

        if (!(prev_stall_e === 0 && mem_stall) && rt_e != 0 && (rs_d == rt_e || rt_d == rt_e) && mem_to_reg_e && (!mem_to_reg_d) && (!mem_write_d)) begin
            lw_stall = 1;    
        end
        else begin
            lw_stall = 0;
        end

        stall_f = (lw_stall || branch_stall || mem_stall);
        stall_f = (stall_f === 1'bx || stall_f === 1'bz) ? 0 : stall_f;
        stall_d = (lw_stall || branch_stall || mem_stall);
        stall_d = (stall_d === 1'bx || stall_d === 1'bz) ? 0 : stall_d;
        stall_m = mem_stall;
        stall_m = (stall_m === 1'bx || stall_m === 1'bz) ? 0 : stall_m;
        stall_w = mem_stall;
        stall_w = (stall_w === 1'bx || stall_w === 1'bz) ? 0 : stall_w;
        stall_e = mem_stall;
        stall_e = (stall_e === 1'bx || stall_e === 1'bz) ? 0 : stall_e;
        flush_e = branch_stall;
        flush_e = (flush_e === 1'bx || flush_e === 1'bz) ? 0 : flush_e;

    end

    always @(posedge clk) begin
        if (!mem_stall) begin
           prev_stall_e <= stall_e;   
        end     
    end
    
endmodule