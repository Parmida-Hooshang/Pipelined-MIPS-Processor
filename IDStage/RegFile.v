`timescale 1ns / 1ps

module RegFile(
    input [4:0] a1,
    input [4:0] a2,
    input [4:0] a3,
    input [31:0] write_data,
    input clk,
    input write_en,
    output reg [31:0] rd1,
    output reg [31:0] rd2
    );

    reg [31:0] register[31:0];

    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            register[i] = 0;
        end
    end

    always @(*) begin
        rd1 = register[a1];
        rd2 = register[a2];
    end

    always @(negedge clk) begin
        if(write_en && a3 != 0) begin
            register[a3] <= write_data;
        end
    end
    
endmodule