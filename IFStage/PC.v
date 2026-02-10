`timescale 1ns / 1ps

module PC(
    input [31:0] pc_prime,
    input clk,
    input en,
    output reg [31:0] pc
    );

    reg cold_boot = 1;

    always @(posedge clk) begin
        if (cold_boot) begin
            pc <= 32'b0;
            cold_boot <= 0;
        end
        else if (en) begin
            pc <= pc_prime;
        end
    end
    
endmodule