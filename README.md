# Photona

Photona is a local CLI for household lighting triage. It turns a simple room/task complaint into a photometry-inspired pathway card: task illuminance fit, glare/reflection/shadow risks, luminance contrast guidance, color/flicker suspicion notes, and a safe reversible intervention ladder.

This implementation follows the Nim CLI tournament slot and uses only Nim standard library modules.

## What it does

Photona is not a smart-bulb scheduler, medical eye-strain app, building-code checker, electrical repair guide, or circadian-health optimizer. It is a practical rule engine for common home lighting comfort questions:

- Is the task plane probably too dim for reading, cooking, labels, sewing, or repairs?
- Is the real problem glare, glossy reflection, or a hand/body/cabinet shadow?
- Is a screen/window/dark-room brightness mismatch causing fatigue?
- Does a color-critical task need higher color rendering rather than just a warmer/cooler bulb?
- Could LED dimming/flicker or evening glare be worth a reversible test?
- What low-cost, renter-safe changes should be tried before buying brighter bulbs?

## Build

```bash
nimble build
```

The recipe build creates:

```text
bin/photona
```

## Usage

```bash
./bin/photona --help
./bin/photona sample
./bin/photona demo
./bin/photona analyze my-room.txt
```

### Sample input format

Photona accepts a simple local line-based file. Use `key: value` or `key=value`. Unknown keys are ignored.

```text
room: kitchen counter
task: cooking knife prep and reading labels
complaint: shadowy, harsh under cabinet, hard-to-read labels
time: evening
lux: 180
age_group: older adult
lamp_position: overhead behind body
exposed_bulb: no
lamp_aimed_at_eyes: no
bright_window: no
glossy_surface: yes
shadow: yes
screen: no
led_dimmer: yes
flicker_symptoms: no
color_critical: yes
high_cri: no
electrical_hazard: no
persistent_pain: no
rental: yes
```

Generate that template with:

```bash
./bin/photona sample > kitchen.txt
./bin/photona analyze kitchen.txt
```

## CLI commands

- `photona --help` — show command help and supported fields.
- `photona sample` — print an editable case file.
- `photona demo` — run the built-in example and print a full report.
- `photona analyze <file>` — analyze a local case file.

## Report sections

A report includes:

1. Lighting pathway card with primary failure mode and confidence.
2. Four instrument readings:
   - Illuminance / task-fit
   - Glare / reflection / shadow geometry
   - Luminance contrast / screen-window balance
   - Color trust / flicker suspicion / evening constraint
3. ASCII glare/reflection sketch.
4. Safe reversible intervention ladder.
5. Safety guardrails.

## Tests

```bash
nimble test
```

The test suite covers parser behavior, all four core instruments, report rendering, intervention generation, and safety escalation.

## Safety notes

Photona offers conservative household lighting ergonomics guidance only. Stop using suspect electrical equipment and call a qualified person for burning smells, buzzing, damaged fixtures, hot plugs, overloaded cords, or unsafe wiring/ladder situations. Persistent eye pain, vision changes, severe headaches, or migraine concerns should be discussed with a clinician or eye-care professional. Phone lux readings are rough evidence and can vary by sensor, angle, and calibration.
