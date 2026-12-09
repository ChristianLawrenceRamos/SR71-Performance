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

## MATLAB implementation

Christian Lawrence Ramos wrote the MATLAB model in `SR71_Performance_Analysis.m`, generated the station and Mach-sweep results, and wrote the performance analysis around those runs. The public script is the implementation used for the AE 167 results: calorically perfect air, a turbojet with optional afterburner, and a smooth ramjet-like boost after Mach 2.2.

That boost is a sensitivity comparison. It does not model the J58 inlet spike, shock train, bypass mass flow, or nozzle schedule. The plotted J58-like inlet recovery drop after Mach 2.2 is also a comparison curve. The cycle itself keeps diffuser recovery at `pi_d = 1.00`.

At the report baseline, Mach 3.3, 216.65 K, 2500 Pa, compressor pressure ratio 4, turbine inlet 1600 K, and afterburner exit 2200 K, the afterburning cycle prints:

- Fuel-air ratio `f = 0.01401`, afterburner `f_AB = 0.02324`, total `f = 0.03724`
- Freestream velocity 973.64 m/s and nozzle exit velocity 1734.65 m/s
- Specific thrust 825.61 N/(kg/s) and TSFC `4.51078334e-05` kg/(N·s)
- Best boosted performance index, specific thrust divided by TSFC, near Mach 3.13

Afterburning thrust is higher than dry thrust across the sweep. Afterburning TSFC is also higher because of the extra fuel burned after the turbine. Above Mach 2.2 the boosted curves separate from the baseline curves.

## Report authors

AE 167 Group 20 report, *Performance Analysis of the SR-71/J58 Engine Using a Simplified Turbojet-Afterburner Model*, San José State University:

| Author | Role recorded in the report |
| --- | --- |
| Asher Audronis | Team outreach, written cycle equations from class work and the NASA J58 technical report, and project-direction input |
| Marco Ramirez | SR-71 and J58 literature research used by the team |
| Wyatt Hagerman | Abstract, interpretation of the results for readers outside the model, and report revisions |
| Christian Lawrence Ramos | Proposal objectives, the MATLAB model and figures, and the performance analysis, including the limit that the boosted model is a sensitivity study |

The team report is not in this repository. It stays local until the files cleared for publication are confirmed.

## Dry versus afterburning

These two plots are the script's Figure 12 and Figure 13. They are the same comparison as Figures 12 and 13 in the AE 167 report. Dashed lines are the baseline model. Solid lines apply the ramjet-like boost after Mach 2.2. Airflow used to convert specific thrust to thrust is 150 kg/s.

![Thrust: dry versus afterburning](figures/thrust_dry_vs_afterburning.png)

![TSFC: dry versus afterburning](figures/tsfc_dry_vs_afterburning.png)

## File

| File | Description |
|------|-------------|
| `SR71_Performance_Analysis.m` | Single-file analysis script with plots and performance outputs |
| `figures/thrust_dry_vs_afterburning.png` | Dry versus afterburning thrust |
| `figures/tsfc_dry_vs_afterburning.png` | Dry versus afterburning TSFC |

## Requirements

- MATLAB (R2020b or newer recommended). Checked with MATLAB R2026a.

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
