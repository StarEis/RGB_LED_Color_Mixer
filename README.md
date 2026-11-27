# RGB LED Color Mixer

A color mixer that drives the Zybo Z7 RGB LED (LD5) with three 8-bit PWM channels. It has four modes: manual, breathing, color wheel and candle. It consists of a PWM generator, a gamma lookup table, a hue-to-RGB converter, an LFSR and the main color mixer controller. The debouncer and edge detector are reused from [LED Pattern Engine](https://github.com/StarEis/LED_Pattern_Engine).

The design was built to meet the following requirements:

|Requirement|What I Did|Status|
|---|---|:-:|
|8-bit PWM per color channel, PWM frequency between 1 kHz and 20 kHz|Wrote `pwm_gen`, an 8-bit PWM with a prescaler computed from `G_CLK_FREQ` and `G_REQ_PWM_FREQ` (10 kHz by default). One instance per color channel.|✅|
|SW1:SW0 = 00 Manual: BTN0/BTN1/BTN2 step red/green/blue up by 1/8 of full scale, wrapping to zero; BTN3 clears all three|Each button press adds 32 to its channel and wraps to zero after overflow. BTN3 clears all three channels.|✅|
|SW1:SW0 = 01 Breathing: the selected color fades in and out with a 2 s period|BTN0/BTN1/BTN2 select the color. The selected channel fades up to 255 and back down to 0 at 256 steps per second, so one full cycle takes 2 s.|✅|
|SW1:SW0 = 10 Color wheel: hue sweeps the full circle in 6 s at constant brightness|Wrote `hue_to_rgb`, which converts a 0–359 hue to RGB with integer math. The hue advances at 60 Hz, so a full circle takes 6 s.|✅|
|SW1:SW0 = 11 Candle: brightness flickers randomly (LFSR) around a warm orange|Wrote a 32-bit `lfsr`. Its output flickers the LED around a warm orange (R = 255, G = 141, B = 0).|✅|
|SW2 applies gamma correction (gamma = 2.2) through a 256-entry lookup table|Wrote `gamma_rom`, a 256-entry LUT generated with `gamma_table_gen.py`. SW2 switches the outputs to the corrected values.|✅|
|SW3 limits the maximum duty cycle to 25 %|When SW3 is on, every output channel is clamped to 64 (25 % of full scale) in all modes.|✅|
|LD0–LD3 show the brightness of the active channel as a 4-step bar graph|The four LEDs light up at 0 / 63 / 127 / 191 thresholds of the active channel. In color wheel mode they show the hue position.|✅|
|Z7-20 only: LD6 shows the complementary color of LD5|Not implemented.|➖|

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
|No flicker visible in a phone slow-motion video|See the physical test below.|✅|

**Physical Test:**


