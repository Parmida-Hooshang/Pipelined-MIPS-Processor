# Pipelined-MIPS-Processor
Inspired by the design presented in the book, "Digital Design and Computer Architecture" by David Harris and Sarah Harris, this pipelined processor features custom additions such as an 8-kB **two-way set-associative** cache with **write-back** and **write-allocate** policies, **cache miss delay simulation**, **silent writes optimization**, and **cold boot** support. The **automation** scripts eliminate the need for writing Verilog testbenches for testing the processor. Instead, you can directly run MIPS Assembly code on the processor and observe its behavior.

## Features
- ***Cache***: two-way set-associative + write-back and write-allocate policies ([testcase 2](./Testcases/2/explanation.jpg) focuses on cache)

- ***Silent Writes vs. Dirty Bit***: a silent write to an existing cache line doesn't set the dirty bit (preserves its value); this reduces the number of memory writes due to eviction (highlighted in [testcase 1](./Testcases/1/silent_write.jpg) - in fact, this testcase made me think of implementing it)

- ***Cache Miss Delay***: main memory simulates cache miss penalty (4 additional cycles) (you can observe it in most of the testcases including [testcase 1](./Testcases/1/explanation.jpg))

- ***Forwarding***: all 4 main paths: EX --> EX, MEM --> MEM, MEM --> EX, WB --> ID (writing to the register file on the falling edge); so a RAW dependency stalls the pipeline only if it's caused by an ALU instruction after `lw` (see [testcase 4](./Testcases/4/explanation.jpg)), or by a branch instruction whose source registers depend on the instruction that comes right before it (because we determine the branch direction in the ID stage, so the previous instruction hasn't reached a forwarding path yet) (see [testcase 5](./Testcases/5/explanation.jpg))

- ***Always-not-taken Static Branch Prediction***: to improve performance, we don't insert a branch bubble when the branch direction is not determined yet; instead, the next instruction is fetched as if the branch is not taken (on misprediction, we flush it) (take a look at [testcase 5](./Testcases/5/explanation.jpg) for a comprehensive example)

- ***Cold Boot***: the testbench (`Processor_TB.v`) merely generates the clock signal and doesn't do any initialization; anything else is taken care of solely by the processor itself

- ***Automation***: [Python scripts](./Automation/) for translating MIPS Assembly to machine code and initializing the instruction memory; in other words, you don't need to write Verilog testbenches to test this processor, just write MIPS Assembly code and the scripts feed it into the instruction memory

## Sample Testcase
To debug the processor and ensure accurate functionality, I have written some simple [testcases](./Testcases/) in MIPS Assembly. Each testcase directory contains an `.asm` file, a `waveform.png`, and an `explanation.png`, which is my analysis of the processor's behavior in the associated testcase. The explanation pictures were very helpful in the debug process. The notes also justify the processor's behavior in subtle scenarios.

As an example, you can take a look at the picture below, which is the simulation analysis of [this](./Testcases/1/simple_load_store.asm) MIPS Assembly code, where we mostly study the memory and cache behavior plus the effects of the `lw` stall.

![lw_stall](./Testcases/1/explanation.jpg)

Another example is [this](./Testcases/5/lw_and_branch.asm) MIPS code, where we study the processor's behavior with regard to branches.

![branch](./Testcases/5/explanation.jpg)

> You can also write your own MIPS Assembly code, use the automation scripts (see below for usage), and simulate. But make sure the instructions you write are within the supported scope of this processor's ISA. The fundamental instructions are supported and a list of them is given at the beginning of [`mips_to_machine_code.py`](./Automation/mips_to_machine_code.py).

## Automation 
In order to facilitate testing the processor, I have written some [Python scripts](./Automation/) that you can use to load MIPS instructions to the instruction memory. 

```
python .\Automation\mips_to_machine_code.py <path_to_asm_code> <path_to_IMEM.mem>
```

For example,
```
python .\Automation\mips_to_machine_code.py .\Testcases\5\lw_and_branch.asm .\IFStage\IMemory.mem
```

## Simulation

To simulate the processor, you need to compile `Control/Processor_TB.v`. For instance, you can compile using Icarus Verilog and view the waveform using GTKWave:
```
iverilog .\Control\Processor_TB.v
vvp a.out
gtkwave .\test.vcd
```

## Purpose of This Project
- integrating cache into the classic MIPS pipeline
- getting to grips with the challenges imposed by the write-allocate and write-back policies, esp. on eviction 
- tackling the necessary modifications to control signals (such as forwarding signals or pipeline stall signals) due to cache miss penalty 
- simulating variable MEM stage duration brought about by cache hit/miss
- observing the pipeline flush due to branch misprediction 
- providing a performance baseline for future optimization projects 

## Challenges Overcome 
- modifying the forwarding logic to support cache miss penalty 
- evicting a dirty cache line and writing it back to the memory when another piece of data has just been read from the memory and needs to be cached (handling cache to memory and memory to cache in the same cycle)
- probing the memory on a cache miss and writing the data into the cache when main memory provides it
- ensuring that the speculatively fetched instruction (by the always-not-taken static branch prediction) doesn't change the architectural state on misprediction
- ensuring that control signals (e.g. write_en) don't change the architectural state when the pipeline is stalled
- ensuring that when the `lw` stall propagates to the write-back stage, it won't change the values of the registers

## Possible Further Enhancements 
- Currently, we only circumvent silent writes to existing cache lines. A smart write-allocate policy would avoid setting the dirty bit even when a silent `sw` brings a new line to the cache. 
- A dynamic 2-bit branch predictor would improve performance.
- Now that we have a cache in the pipeline, adding a prefetcher to the architecture makes sense. 