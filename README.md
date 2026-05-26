# SR-71 Performance Analysis

MATLAB propulsion performance model for **AE167 Final Project**: simplified SR-71 / Pratt & Whitney J58 turbojet with afterburner.

## Overview

This script models a simplified SR-71/J58 propulsion system and computes:

- Station temperatures and pressures
- Ram compression ratios and inlet pressure recovery
- Fuel-air ratio, specific thrust, and TSFC
- Mach sweep performance (dry vs afterburning)
- Compressor pressure ratio sensitivity
- Estimated best operating Mach number

## File

| File | Description |
|------|-------------|
| `SR71_Performance_Analysis.m` | Single-file analysis script with plots and performance outputs |

## Requirements

- MATLAB (R2020b or newer recommended)

## How to Run

1. Open MATLAB.
2. Navigate to this repository:
   ```matlab
   cd('path/to/SR71-Performance')
   ```
3. Run:
   ```matlab
   SR71_Performance_Analysis
   ```

## Notes

- All units are SI.
- Air is modeled as a calorically perfect gas.
- Real J58 inlet spike, shock train, bypass system, and nozzle scheduling are simplified.
- Ramjet-like boost after M₀ = 2.2 is a sensitivity comparison, not a fully validated inlet/bypass model.

## Author

Christian Lawrence Ramos
