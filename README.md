# NISC Processor for 1D Gaussian Smoothing

An optimized 8-bit No Instruction Set Computer (NISC) processor implementation in SystemVerilog, designed to perform 1D Gaussian smoothing convolution on an Altera Cyclone V FPGA.

## Overview

This project implements a custom NISC processor architecture specifically tailored for computing 1D Gaussian convolution. The processor achieves efficient FPGA resource utilization with a final cost of **56.5 ALMs** using only a single multiplier and no block memory.

### Key Features

- **Compact Control Words**: 9-bit control words with one-hot encoding
- **Minimal Register Set**: Two 8-bit registers (load and accumulate)
- **Hardware Handshaking**: Built-in handshaking protocol for computation control
- **Optimized Instruction Set**: 12-instruction program with combined load-add operations
- **Direct I/O Mapping**: Register-mapped I/O eliminates dedicated output registers

## Architecture

### Control Word Format

```
Bit:  8     7     6-0
     [ACC][LOAD][immediate]
```

- **ACC**: Selects accumulate register write source
- **LOAD**: Selects load register write source  
- **immediate**: 7-bit signed immediate value (2's complement)

### Instruction Set

| Instruction | Binary Format | Description |
|-------------|---------------|-------------|
| `muli imm`  | `0 0 xxxxxxx` | Multiply register 0 by immediate, store truncated result in register 1 |
| `lwi imm`   | `0 1 xxxxxxx` | Load wave data from memory at index + immediate |
| `add`       | `1 0 xxxxxxx` | Add registers 0 and 1, store in register 1 |
| `adlo imm`  | `1 1 xxxxxxx` | Simultaneously perform add and load operations |

### Components

- **Program Counter**: 4-bit counter for 12 instructions with handshaking support
- **Program Memory**: 12 × 9-bit control word storage
- **Registers**: Two 8-bit registers (synchronous write, asynchronous read)
- **ALU**: Two adders and one multiplier with fixed operand routing
- **Data Memory**: Wave data storage with index-based addressing

## Repository Structure

```
NISC_PROCESSOR/
├── algo/                          # Algorithm files
│   ├── noisy_waveform_wave.hex   # Input wave data
│   └── prog.hex                   # Program binary
├── misc_nisc/                     # Miscellaneous files
│   ├── db/                        # Database files
│   ├── incremental_db/            # Incremental compilation
│   ├── output_files/              # Synthesis outputs
│   └── *.qpf, *.qsf, *.qws       # Quartus project files
├── sim/                           # Simulation files
│   ├── work/                      # ModelSim work library
│   └── *.mti, *.mpf, *.wlf       # Simulation outputs
├── src/                           # Source files
│   ├── alu.sv                     # Arithmetic Logic Unit
│   ├── counter.sv                 # Program Counter
│   ├── data_mem.sv                # Data Memory
│   ├── data_optimised.sv          # Optimized data path
│   ├── nisc_processor_top.sv     # Top-level module
│   ├── nisc_processor.sv          # Main processor module
│   ├── picoMIPS4test.sv          # MIPS test module
│   ├── prog_count.sv              # Program counter logic
│   ├── prog_mem.sv                # Program memory
│   └── reg_bank.sv                # Register bank
└── tb/                            # Testbench
    └── nisc_processor_tb.sv       # Processor testbench
```

## FPGA Implementation

### Target Platform
- **FPGA**: Altera Cyclone V (5CEBA4F23C7)
- **Development Tool**: Quartus Prime 24.1 Standard Lite Edition
- **Simulation**: ModelSim

### Resource Utilization
- **ALMs**: 56.5
- **Memory Bits**: 0
- **Multipliers**: 1 (9×9 DSP block)

### Pin Assignments
- **SW[7:0]**: Input index (valid range: 2-253)
- **SW[8]**: Enable signal (handshaking)
- **SW[9]**: Active-low reset (n_rst)
- **LED[7:0]**: Convolution result output

## Usage

### FPGA Operation

1. **Reset**: Toggle SW[9] to initialize the processor
2. **Set Index**: Configure SW[7:0] to desired index value (2-253)
3. **Compute**: Assert SW[8] to start computation
4. **Read Result**: Result displays on LEDs when computation completes
5. **Next Computation**: De-assert SW[8], change index, and repeat

### Simulation

The project includes a comprehensive testbench that validates all 252 valid indices using Python-generated reference data.

```bash
# Compile in ModelSim
vlog -sv src/*.sv tb/nisc_processor_tb.sv

# Run simulation
vsim work.nisc_processor_tb
run -all
```

## Algorithm

The processor implements a 1D Gaussian smoothing convolution using a 5-element kernel:

```
Kernel = [17, 29, 35, 29, 17] / 128
```

For each index `i`, the output is computed as:
```
output[i] = (17×wave[i-2] + 29×wave[i-1] + 35×wave[i] + 29×wave[i+1] + 17×wave[i+2]) / 128
```

The division by 128 is implemented through bit truncation (selecting bits [14:7] of the multiplication result).

## Design Optimizations

### Key Optimization Techniques

1. **One-Hot Encoding**: Eliminates decoder logic
2. **Combined Instructions**: `adlo` instruction reduces program size by 25%
3. **Register-Mapped I/O**: Direct LED connection to accumulate register
4. **Fixed ALU Routing**: Eliminates multiplexer overhead
5. **Direct Input Routing**: Minimizes intermediate storage

## Testing and Verification

The processor was validated through:
- **Component-level testing**: Individual module verification
- **Integration testing**: Complete system simulation
- **Reference validation**: Python model comparison for all 252 valid indices
- **Physical testing**: FPGA implementation verification

## Future Improvements

- Dual multiplier usage for parallel computation
- Parametrization for different data widths
- Power optimization for idle cycles
- Edge case handling for indices 0, 1, 254, and 255