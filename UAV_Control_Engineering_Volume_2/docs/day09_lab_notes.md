# Day 09 — Drag sensitivity and velocity damping

**Status:** MATLAB coefficient sweep executed and committed CSV results independently checked against the analytical model. Two plots are committed. The learner reports manually constructing and verifying the committed `day09_drag.slx` Simulink model; detailed numerical Simulink logs have not been independently reviewed.

## Objective

Introduce a velocity-opposing force, study how damping changes response and distinguish steady velocity from steady altitude.

## Physical model

Use the same hover-equivalent input and conditions as Day 08:

- Mass \(m=2\) kg; gravity \(g=9.81\) m/s².
- Total hover thrust \(19.62\) N.
- Applied incremental thrust \(u=+0.4\) N from \(t=1\) s through \(t=6\) s; zero beforehand.
- Initial altitude/velocity zero; no external load, feedback control, actuator lag or saturation.
- Drag law \(F_d=-k_dv\), with \(k_d\) in N·s/m. This is an **illustrative effective linear model**, not an experimentally identified multirotor coefficient.

\[
m\dot v=u-k_dv,\qquad \dot z=v.
\]

\[
G_v(s)=\frac{1}{ms+k_d},\qquad G_z(s)=\frac{1}{s(ms+k_d)}.
\]

For \(k_d>0\), define elapsed time \(b=\max(t-1,0)\):

\[
\tau_v=\frac{m}{k_d},\quad v_\infty=\frac{u}{k_d},\quad
v(b)=v_\infty\left(1-e^{-b/\tau_v}\right),
\]
\[
z(b)=v_\infty\left[b-\tau_v\left(1-e^{-b/\tau_v}\right)\right].
\]

For \(k_d=0\), recover Day 08: \(v=ub/m\) and \(z=ub^2/(2m)\).

## MATLAB experiment

Reproduce with:

```matlab
startup_volume2
day09_drag_model
```

The script runs the four coefficients \(0,0.4,0.8,1.6\) N·s/m using `simulate_vertical`, checks velocity and altitude against closed-form expressions with `assert` using \(10^{-7}\), then writes the four CSVs and two plots.

## Results from committed CSVs

Each CSV has 601 output records, at 0.01 s intervals over 0–6 s.

| \(k_d\) N·s/m | \(\tau_v\) s | \(v_\infty\) m/s | \(v(6)\) m/s | \(z(6)\) m |
| ---: | ---: | ---: | ---: | ---: |
| 0.0 | — | No finite terminal speed | 1.000000 | 2.500000 |
| 0.4 | 5.00 | 1.000 | 0.632121 | 1.839397 |
| 0.8 | 2.50 | 0.500 | 0.432332 | 1.419169 |
| 1.6 | 1.25 | 0.250 | 0.245421 | 0.943224 |

**Independent verification of exported traces:** Recomputed \(v\) and \(z\) at every CSV time using the formulas above. The maximum absolute errors were:

| \(k_d\) N·s/m | Max velocity error (m/s) | Max altitude error (m) |
| ---: | ---: | ---: |
| 0.0 | 9.99e-15 | 1.07e-14 |
| 0.4 | 7.77e-16 | 5.77e-15 |
| 0.8 | 6.66e-16 | 5.11e-15 |
| 1.6 | 1.79e-15 | 2.44e-15 |

All eight comparisons pass the \(10^{-7}\) tolerance.

**Nominal one-time-constant checkpoint:** For \(k_d=0.8\), \(\tau_v=2.5\) s. The thrust step begins at \(t=1\), so after one time constant at \(t=3.5\) s, the committed CSV reports velocity \(0.3160602794\) m/s. This is about 63.2% of the 0.5 m/s terminal speed, consistent with a first-order response.

## Engineering interpretation

1. When upward velocity is positive, drag acts downward; with negative velocity, drag acts upward. \(F_dv=-k_dv^2\le0\), so the damping force dissipates kinetic energy.
2. Larger \(k_d\) gives a **smaller terminal speed** \(u/k_d\) and a **shorter velocity time constant** \(m/k_d\). These are different properties.
3. Even when velocity approaches a constant, altitude keeps increasing if that speed is nonzero. The altitude transfer function retains a pole at zero.
4. The \(k_d=0\) case reproduces Day 08 and verifies continuity between the two simplified models.
5. With fixed input and stronger drag, the simulated six-second altitude and speed decrease.

## Evidence
- [Day 09 MATLAB script](../matlab/day09_drag_model.m)
- [Velocity plot](../figures/student/day09_v.png)
- [Altitude plot](../figures/student/day09_z.png)
- [CSV: 0](../results/student/day09_drag_0.csv), [0.4](../results/student/day09_drag_0.4.csv), [0.8](../results/student/day09_drag_0.8.csv), [1.6](../results/student/day09_drag_1.6.csv)
- [Simulink model](../simulink/models/day09_drag.slx) — manually built and verified by learner (self-reported); independent numerical log not reviewed

## Limitations and next tasks

- The \(k_d\) values are chosen for teaching, not measured from a UAV. No aerodynamic parameter identification has been performed.
- No measured flight tests, wind model or nonlinear rotor aerodynamics.
- Optionally add a reproducible Simulink verification trace or screenshot. The zero-thrust coast-down test remains to be documented.
- Day 10 will introduce motor/actuator lag after these checks are complete.
