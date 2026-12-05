# Day 08 — MATLAB laboratory record

## Objective
Verify the ideal open-loop vertical-motion model of a UAV using numerical ODE integration, state space, and the exact constant-acceleration solution.

## Model and assumptions
- Upward-positive altitude, near-hover model.
- Mass: 2 kg; gravitational acceleration: 9.81 m/s².
- Hover thrust: 19.62 N; input is thrust **increment relative to hover**, not total thrust.
- Incremental thrust: +0.4 N applied from t = 1 s onward.
- Simulation window: 0–6 s.
- No aerodynamic drag, actuator lag, saturation, sensor errors, or active feedback control.

```text
m*z_ddot = u
a = u/m = 0.2 m/s² (after the step)
v(t) = 0.2*max(t-1, 0)
z(t) = 0.1*max(t-1, 0)^2
```

## Observed MATLAB results

The learner ran `startup_volume2` and `day08_baseline_review` locally and supplied the plot and MATLAB residual printout.

| Check | Observed maximum absolute error |
| --- | ---: |
| ODE altitude vs exact altitude | 8.44e-15 m |
| ODE velocity vs exact velocity | 9.33e-15 m/s |
| State-space altitude vs exact altitude | 1.11e-14 m |
| State-space velocity vs exact velocity | 7.8e-16 m/s |

**Result:** all four checks pass the script's `1e-7` acceptance tolerance.

- Analytical altitude at 6 s: **2.5 m**.
- Analytical velocity at 6 s: **1.0 m/s**.
- In the supplied plot, ODE and constant-acceleration curves overlap.

## Interpretation

Constant thrust increment causes constant acceleration. Integrating acceleration gives a velocity ramp; integrating velocity gives parabolic altitude. The ideal transfer function from incremental thrust to altitude is `1/(m*s^2)`, a double integrator with no inherent altitude regulation.

## Evidence and status

- **Confirmed:** MATLAB numerical run and four residuals, from the learner's screenshot.
- **Not yet uploaded:** generated `results/student/day08.csv` and `figures/student/day08.png`.
- **Not yet confirmed:** independently built or executed Simulink model.
- **Not completed:** Days 09–14, capstone simulations, physical flight testing.

The baseline MATLAB code in this repository is companion-supplied starter material, retained to make the verified work reproducible.
