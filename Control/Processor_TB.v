`timescale  1ns / 1ps
`include "Control/Processor.v"

module Processor_TB;

// Processor Parameters
parameter PERIOD  = 10;


// Processor Inputs
reg   clk                                  = 0 ;       

// Processor Outputs



initial begin
    forever #(PERIOD/2)  clk=~clk;
end

Processor  u_Processor (
    .clk                     ( clk   )
);

integer i;
initial begin
    $dumpfile("test.vcd");
    $dumpvars(0, Processor_TB);

    // dumping cache lines
    for (i = 0; i < 1024 ; i = i + 1) begin
        $dumpvars(0, u_Processor.cache.cache_set1[i]);
        $dumpvars(0, u_Processor.cache.cache_set2[i]);
    end

    // dumping registers
    for (i = 0; i < 32 ; i = i + 1) begin
        $dumpvars(0, u_Processor.rf.register[i]);
        $dumpvars(0, u_Processor.rf.register[i]);
    end

    // dumping a few memory entries
    $dumpvars(0, u_Processor.dmem.d_memory[0]);
    $dumpvars(0, u_Processor.dmem.d_memory[2048]);
    $dumpvars(0, u_Processor.dmem.d_memory[4096]);
end

initial begin

    #1000
    $finish;
end

endmodule