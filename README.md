# UAV Control Engineering — Volume 2

A hands-on MATLAB/Simulink learning log for UAV vertical dynamics and control. This repository is organized by **experiments actually performed**, not by the full companion's future-day syllabus.

**Current milestone: Day 09 — MATLAB drag sensitivity study completed and numerically checked.** Day 08 ideal-plant verification is also complete. The Day 08 and Day 09 Simulink models were **manually built and verified by the learner**, as reported directly by the learner. Detailed Simulink numerical logs and tolerances have not been supplied for independent inspection.

[Volume 1 repository](https://github.com/iamnikhil70/uav-control-engineering-vol1) · [Day 08 notes](UAV_Control_Engineering_Volume_2/docs/day08_lab_notes.md) · [Day 09 notes](UAV_Control_Engineering_Volume_2/docs/day09_lab_notes.md) · [Engineering notebook](UAV_Control_Engineering_Volume_2/docs/engineering_notebook.md)

## Progress

| Lab | Topic | Evidence | Status |
| --- | --- | --- | --- |
| Day 08 | Ideal vertical motion, \(m\ddot z=u\) | MATLAB source, 601-row CSV, altitude figure, four residuals | **MATLAB verified** |
| Day 09 | Linear velocity-dependent drag, \(m\ddot z+k_d\dot z=u\) | MATLAB source, four 601-row CSVs, velocity and altitude figures | **MATLAB verified** |
| Day 08–09 Simulink | Learner-built, learner-verified models | `day08_baseline.slx` and `day09_drag.slx` | **Completed and verified by learner's report; independent numerical evidence not recorded** |
| Day 10–14 | Motor lag, saturation, feedback, PID, integration | No completed experimental records here | **Not completed** |

## Plant and input convention

- Upward-positive vertical coordinate \(z\); speed \(v=\dot z\).
- Illustrative mass \(m=2\,\mathrm{kg}\), gravity \(g=9.81\,\mathrm{m/s^2}\).
- Hover thrust \(T_0=mg=19.62\,\mathrm N\).
- Input \(u=T-T_0\) is **incremental thrust**, not total thrust.
- Step input: \(u=+0.4\,\mathrm N\) at \(t=1\,\mathrm s\), with simulation ending at \(6\,\mathrm s\).
- Day 08 ignores drag; Day 09 assumes the illustrative effective law \(F_d=-k_dv\), with zero motor lag, no feedback control, and no thrust clipping.

These are simplified simulations, **not a validated flight model**.

## Day 08 — Ideal plant

\[
m\ddot z=u,\qquad G_z(s)=\frac{1}{ms^2}.
\]

After 5 seconds of +0.4 N incremental thrust, the recorded final altitude is approximately **2.5000 m** and final velocity **1.0000 m/s**. Reported MATLAB comparison residuals were below \(1.2\times10^{-14}\). See [Day 08 lab notes](UAV_Control_Engineering_Volume_2/docs/day08_lab_notes.md) and the [CSV](UAV_Control_Engineering_Volume_2/results/student/day08.csv) / [plot](UAV_Control_Engineering_Volume_2/figures/student/day08.png).

## Day 09 — Aerodynamic damping

\[
m\ddot z+k_d\dot z=u,\qquad
G_v(s)=\frac{1}{ms+k_d},\qquad
G_z(s)=\frac{1}{s(ms+k_d)}.
\]

The script compares \(k_d=0,0.4,0.8,1.6\) N·s/m. At \(t=6\) s:

| \(k_d\) (N·s/m) | Time constant \(m/k_d\) (s) | Terminal speed \(u/k_d\) (m/s) | Recorded speed (m/s) | Recorded altitude (m) |
| ---: | ---: | ---: | ---: | ---: |
| 0 | — | No finite terminal speed | 1.000000 | 2.500000 |
| 0.4 | 5.00 | 1.000 | 0.632121 | 1.839397 |
| 0.8 | 2.50 | 0.500 | 0.432332 | 1.419169 |
| 1.6 | 1.25 | 0.250 | 0.245421 | 0.943224 |

All four exported trajectories independently matched the analytical velocity and altitude response to better than \(10^{-7}\) in their respective units. These residuals were recalculated from the committed CSV files; see [Day 09 notes](UAV_Control_Engineering_Volume_2/docs/day09_lab_notes.md).

The important distinction: **velocity approaches a terminal value, but altitude continues accumulating as long as the terminal velocity is nonzero**.

Evidence:
- [Velocity comparison](UAV_Control_Engineering_Volume_2/figures/student/day09_v.png) / [Altitude comparison](UAV_Control_Engineering_Volume_2/figures/student/day09_z.png)
- [CSV, no drag](UAV_Control_Engineering_Volume_2/results/student/day09_drag_0.csv), [0.4](UAV_Control_Engineering_Volume_2/results/student/day09_drag_0.4.csv), [0.8](UAV_Control_Engineering_Volume_2/results/student/day09_drag_0.8.csv), [1.6](UAV_Control_Engineering_Volume_2/results/student/day09_drag_1.6.csv)

## Reproduce the MATLAB experiments

Requirements: MATLAB and Control System Toolbox. Open MATLAB with Current Folder set to `UAV_Control_Engineering_Volume_2` (not the outer Git repository directory).

```matlab
startup_volume2
day08_baseline_review
day09_drag_model
```

The scripts write into `results/student/` and `figures/student/`. Day 09 checks numerical ODE output against the analytical solution for each of the four coefficients and uses an assertion tolerance of \(10^{-7}\).

## Layout

```text
UAV_Control_Engineering_Volume_2/
├── startup_volume2.m
├── config/                    # supplied parameter and case setup
├── matlab/                    # Day 08/09 scripts and simulation helpers
├── simulink/                  # construction helper and saved Day 08/09 models
│   └── models/
├── results/student/           # exported experiment CSVs
├── figures/student/           # exported experiment PNGs
└── docs/
    ├── engineering_notebook.md
    ├── day08_lab_notes.md
    └── day09_lab_notes.md
```

The directory also contains `matlab/startup_volume2.m`, a duplicate of the root startup script. Use the root `startup_volume2.m`. Some supplied general Simulink helper files mention future labs; their presence is not evidence those labs were performed.

## Evidence standards and provenance

The baseline MATLAB scripts, parameters and reusable functions originate from the supplied learning companion. The learner ran the Day 08 and Day 09 MATLAB experiments and committed the resulting CSV and PNG evidence. The notebook distinguishes measured-on-file results, analytically derived predictions, and outstanding verification.

The original full companion remains recoverable from [`archive/initial-companion-import`](https://github.com/iamnikhil70/uav-control-engineering-vol2/tree/archive/initial-companion-import). The Day 08 and Day 09 Simulink models were built and checked by the learner. This repository does not claim measured flight data, identified aerodynamic parameters, or independently inspected numerical Simulink verification logs.

**Next:** optionally add Simulink verification screenshots or exported logs for reproducibility, perform the coast-down test, then begin Day 10 when ready.
