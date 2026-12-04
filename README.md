# FPGA Smart Parking Management System

A parking controller written in Verilog for a Xilinx Spartan-3E FPGA. It combines a **9-state finite state machine** (FSM) for gate, light and slot control with a **UART (RS-232) receiver** that reads a 40-bit RFID frame and decides whether to admit a vehicle.

> **Published:** W. Umar, F. Alam, and S. M. U. A. Shah, "Optimized Design of a Parking Management System Using FPGA," *2014 International Conference on Open Source Systems and Technologies (ICOSST)*, Lahore, Pakistan, pp. 192–196, IEEE. [DOI: 10.1109/ICOSST.2014.7029343](https://doi.org/10.1109/ICOSST.2014.7029343)

---

## System overview

![System flowchart](docs/system_flowchart.png)

| Block | Function |
|---|---|
| **UART receiver** | 4-state FSM (ready → start bit → data bits → stop bit). It samples `RS232_DCE_RXD` at 19,200 baud from a 50 MHz clock (2,604 clocks per bit) and shifts in a 40-bit RFID frame. |
| **Parking control FSM** | States S0–S8. It checks the RFID code, checks free slots using IR sensors `ir1–ir3`, drives the traffic lights and runs the gate motor clockwise or counter-clockwise using limit switches. |
| **I/O** | 4 IR sensors, 2 switches, 4 lights, 3 slot indicators and 2 motor-direction outputs (active-low). |

## FSM design

![FSM state diagram](docs/fsm_state_diagram.png)

| State | Meaning | Output |
|---|---|---|
| S0 | Idle, waiting for a vehicle (`ir0`) | all off |
| S1 | Vehicle present, waiting for an RFID frame | orange on |
| S2 | Unknown ID, access denied | red on |
| S3 | Valid ID, check for free slots | green if space |
| S4 | Lot full | yellow on, show slot status |
| S5 | Space available | green on, show slot status |
| S6 | Opening the gate | `motor_cw` on |
| S7 | Gate open, vehicle passing | motor off |
| S8 | Closing the gate | `motor_ccw` on |

## Simulation

The testbench sends a complete 40-bit RFID frame bit by bit over the UART line, at the real baud timing. The receiver collects `receive_data = 93872914`, which the FSM treats as an **unknown ID**. The FSM goes S1 → S2 (red light), and returns to idle (S0) when the vehicle leaves.

![Simulation waveform](docs/simulation_waveform.png)

### Run it yourself

The simulation uses the free [Icarus Verilog](https://steveicarus.github.io/iverilog/) simulator. It was originally verified in Xilinx ISim.

```bash
cd sim
iverilog -g2005 -o sim.out ../src/smart_parking_top.v tb_smart_parking.v
vvp sim.out          # prints: Final state=S0  receive_data=93872914
gtkwave tb_smart_parking.vcd   # optional: view the waveform
```

## Hardware

- **Board:** Xilinx Spartan-3E, 50 MHz oscillator
- **Tools:** Xilinx ISE, ISim
- **Peripherals:** RFID reader with RF transmitter/receiver link to the RS-232 port, IR obstacle sensors, DC gate motor with limit switch

<!-- TODO (Wajeeha): add a photo of the working board here: ![Hardware](docs/hardware_photo.jpg) -->
<!-- TODO (Wajeeha): add the ISE synthesis summary (slices, LUTs, flip-flops, max frequency) as a table here -->

## Repository structure

```
src/smart_parking_top.v   top-level design (UART receiver + parking FSM)
sim/tb_smart_parking.v    testbench (RFID frame over UART, sensor sequence)
docs/                     FSM diagram, flowchart, simulation waveform
```

## Known limitations and planned improvements

When I reviewed this 2014 design again, I found several things to improve:

1. **Slot counting:** `space = ir1 + ir2 + ir3` is assigned to a 1-bit wire, so only the lowest bit of the sum is kept. A 2-bit wire, or `&{ir1, ir2, ir3}` to mean "lot full", would make the check correct.
2. **Latches:** the output `always @(state)` block does not assign every output in every state (for example S2 and S6–S8). Synthesis therefore infers latches. Assigning default values at the top of the block would remove them.
3. **Hard-coded IDs:** valid RFID codes are fixed constants. A small register file or BRAM lookup table would allow updating cards.
4. **Unused input:** the `id` port is declared but not used.

## Future direction

This project is where my interest in **event-driven hardware** began: the FSM reacts to sensor events rather than running a fixed program. I am now applying the same ideas to **neuromorphic hardware**, such as spiking neurons on FPGAs. See [Energy-efficient-fpga-snn](https://github.com/UMARWAJEEHA/Energy-efficient-fpga-snn) and [Neuromorphic-notes](https://github.com/UMARWAJEEHA/Neuromorphic-notes).

## Author

**Wajeeha Umar**, Master of Engineering in Microsystem Design
FPGA digital design · FSM modeling · neuromorphic hardware
[GitHub](https://github.com/UMARWAJEEHA)
