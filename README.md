# SDRAM Controller in SystemVerilog

A fully functional **SDRAM Controller** designed in **SystemVerilog** supporting SDRAM initialization, read, write, precharge, auto-refresh, and CAS latency handling. The controller is verified using a custom **behavioral SDRAM model** and a **self-checking testbench** in **Xilinx Vivado Simulator**.

---

## Project Overview

This project implements a synchronous SDRAM controller that follows the standard SDRAM protocol. The controller performs:

- SDRAM Power-Up Initialization
- Mode Register Configuration
- Auto Refresh Operations
- Row Activation (ACTIVE)
- Read Transactions
- Write Transactions
- Precharge Operations
- CAS Latency Handling
- Self-checking Verification

---

# Features

- ✅ SDRAM Power-Up Initialization
- ✅ Mode Register Programming
- ✅ Auto Refresh Controller
- ✅ Row Activation (ACTIVE)
- ✅ Read Operation
- ✅ Write Operation
- ✅ CAS Latency Handling
- ✅ Precharge Operation
- ✅ Behavioral SDRAM Model
- ✅ Self-checking Testbench
- ✅ Successfully Verified in Vivado

---

# Directory Structure

```
SDRAM_Controller/
│
├── rtl/
│   ├── sdram_top.sv
│   ├── init_fsm.sv
│   ├── command_fsm.sv
│   ├── refresh_controller.sv
│   └── sdram_pkg.sv
│
├── tb/
│   ├── tb_top.sv
│   └── sdram_model.sv
│
├── waveforms/
│   ├── initialization.png
│   ├── write_transaction.png
│   ├── read_transaction.png
│   └── console_output.png
│
└── README.md
```

---

# Controller Architecture

The controller consists of four primary modules:

- **Initialization FSM**
  - Executes the SDRAM initialization sequence.
  - Issues PRECHARGE, AUTO REFRESH, and LOAD MODE commands.

- **Command FSM**
  - Handles user read/write requests.
  - Generates SDRAM commands.
  - Controls SDRAM timing constraints.

- **Refresh Controller**
  - Periodically requests SDRAM refresh.
  - Prevents data loss due to charge leakage.

- **Behavioral SDRAM Model**
  - Simulates SDRAM behavior.
  - Stores written data.
  - Returns read data after CAS latency.

---

# SDRAM Initialization Sequence

```
Power-Up Delay
      │
      ▼
PRECHARGE ALL
      │
      ▼
AUTO REFRESH #1
      │
      ▼
AUTO REFRESH #2
      │
      ▼
LOAD MODE REGISTER
      │
      ▼
Initialization Complete
```

## Initialization Waveform

<p align="center">
<img src="waveform/Initialization.png" width="900">
</p>

---

# Write Transaction

The controller performs the following sequence during a write request:

```
IDLE
 │
 ▼
ACTIVE
 │
 ▼
WAIT tRCD
 │
 ▼
WRITE
 │
 ▼
WAIT tWR
 │
 ▼
PRECHARGE
 │
 ▼
DONE
```

## Write Waveform

<p align="center">
<img src="waveform/Write_transaction.png" width="900">
</p>

---

# Read Transaction

The controller performs the following sequence during a read request:

```
IDLE
 │
 ▼
ACTIVE
 │
 ▼
WAIT tRCD
 │
 ▼
READ
 │
 ▼
WAIT CAS LATENCY
 │
 ▼
CAPTURE DATA
 │
 ▼
PRECHARGE
 │
 ▼
DONE
```

## Read Waveform

<p align="center">
<img src="waveform/Read_transaction.png" width="900">
</p>

---

# Simulation Console Output

The self-checking testbench successfully verifies SDRAM initialization, write, and read operations.

<p align="center">
<img src="waveform/Console_output.png" width="900">
</p>

### Simulation Result

```
Initialization Complete

ACTIVE  Row=5 Bank=0
WRITE   Row=5 Col=20 Data=ABCD

ACTIVE  Row=5 Bank=0
READ    Row=5 Col=20 Data=ABCD
CAPTURE dq_in=ABCD

Expected = ABCD
Received = ABCD

******** PASS ********
```

---

# Timing Parameters

| Parameter | Description |
|-----------|-------------|
| tRCD | ACTIVE to READ/WRITE Delay |
| tRP | Row Precharge Time |
| tRFC | Refresh Cycle Time |
| tWR | Write Recovery Time |
| CAS Latency | Read Latency |
| tMRD | Mode Register Delay |

---

# Verification Flow

1. Apply Reset
2. Perform SDRAM Initialization
3. Issue Write Request
4. Store Data in SDRAM Model
5. Issue Read Request
6. Capture Read Data
7. Compare Expected and Received Data
8. Display PASS/FAIL

---

# Tools Used

- **Language:** SystemVerilog
- **Simulator:** Xilinx Vivado Simulator (XSim)
- **IDE:** Xilinx Vivado 2026.1

---

# Future Improvements

- Burst Read Support
- Burst Write Support
- Multi-bank Scheduling
- Parameterized SDRAM Timing
- UVM-Based Verification Environment
- Functional Coverage
- SystemVerilog Assertions (SVA)

---

# Author

**Adarsh Ruppa**

B.Tech, Electronics and Communication Engineering  
National Institute of Technology (NIT) Patna
