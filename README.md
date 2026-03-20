# 16-bit ASCII Calculator in Verilog

## Overview
A hardware-level 16-bit calculator designed in Verilog. The system processes 8-bit ASCII character inputs directly and performs arithmetic operations (+, -, *) with built-in hardware error handling.

## System Architecture
The design separates control logic from data processing:
* **calc_top.v:** Top-level module routing signals between the control and execution units.
* **calc_fsm.v (Finite State Machine):** Manages the calculation states (Wait for Num1 -> Wait for Op -> Wait for Num2 -> Wait for Enter -> Done/Error).
* **calc_datapath.v:** Handles ASCII-to-integer conversion, operand storage, and interfacing with the ALU.
* **alu.v (Arithmetic Logic Unit):** Executes calculations and generates hardware flags (`negative_flag` for results < 0, `error_flag` for multiplication overflow).

### Block Diagram
![System Architecture](docs/diagram.jpg)

## Verification
The system was verified using a self-checking testbench (`tb_Top.v`). The testbench simulates keypresses and automatically compares the ALU outputs and flags against expected results.

### Testbench Console Output
The testbench logs `[PASS]` or `[FAIL]` results directly to the console, validating accurate logic and state transitions:

![Testbench Output](docs/test_results.png)

### Simulation Waveform
The following waveform demonstrates successful state transitions, arithmetic operations, and flag assertions (negative result and overflow error):

![Simulation Waveform](docs/waveform.png)