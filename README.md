# AMBA APB v3.0 Master Bridge IP

## 📌 Overview
This repository contains a synthesizable, standard-compliant **AMBA APB (Advanced Peripheral Bus) v3.0 Master Interface** designed in Verilog. It serves as a bridge between a high-speed system processor (like RISC-V) and low-speed peripherals (UART, Timers, GPIO), handling protocol translation and wait-state management.

## ⚙️ Features
- **Protocol Compliance:** Fully compatible with AMBA 3 APB Protocol (v1.0/v2.0 supported).
- **Wait-State Support:** Handles `PREADY` signal for interfacing with slow peripherals.
- **Finite State Machine (FSM):** Implements robust 3-state logic (`IDLE`, `SETUP`, `ACCESS`).
- **CPU Flow Control:** Generates `cpu_stall` signal to synchronize fast processor cores with the bus.
- **Zero-Latency Read:** Supports combinational data passing for optimized read timing.

## 🏗️ Architecture
The core is built around a 3-state FSM that orchestrates the APB Handshake:

1.  **IDLE:** Waits for a transaction request from the CPU.
2.  **SETUP:** Asserts `PSEL` and places `PADDR` on the bus (Phase 1).
3.  **ACCESS:** Asserts `PENABLE` and waits for `PREADY` from the slave (Phase 2).

## ⏱️ Timing & Verification
The design has been verified using a self-checking SystemVerilog testbench (`apb_master_tb.sv`) covering:
- Single Write Transactions.
- Single Read Transactions.
- Slave Wait-States (Stalling the CPU when `PREADY=0`).

### Simulation Waveform
Below is the simulation result showing a **Write Transaction** followed by a **Read Transaction** with wait-states.

![APB Waveform](./docs/apb_write_read_wave.png)
*Figure 1: GTKWave simulation output demonstrating `PSEL`, `PENABLE`, and `PREADY` handshake.*

## 🚀 How to Run
To simulate this design using Icarus Verilog:

```bash
# Compile the Design and Testbench
iverilog -g2012 -o sim/apb_test rtl/apb_master.v tb/apb_master_tb.sv

# Run the Simulation
vvp sim/apb_test

# View Waveforms
gtkwave apb_master.vcd