# rv32i-fp8-systolic-cpu
5-Stage RISC-V CPU with FP8 Systolic Array Accelerator

A 5-stage pipelined RV32I processor written in Verilog, extended with a custom MATMUL instruction that offloads 3×3 matrix multiplication to an FP8 systolic array. Synthesized in Xilinx Vivado and running on a Digilent Basys 3 (Artix-7) FPGA, with single-cycle stepping and a 7-segment writeback display for on-board debug.

Five-stage datapath

Highlights
Classic 5-stage pipeline (IF → ID → EX → MEM → WB) with valid-bit-qualified pipeline registers
25 RV32I instructions plus a custom MATMUL instruction in the custom-0 opcode space
Hazard handling without forwarding: a dependency checker detects RAW hazards against EX, MEM, and WB and inserts bubbles. Branches and jumps resolve in EX and redirect the PC.
3×3 output-stationary systolic array of 9 processing elements, each with an FP8 multiplier and adder. It computes all 27 multiply-accumulates in 7 compute cycles.
Custom FP8 arithmetic: 1 sign, 4 exponent, and 3 mantissa bits, with a programmable exponent bias, round-to-nearest-even, saturation on overflow, and flush-to-zero on underflow
Shared data memory arbitration: MATMUL drains older instructions, then the accelerator takes exclusive ownership of data memory to load operands and write results
Supported Instructions
Type	Instructions
R-type	ADD SUB AND OR XOR SLL SRL SRA
I-type ALU	ADDI ANDI ORI XORI SLLI SRLI SRAI
Memory	LW SW
Branch	BEQ BNE BLT BGE BLTU BGEU
Jump	JAL JALR
Custom	MATMUL
Pipeline Control

The pipeline does not forward values. Correctness comes from stalling and flushing, which the pipeline controller applies in this priority order:

MATMUL in EX. Fetch and decode are held, and MATMUL waits in EX until MEM and WB are empty. The controller then starts the accelerator and hands it the data memory port. The pipeline resumes when the accelerator signals done.
Branch/jump resolving in EX. The PC is redirected to the branch target (or PC+4 if not taken), and the younger stages are flushed.
RAW hazard in ID. The PC and IF/ID are held, and a bubble is injected into EX until the producing instruction has written back.
Branch/jump in ID. Fetch pauses so that no wrong-path instruction enters the pipeline.
The MATMUL Instruction
MATMUL rd, rs1, rs2        opcode = 0001011 (custom-0), funct3 = 000, funct7 = 0000000
Operand	Meaning
rs1	Base byte address of the matrix buffer in data memory
rs2[5:0]	FP8 exponent bias
rd	Set to 1 when the operation completes

Memory layout: each FP8 element is stored in the low byte of its own 32-bit word, in row-major order.

Offset from rs1	Contents
+0 to +32	Matrix A (9 words)
+36 to +68	Matrix B (9 words)
+72 to +104	Result C = A × B (9 words, written by hardware)

Execution: a control FSM in matmul_wrapper.v loads A (9 reads) and B (9 reads), starts the array, waits 7 cycles while it computes, and stores C (9 writes).

Example: matmul x5, x6, x7 encodes to 0x0073028B.

FP8 Format
 7   6     3  2     0
[S | EEEE | MMM]      value = (-1)^S × 1.MMM × 2^(EEEE − bias)
An exponent field of 0000 represents zero (there are no subnormals).
Results too large to represent saturate to the maximum magnitude (0x7F / 0xFF). Results too small flush to zero.
The multiplier and the adder both round to nearest, ties to even.
Each processing element keeps its accumulator in FP8.
Repository Layout
File	Description
top.v	Basys 3 top level: buttons, switches, LEDs, 7-segment display
riscv_processor.v	Processor integration: stages, pipeline registers, control, accelerator
fetch_stage.v	PC and 256-word instruction memory (loaded from program.hex)
decode_stage.v	Instruction decoder and immediate generation
register_file.v	32 × 32-bit register file (x0 hardwired to zero)
execute_stage.v	ALU, branch comparison, and redirect target
memory_stage.v	256-word data memory
writeback_stage.v	Writeback source select
if_id.v id_ex.v ex_mem.v mem_wb.v	Pipeline registers with stall and flush
dependency_check.v	RAW hazard detection
pipeline_control.v	Stall, flush, and accelerator-handoff logic
matmul_wrapper.v	MATMUL control FSM: load A/B, run array, store C
matrix.v	3×3 systolic array and input skew scheduling
processing_element.v	Processing element with FP8 multiply (CF8Mul) and add (CF8Add)
debouncer.v single_pulser.v	Button debounce and one-cycle step pulse
display_mux.v seven_seg_decoder.v	4-digit 7-segment display driver
riscv_processor_tb.v	Simulation testbench (100 MHz clock, logs every writeback)
program.hex	Program loaded into instruction memory
Running It
Simulation
Add all .v files and program.hex to a Vivado project.
Set riscv_processor_tb as the simulation top and run a behavioral simulation.
The console prints each cycle's register writeback, for example Cycle 7: x3 = 0x0000000f.
On the Basys 3
Set top as the design top, add a Basys 3 constraints file, and generate the bitstream.
Program the board and use the controls below.
Control	Function
SW1	Reset (high = held in reset)
BTNC	Advance the processor by one clock cycle
SW0	Show the upper (1) or lower (0) 16 bits of the writeback value
7-segment display	Writeback value in hex (blank when no register is written)
LD4–LD0	Destination register number
LD15	A register write happened this cycle
Writing Programs

program.hex holds one 32-bit instruction per line, in hex. Unused memory is filled with NOPs. The included program exercises the ALU, a load/store round trip, and a RAW hazard:

00500093    addi x1, x0, 5
00a00113    addi x2, x0, 10
002081b3    add  x3, x1, x2      # RAW stall on x1, x2
00302023    sw   x3, 0(x0)       # RAW stall on x3
00002203    lw   x4, 0(x0)
0000006f    jal  x0, 0           # halt loop
Synthesis Results

Target: Basys 3 (Artix-7 XC7A35T), 100 MHz clock.

<!-- TODO: re-run synthesis with a program.hex that issues MATMUL so the systolic array is not optimized away, then fill these in. -->
LUTs	Flip-flops	Latches	Worst setup slack
TBD	TBD	0	TBD
Authors

Gauri Gupta and Siddharth Deshpande, built as a course project at The University of Texas at Austin.
