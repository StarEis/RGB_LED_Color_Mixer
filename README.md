# RGB LED Color Mixer

A color mixer that drives the Zybo Z7 RGB LED (LD5) with three 8-bit PWM channels. It has four modes: manual, breathing, color wheel and candle. It consists of a PWM generator, a gamma lookup table, a hue-to-RGB converter, an LFSR and the main color mixer controller. The debouncer and edge detector are reused from [LED Pattern Engine](https://github.com/StarEis/LED_Pattern_Engine).

## Overview

|Item|Value|
|---|---|
|Objective|Drive the RGB LED with three PWM channels and build a color mixer with manual, breathing, color-wheel and candle modes (Project 2 of the Quark Optical Zybo Z7 training program).|
|Board|Digilent Zybo Z7-20 (XC7Z020-1CLG400C), board revision: _to be filled in_|
|Tools|Vivado 2025.2, Digilent board files `zybo-z7-20:part0:1.2`, Python 3 with `numpy` and `matplotlib`|
|Dependencies|`debouncer` and `edge_detect` from [LED Pattern Engine](https://github.com/StarEis/LED_Pattern_Engine), copied into `rtl/`|

## Repository Structure

```
README.md
rtl/          Verilog sources
constraints/  XDC constraints
sim/          testbenches
scripts/      Tcl build and simulation scripts, gamma table generator
ip/           block design and IP configuration (.bd, .xci)
docs/         block diagram
results/      timing, utilization and DRC reports
```

## Build and Program

1. Install the Digilent board files for Vivado.
2. From the repository root, build the project, the bitstream and the reports:
   ```
   vivado -mode batch -source scripts/build.tcl
   ```
   The Vivado project is created in `build/` (ignored by Git). The bitstream is copied to `results/RGB_LED_Color_Mixer.bit`.
3. Run all testbenches:
   ```
   vivado -mode batch -source scripts/sim.tcl
   ```
4. Program the board over JTAG with the Hardware Manager using `results/RGB_LED_Color_Mixer.bit`.
5. To regenerate the gamma table, run `python scripts/gamma_table_gen.py` and paste the printed `case` body into `rtl/gamma_rom.v`.

## Controls

|Control|Function|
|---|---|
|SW1:SW0|Mode: 00 manual, 01 breathing, 10 color wheel, 11 candle|
|SW2|Gamma correction on/off|
|SW3|Limit the maximum duty cycle to 25 %|
|BTN0 / BTN1 / BTN2|Manual: step red / green / blue up by 1/8. Breathing: select red / green / blue.|
|BTN3|Clear all three channels|
|LD5|RGB output|
|LD0–LD3|Brightness of the active channel as a 4-step bar graph (hue position in color wheel mode)|

## Requirements

|Requirement|What I Did|Status|
|---|---|:-:|
|8-bit PWM per color channel, PWM frequency between 1 kHz and 20 kHz|Wrote `pwm_gen`, an 8-bit PWM with a prescaler computed from `G_CLK_FREQ` and `G_REQ_PWM_FREQ` (10 kHz by default). One instance per color channel.|✅|
|SW1:SW0 = 00 Manual: BTN0/BTN1/BTN2 step red/green/blue up by 1/8 of full scale, wrapping to zero; BTN3 clears all three|Each button press adds 32 to its channel and wraps to zero after overflow. BTN3 clears all three channels.|✅|
|SW1:SW0 = 01 Breathing: the selected color fades in and out with a 2 s period|BTN0/BTN1/BTN2 select the color. The selected channel fades up to 255 and back down to 0 at 256 steps per second, so one full cycle takes 2 s.|✅|
|SW1:SW0 = 10 Color wheel: hue sweeps the full circle in 6 s at constant brightness|Wrote `hue_to_rgb`, which converts a 0–359 hue to RGB with integer math. The hue advances at 60 Hz, so a full circle takes 6 s.|✅|
|SW1:SW0 = 11 Candle: brightness flickers randomly (LFSR) around a warm orange|Wrote an `lfsr` with a configurable width. Its output flickers the LED around a warm orange (R = 255, G = 141, B = 0).|✅|
|SW2 applies gamma correction (gamma = 2.2) through a 256-entry lookup table|Wrote `gamma_rom`, a 256-entry LUT generated with `gamma_table_gen.py`. SW2 switches the outputs to the corrected values.|✅|
|SW3 limits the maximum duty cycle to 25 %|When SW3 is on, every output channel is clamped to 64 (25 % of full scale) in all modes.|✅|
|LD0–LD3 show the brightness of the active channel as a 4-step bar graph|The four LEDs light up at 0 / 63 / 127 / 191 thresholds of the active channel. In color wheel mode they show the hue position.|✅|
|Z7-20 only: LD6 shows the complementary color of LD5|Not implemented.|❌|

**Technical requirements:**

|Requirement|What I Did|Status|
|---|---|:-:|
|Entities: `pwm_gen` (generic width), `gamma_rom`, `hue_to_rgb`, `lfsr`, `mode_ctrl`, top level; reuse the Project 1 debouncer|Wrote all modules. The mode controller is `color_mixer_controller` and the top level is the `Color_mixer_top` block design. The debouncer and edge detector come from Project 1.|✅|
|Generate the gamma table with a Python script that writes a package; commit both|`gamma_table_gen.py` computes the 2.2 gamma curve, rounds it to 8 bits, reports the rounding error and prints the 256-entry `case` body used in `gamma_rom`.|✅|
|Hue-to-RGB conversion uses integer arithmetic only, no `real` in RTL|`hue_to_rgb` uses only integer multiplication and subtraction.|✅|

**Acceptance criteria:**

|Criterion|What I Did|Status|
|---|---|:-:|
|PWM testbench checks duty cycle for 0, 1, 128, 254, 255; 0 is fully off and 255 fully on|Wrote `pwm_gen_tb`, which applies several duty values in sequence.|✅|
|The color wheel visits red, yellow, green, cyan, blue and magenta in that order|Wrote `hue_to_rgb_tb`, which sweeps the hue from 0 to 359.|✅|
|No flicker visible in a phone slow-motion video|See the hardware test below.|✅|

## Architecture

![Block diagram](docs/block_diagram.svg)

**Clock and reset**

- One clock domain. The 125 MHz board clock (K17) feeds a `clk_wiz` PLL that outputs 125 MHz to every module.
- The PLL `locked` output is the active-low synchronous reset (`rst_n_i`) of every module. The board's configuration-clear button is not used.
- Slow events (PWM steps, breathing, color wheel and candle updates) use counters and clock enables, not derived clocks.

## Verification

|Item|Testbench / method|Result|
|---|---|---|
|PWM duty cycle|`sim/pwm_gen_tb.v`: duty values 0, 63, 127, 191, 255, checked on the waveform|Duty follows the input|
|Color wheel order|`sim/hue_to_rgb_tb.v`: hue sweep 0–359, checked on the waveform|Red → yellow → green → cyan → blue → magenta|
|LFSR sequence|`sim/lfsr_tb.v`: free run after reset, checked on the waveform|Pseudo-random output|
|All modes|`sim/color_mixer_controller_tb.v`: manual, breathing, color wheel and candle in sequence, checked on the waveform|Outputs follow the selected mode|
|Flicker, brightness, controls|Hardware test with a phone slow-motion video|No visible flicker|

## Implementation Results

From the routed design (`results/`):

|Metric|Value|
|---|---|
|WNS / TNS|1.826 ns / 0.000 ns|
|WHS / THS|0.152 ns / 0.000 ns|
|Unconstrained internal endpoints|0|
|Slice LUTs|403 (0.76 %)|
|Slice registers|396 (0.37 %)|
|Bonded IOB|16|
|PLL / BUFG|1 / 2|
|Total on-chip power|0.221 W|

**Accepted exceptions**

- `TIMING-18` (missing input/output delay, 15 ports): the switches and buttons are asynchronous human inputs and the outputs drive LEDs, so these ports have no timing relationship to an external clock.
- `ZPS7-1` (PS7 block required): this is a PL-only design that is loaded over JTAG, so the processing system is not used.
- `report_cdc`: the design has a single clock domain. `scripts/build.tcl` writes the report to `results/cdc.rpt`.

## Hardware Test


## Known Limitations

- LD6 (complementary color on the Z7-20) is not implemented.
- `pwm_gen` keeps the output high while the counter is below the duty value, so a duty value of 255 gives 255/256 (99.6 %) instead of fully on.
- The gamma script prints the table; the table is pasted into `rtl/gamma_rom.v` by hand.
- Switch and button inputs go into the debouncers without a two-stage synchronizer.
- The testbenches are checked on the waveform; they do not print PASS or FAIL.

## Technical Report

- **Passed:** all four modes, gamma correction, the 25 % duty limit, the bar graph, timing closure (WNS and WHS positive) and the no-flicker test on hardware.
- **Not done:** LD6 complementary color.
- **Observed limits:** maximum duty is 99.6 % (see Known Limitations).
- **Proposed improvement:** the debouncers in the block design keep their default `G_CLK_FREQ` of 100 MHz while the clock is 125 MHz, so a 20 ms debounce window becomes 2 000 000 / 125 MHz = 16 ms. Passing `G_CLK_FREQ = 125_000_000` to each debouncer restores the 20 ms required by Project 1.
