// write-back
// write-allocate
// 2-way set-associative
// 8 KB

`timescale 1ns / 1ps

module Cache(
    input [31:0] addr,
    input [31:0] write_data_cache,
    input write_en,
    input read,
    input clk,
    output reg miss,
    output reg memory_write,
    output reg [31:0] data,
    output reg [31:0] data_to_mem,
    output reg [31:0] write_back_addr
    );

    reg conflict = 0;

    reg [53:0] cache_set1[0:1023];
    reg [53:0] cache_set2[0:1023];
    // Because some compilers don't support 2D arrays

    integer i;
    initial begin
        for (i = 0; i < 1024; i = i + 1) begin
            cache_set1[i] = 0;
            cache_set2[i] = 0;
        end
    end

    reg evict_set = 0;

    //                ------------------------------------------
    // cache line =  | valid | dirty | 20-bit Tag | 32-bit Data |
    //                ------------------------------------------ 

    always @(*) begin
        conflict = (write_en && 
            ((cache_set1[addr[11:2]][53] && cache_set1[addr[11:2]][51:32] != addr[31:12]) && 
            ((cache_set2[addr[11:2]][53] && cache_set2[addr[11:2]][51:32] != addr[31:12]))));
        
        miss = ((!cache_set1[addr[11:2]][53] || cache_set1[addr[11:2]][53] && cache_set1[addr[11:2]][51:32] != addr[31:12]) && 
           (!cache_set2[addr[11:2]][53] || cache_set2[addr[11:2]][53] && cache_set2[addr[11:2]][51:32] != addr[31:12]));
        
        if(cache_set1[addr[11:2]][53] && cache_set1[addr[11:2]][51:32] == addr[31:12]) begin
            data = cache_set1[addr[11:2]][31:0];
        end
        else if(cache_set2[addr[11:2]][53] && cache_set2[addr[11:2]][51:32] == addr[31:12]) begin
            data = cache_set2[addr[11:2]][31:0];
        end

        if (evict_set) begin
            write_back_addr = {{cache_set1[addr[11:2]][51:32]}, {addr[11:0]}};
            memory_write = (conflict && cache_set1[addr[11:2]][52]);
            data_to_mem = cache_set1[addr[11:2]][31:0];
        end
        else begin
            write_back_addr = {{cache_set2[addr[11:2]][51:32]}, {addr[11:0]}};
            memory_write = (conflict && cache_set2[addr[11:2]][52]);
            data_to_mem = cache_set2[addr[11:2]][31:0];
        end
    end
    
    always @(negedge clk) begin
        if(write_en) begin
            if(miss) begin
                if(conflict) begin
                    if (evict_set) begin
                        cache_set1[addr[11:2]][53] <= 1;
                        cache_set1[addr[11:2]][51:32] <= addr[31:12];
                        cache_set1[addr[11:2]][31:0] <= write_data_cache;
                        cache_set1[addr[11:2]][52] <= !(read);
                    end
                    else begin
                        cache_set2[addr[11:2]][53] <= 1;
                        cache_set2[addr[11:2]][51:32] <= addr[31:12];
                        cache_set2[addr[11:2]][31:0] <= write_data_cache;
                        cache_set2[addr[11:2]][52] <= !(read);
                    end
                end
                else begin
                    if (!cache_set1[addr[11:2]][53]) begin
                        cache_set1[addr[11:2]][53] <= 1;
                        cache_set1[addr[11:2]][51:32] <= addr[31:12];
                        cache_set1[addr[11:2]][31:0] <= write_data_cache;
                        cache_set1[addr[11:2]][52] <= !(read);
                    end
                    else begin
                        cache_set2[addr[11:2]][53] <= 1;
                        cache_set2[addr[11:2]][51:32] <= addr[31:12];
                        cache_set2[addr[11:2]][31:0] <= write_data_cache;
                        cache_set2[addr[11:2]][52] <= !(read);
                    end
                end
            end
            else begin
                // modify data and set the dirty bit on sw (or preserve the dirty bit if it's a silent write)
                if(cache_set1[addr[11:2]][53] && cache_set1[addr[11:2]][51:32] == addr[31:12]) begin
                    cache_set1[addr[11:2]][31:0] <= write_data_cache;
                    cache_set1[addr[11:2]][52] <= ((read || cache_set1[addr[11:2]][31:0] == write_data_cache) ? cache_set1[addr[11:2]][52] : 1);
                end
                else begin
                    cache_set2[addr[11:2]][31:0] <= write_data_cache;
                    cache_set2[addr[11:2]][52] <= ((read || cache_set2[addr[11:2]][31:0] == write_data_cache) ? cache_set2[addr[11:2]][52] : 1);
                end
            end
        end

        // (almost) random way to pick a set to evict --> parity of the current clk
        evict_set <= !evict_set;
    end
    
endmodule