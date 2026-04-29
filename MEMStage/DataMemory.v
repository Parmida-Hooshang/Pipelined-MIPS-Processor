`timescale 1ns / 1ps

module DataMemory(
    input [31:0] addr,
    input [31:0] write_data,
    input clk,
    input write_en,
    input read,
    output reg [31:0] read_data,
    output read_signal,
    output reg cache_write
    );
    
    reg [31:0] d_memory[0:32767];
    reg [31:0] addr_copy;
    reg started = 0;

    initial begin
		$readmemh("MEMStage/DMemory.mem", d_memory);
	end

    assign read_signal = started || read;

    always @(*) begin
        if(write_en) begin
            d_memory[addr[31:2]] = write_data;
            // I assumed that the data memory can perform
            // write operations in the background while 
            // serving new requests. Even if the new request 
            // is related to the address in which data is being written,
            // it can forward the new value or, in case of a new write
            // request, it cancels the previous one and start the new one
        end
    end

    integer counter = 0;

    always @(posedge clk) begin
        cache_write = 0;
        // Read operations are in reality asynchronous;
        // however, here I'm trying to simulate data
        // memory read delay in case of a cache miss
        if (read || started) begin
            if (counter == 0) begin
                addr_copy = addr;
                started = 1;
            end

            if (counter == 3) begin
                counter = 0;
                started = 0;
                read_data = d_memory[addr_copy[31:2]];
                cache_write = 1;
            end

            if(started) begin
                counter = counter + 1;
            end
        end
    end

endmodule