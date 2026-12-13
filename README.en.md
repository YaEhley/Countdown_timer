# Verilog Countdown Timer

[Українська](README.md) · English

A 4-bit timer accepts a value from 0 to 15 and generates a one-cycle `done` pulse after the requested number of clock periods. The project demonstrates a synchronous counter, a finite-state machine, and a self-checking testbench.

## Run the simulation

Install Icarus Verilog. In VS Code, open the `countdown_timer` folder, choose **Terminal → New Terminal**, and run the following commands in PowerShell from the project root:

```powershell
New-Item -ItemType Directory -Force build
iverilog -g2012 -s countdown_timer_tb -o build/timer.vvp rtl/countdown_timer.v tb/countdown_timer_tb.sv
vvp build/timer.vvp
```

If PowerShell cannot find `iverilog` and MSYS2 is installed in `C:\msys64`, add the tools to the current terminal's path:

```powershell
$env:Path = 'C:\msys64\ucrt64\bin;' + $env:Path
```

## Project structure

| File | Purpose |
|---|---|
| [rtl/countdown_timer.v](rtl/countdown_timer.v) | Verilog RTL for the countdown register and state machine. |
| [tb/countdown_timer_tb.sv](tb/countdown_timer_tb.sv) | Self-checking SystemVerilog testbench. |
| [README.md](README.md) | Ukrainian documentation. |

## Timer behavior

In `IDLE`, the timer accepts `start` on a rising edge of `clk` and latches `ticks`. For a positive value, it enters `COUNT` (`busy=1`). When the count reaches zero, it enters `DONE` (`done=1`) for one cycle. With `ticks=0`, it enters `DONE` on the launch edge. The timer ignores `start` in `COUNT` and `DONE`. The synchronous `reset` takes priority over `start` and returns the timer to `IDLE`.

| Rising edge for `ticks=3` | `remaining` | `busy` | `done` |
|---|---:|---:|---:|
| 0 (launch) | 3 | 1 | 0 |
| 1 | 2 | 1 | 0 |
| 2 | 1 | 1 | 0 |
| 3 | 0 | 0 | 1 |
| 4 | 0 | 0 | 0 |

## Verification

The simulation passed with Icarus Verilog 13.0. The testbench checks `busy` and `done` for all 16 values of `ticks`, synchronous reset, restart, and ignored start requests in `COUNT` and `DONE`. A successful run prints:

```text
PASS: all 16 countdown values, reset, restart, and overlapping start
```

Open `build/timer.vcd` in GTKWave to inspect the waveform. The first countdown after reset matches the table. Add `clk`, `reset`, `start`, `ticks`, `busy`, `done`, and the internal signal `dut.remaining`. Verification was performed in RTL simulation.
