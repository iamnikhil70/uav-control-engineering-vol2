# Day 08 — Ideal vertical-motion laboratory

**Status:** I completed the MATLAB experiment, checked it against the analytical solution, and built and verified the Simulink model. The MATLAB CSV and plot are saved in this repository.

## Purpose
Recover the ideal open-loop UAV vertical plant, verify a force-to-motion model against the constant-acceleration law, and establish a zero-drag baseline for Day 09.

## Inputs and assumptions
- Upward-positive altitude \(z\), velocity \(v=\dot z\).
- \(m=2\) kg; \(g=9.81\) m/s²; hover thrust \(T_0=mg=19.62\) N.
- Incremental thrust \(u=T-mg\): 0 N until \(t=1\) s; +0.4 N thereafter.
- Initially \(z=v=0\); time range 0–6 s.
- No drag, actuator lag, force saturation, disturbance, or feedback controller.

\[
m\ddot z=u,\quad
\ddot z=u/m,\quad
v(t)=0.2\max(t-1,0),\quad
z(t)=0.1\max(t-1,0)^2.
\]

## Observed results

I ran `startup_volume2` and `day08_baseline_review`, checked the plot and MATLAB residuals, and saved the experiment outputs. The exported file contains **601 samples** at 0.01 s reporting intervals.

| Quantity at t = 6 s | Committed CSV |
| --- | ---: |
| Altitude | 2.50000000000001 m |
| Vertical velocity | 1.00000000000001 m/s |
| Actual total thrust | 20.02 N |

My MATLAB Command Window reported:

| Check | Maximum absolute residual |
| --- | ---: |
| ODE vs analytical altitude | 8.44e-15 m |
| ODE vs analytical velocity | 9.33e-15 m/s |
| State-space vs analytical altitude | 1.11e-14 m |
| State-space vs analytical velocity | 7.8e-16 m/s |

All are below the script's \(10^{-7}\) acceptance limit.

## Interpretation

Constant net force yields constant acceleration, linear velocity growth, and quadratic altitude growth. The model has a double integrator \(G_z(s)=1/(ms^2)\); its poles are both at zero. A persistent nonzero incremental thrust therefore does not produce altitude regulation.

The blue numerical ODE and orange analytical altitude curves overlap in the recorded plot. This validates numerical agreement **with this ideal mathematical model**, not the physical fidelity of a real aircraft.

## Evidence
- [MATLAB script](../matlab/day08_baseline_review.m)
- [Exported CSV](../results/student/day08.csv)
- [Altitude plot](../figures/student/day08.png)
- [My Simulink model](../simulink/models/day08_baseline.slx) — manually constructed and verified; detailed error log not uploaded

## Open work

- I may add Simulink verification screenshots, solver information, and a numerical comparison later.
- This is a mathematical simulation, not a physical flight test.
