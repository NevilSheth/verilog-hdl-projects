# Vending Machine Controller

A hardware vending machine controller implemented in Verilog HDL and deployed on an FPGA. Supports multi-item cart selection, coin insertion, balance tracking, change calculation, and dispense/reject logic — all driven by a finite state machine running on a divided clock.

---

## Features

- Accepts 5Rs and 10Rs coin inputs via debounced push buttons
- Supports 4 purchasable items priced at 5Rs, 10Rs, 15Rs, and 20Rs
- Multi-item shopping cart — select multiple items before checkout
- Real-time balance display on 7-segment displays (ones and tens digit)
- Change calculation and display after successful transaction
- Item quantity tracking displayed on 7-segment
- LED-based dispense indication — only selected items light up
- Reject LED with timed pulse on insufficient balance
- Edge-detected inputs — no unintended repeated triggering from held buttons
- Clock divider: 50MHz FPGA clock divided down to 10Hz for stable input sampling

---

## Module Overview

```
vendingmachine
├── Clock Divider         → 50MHz to 10Hz
├── Edge Detectors        → Prevents repeated triggering on held buttons
├── Balance Accumulator   → Tracks inserted coins
├── Cart Logic            → Accumulates item cost, quantity, and memory
├── Checkout FSM          → Validates balance, dispenses or rejects
└── 7-Segment Decoder     → Displays balance, change, and quantity
```

---

## Port Description

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk_50M` | Input | 1 | 50MHz FPGA clock |
| `btn_n[0]` | Input | 1 | Active-low reset |
| `btn_n[1]` | Input | 1 | Insert 5Rs coin |
| `btn_n[2]` | Input | 1 | Insert 10Rs coin |
| `btn_buy_n` | Input | 1 | Active-low buy/confirm button |
| `sw_item[0]` | Input | 1 | Select 5Rs item |
| `sw_item[1]` | Input | 1 | Select 10Rs item |
| `sw_item[2]` | Input | 1 | Select 15Rs item |
| `sw_item[3]` | Input | 1 | Select 20Rs item |
| `led_dispense` | Output | 4 | LEDs indicate which items dispensed |
| `led_reject` | Output | 1 | Pulses high on insufficient balance |
| `display_balance_u/t` | Output | 7 | 7-seg: current balance (ones/tens) |
| `display_change_u/t` | Output | 7 | 7-seg: change returned (ones/tens) |
| `display_quantity_u/t` | Output | 7 | 7-seg: items in cart (ones/tens) |

---

## How It Works

**1. Insert Coins**
Press `btn_n[1]` to insert 5Rs or `btn_n[2]` to insert 10Rs. Each press adds to the current balance. Edge detection ensures one press = one addition regardless of how long the button is held.

**2. Select Items**
Toggle switches `sw_item[0:3]` to add items to the cart. Each selection adds to the total cart cost and increments the quantity counter. The cart remembers which items were selected using a 4-bit register.

**3. Press Buy**
Press `btn_buy_n` to checkout.
- If cart is empty → nothing happens
- If balance < cart total → `led_reject` pulses for 0.5 seconds
- If balance ≥ cart total → selected items dispensed via `led_dispense`, change is calculated and displayed, cart is cleared

---

## Simulation Results

The design was verified using a self-checking testbench in ModelSim. Five test cases were simulated:

| Test | Scenario | Expected | Result |
|---|---|---|---|
| 1 | Insert 10Rs, buy 10Rs item | Dispense item 2, change = 0 | ✅ Pass |
| 2 | Insert 20Rs, buy 5Rs item | Dispense item 1, change = 15Rs | ✅ Pass |
| 3 | Insert 5Rs, try 15Rs item | Reject LED ON | ✅ Pass |
| 4 | Insert 25Rs, buy 5Rs + 10Rs | Dispense items 1 & 2 | ✅ Pass |
| 5 | Buy with empty cart | No action | ✅ Pass |

![Simulation Waveform](waveform.png)

---

## Tools Used

- **Quartus II 13.0** — Synthesis and FPGA implementation
- **ModelSim Altera Starter Edition** — RTL simulation and verification
- **DE2 FPGA Board** — Target hardware (Cyclone II EP2C35F672C6)

---

## Files

| File | Description |
|---|---|
| `vending_machine.v` | RTL design — top level module |
| `vending_machine_tb.v` | Self-checking testbench — 5 test cases |
| `waveform.png` | ModelSim simulation waveform |
| `rtl_schematic.png` | RTL schematic from Quartus |

---

## Author

**Nevil Sheth** — B.Tech ECE, Institute of Technology Nirma University  
[LinkedIn](https://www.linkedin.com/in/nevil-sheth-577382326/)
