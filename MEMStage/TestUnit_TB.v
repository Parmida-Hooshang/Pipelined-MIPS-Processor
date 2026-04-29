// This testbench makes sure the cache and the data memory work well together

`timescale  1ns / 1ps
`include "MEMStage/TestUnit.v"
module TestUnit_TB;

// TestUnit Parameters
parameter PERIOD  = 10;


// TestUnit Inputs
reg   clk                                  = 0 ;      
reg   [31:0]  addr                         = 0 ;      
reg   [31:0]  data                         = 0 ;      
reg   read                                 = 0 ;      
reg   write                                = 0 ;    

// TestUnit Outputs

initial begin
    forever #(PERIOD/2)  clk=~clk;
end

TestUnit  u_TestUnit (
    .clk                     ( clk           ),       
    .addr                    ( addr          ),       
    .data                    ( data          ),       
    .read                    ( read          ),       
    .write                   ( write         )        
);

integer i;
initial begin
    $dumpfile("test.vcd");
    $dumpvars(0, TestUnit_TB);

    // dumping cache lines
    for (i = 0; i < 1024 ; i = i + 1) begin
        $dumpvars(0, u_TestUnit.csh.cache_set1[i]);
        $dumpvars(0, u_TestUnit.csh.cache_set2[i]);
    end
end

initial begin
    #2
    addr = 12;
    data = 74;
    write = 1;

    #100
    write = 0;
    read = 1;

    #100
    read = 0;
    addr = 12 + 8192;
    data = 36;
    write = 1;

    #100
    write = 0;
    read = 1;

    #100
    read = 0;
    addr = 12 + 2 * 8192;
    data = 17;
    write = 1;

    #100
    write = 0;
    read = 1;

    #100
    read = 0;
    addr = 12 + 3 * 8192;
    data = 43;
    write = 1;

    #100
    write = 0;
    #10
    addr = 12;
    read = 1;
    // most probably missed

    #100
    addr = 12 + 8192;
    write = 0;
    read = 1;
    // most probably available

    #100

    $finish;
end

endmodule