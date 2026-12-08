# UAV Control Engineering — Volume 2

I use this repository to document my MATLAB and Simulink experiments on UAV vertical dynamics and control. Each completed lab includes the physical model, numerical results, plots, and an engineering interpretation. I am working from a supplied Volume 2 companion while developing and verifying the models myself.

**Current progress: Days 08–10.** I have completed the ideal vertical-motion, aerodynamic-damping, and actuator-lag experiments. My next study focus is deriving differential equations, transfer functions, and state-space models independently before proceeding to Day 11.

[Volume 1](https://github.com/iamnikhil70/uav-control-engineering-vol1) · [Engineering notebook](UAV_Control_Engineering_Volume_2/docs/engineering_notebook.md) · [Day 08](UAV_Control_Engineering_Volume_2/docs/day08_lab_notes.md) · [Day 09](UAV_Control_Engineering_Volume_2/docs/day09_lab_notes.md) · [Day 10](UAV_Control_Engineering_Volume_2/docs/day10_lab_notes.md)

## Project progress

| Lab | Model | Saved evidence | Status |
| --- | --- | --- | --- |
| Day 08 — ideal plant | \(m\ddot z=u\) | MATLAB CSV/plot, native Simulink model | Completed |
| Day 09 — aerodynamic damping | \(m\ddot z+k_d\dot z=u\) | Four MATLAB CSVs, two plots, native Simulink model | Completed |
| Day 10 — actuator lag | \(\tau_m\dot u+u=u_c\) in series with the damped plant | Three MATLAB CSVs, two plots, native Simulink model | Completed experiment; documentation updated |
| Modeling fundamentals | Governing ODEs, transfer functions, state space | Independent practice in progress | In progress |
| Day 11 onward | Later controller and actuator limitations | Not recorded as completed | Upcoming |

The MATLAB exports are available in the repository. I manually built and checked the Simulink models; separate Simulink numerical comparison logs are not yet included.

## Conventions and assumptions

The model uses upward-positive altitude \(z\) and velocity \(v=\dot z\), with an illustrative UAV mass of \(m=2\) kg and \(g=9.81\) m/s². Hover thrust is \(T_0=mg=19.62\) N.

The input \(u_c\) is a commanded thrust **increment relative to hover**, and \(u\) is the increment the actuator actually produces. The experiments apply a +0.4 N command at \(t=1\) s and simulate through \(t=6\) s. These simplified models exclude sensor noise, feedback control, detailed rotor aerodynamics, and measured flight-data calibration.

## Day 08 — Ideal vertical dynamics

\[
m\ddot z=u,\qquad \frac{Z(s)}{U(s)}=\frac{1}{ms^2}.
\]

The ideal plant has constant acceleration after the command step. My MATLAB experiment gave **1.000000 m/s** velocity and **2.500000 m** altitude at 6 s. The ODE, analytical, and state-space comparisons passed the script's \(10^{-7}\) tolerance.

Evidence: [CSV](UAV_Control_Engineering_Volume_2/results/student/day08.csv) · [Plot](UAV_Control_Engineering_Volume_2/figures/student/day08.png) · [Lab notes](UAV_Control_Engineering_Volume_2/docs/day08_lab_notes.md) · [Simulink](UAV_Control_Engineering_Volume_2/simulink/models/day08_baseline.slx)

## Day 09 — Linear aerodynamic damping

\[
m\dot v+k_dv=u,\qquad
\frac{Z(s)}{U(s)}=\frac{1}{s(ms+k_d)}.
\]

I compared \(k_d=0,0.4,0.8,1.6\) N·s/m. Increasing damping reduced the velocity and altitude reached within the six-second test. A constant positive thrust increment still produces a nonzero terminal velocity, so altitude continues to accumulate.

At \(k_d=0.8\) N·s/m, my recorded values were **0.432332 m/s** and **1.419169 m** at 6 s.

Evidence: [Velocity comparison](UAV_Control_Engineering_Volume_2/figures/student/day09_v.png) · [Altitude comparison](UAV_Control_Engineering_Volume_2/figures/student/day09_z.png) · [Lab notes](UAV_Control_Engineering_Volume_2/docs/day09_lab_notes.md) · [Simulink](UAV_Control_Engineering_Volume_2/simulink/models/day09_drag.slx)

## Day 10 — Actuator dynamics and thrust buildup

I introduced a first-order approximation for the actuator. Instead of applying the command directly to the vehicle, I distinguish commanded incremental thrust \(u_c\) from actual incremental thrust \(u\):

\[
\tau_m\dot u+u=u_c,\qquad
m\dot v=u-k_dv,\qquad \dot z=v.
\]

With zero initial deviations and \(k_d=0.8\) N·s/m, the command-to-altitude transfer function is

\[
\frac{Z(s)}{U_c(s)}=
\frac{1}{(\tau_ms+1)s(ms+k_d)}.
\]

I compared an instantaneous actuator with two lagged actuators (\(\tau_m=0.15\) and \(0.30\) s). The same final command produces different transient thrust, velocity, and altitude histories.

| Actuator \(\tau_m\) | Actual increment at \(t=1.15\) s | Velocity at \(t=6\) s | Altitude at \(t=6\) s |
| ---: | ---: | ---: | ---: |
| 0 s | 0.400000 N | 0.432332 m/s | 1.419169 m |
| 0.15 s | 0.252848 N | 0.428013 m/s | 1.354967 m |
| 0.30 s | 0.157388 N | 0.423105 m/s | 1.292238 m |

I checked the force buildup against the analytical exponential in all three exported CSVs; the maximum error was below \(10^{-7}\) N. This verifies the saved numerical force traces against the assumed actuator model; it does not identify a physical motor time constant.

My central observation is that **matching final thrust is not the same as matching motion**. The slower actuator develops less thrust early on, producing a smaller velocity history and therefore less accumulated altitude. I built the Day 10 Simulink cascade manually and checked its force, velocity, and altitude responses.

Evidence: [Force comparison](UAV_Control_Engineering_Volume_2/figures/student/day10_force.png) · [Altitude comparison](UAV_Control_Engineering_Volume_2/figures/student/day10_z.png) · [Lab notes](UAV_Control_Engineering_Volume_2/docs/day10_lab_notes.md) · [My Simulink model](UAV_Control_Engineering_Volume_2/simulink/models/day10_actuator.slx)

## Running the MATLAB experiments

I set MATLAB's **Current Folder** to `UAV_Control_Engineering_Volume_2` and initialize the supplied project functions:

```matlab
startup_volume2
day08_baseline_review
day09_drag_model
```

The Day 10 MATLAB CSVs and plots are already committed, but the `day10_motor_dynamics.m` script that generated that sweep is **not presently on the main branch**. I will add the executed script if I decide to make that experiment fully reproducible from main. I can still inspect the committed outputs and open `simulink/models/day10_actuator.slx`.

## Repository structure

```text
UAV_Control_Engineering_Volume_2/
├── config/                # Parameters and daily experiment configurations
├── matlab/                # Day 08–09 scripts and shared simulation functions
├── simulink/
│   ├── models/            # Day 08, 09 and 10 native models
│   └── ...                # Supplied construction and helper files
├── results/student/       # Exported numerical trajectories
├── figures/student/       # Simulation figures
├── docs/                  # Lab notes and engineering notebook
└── startup_volume2.m
```

## What I am working on next

Before starting more advanced feedback design, I am strengthening my ability to model an unfamiliar physical system from first principles: select system boundaries, apply Newton's and Kirchhoff's laws, identify states, derive differential equations, obtain transfer functions, and build state-space representations. I am practicing mechanical, electrical, and electromechanical examples independently.

The models and time constants used so far are illustrative engineering approximations, not a flight-tested or experimentally identified UAV. The original companion material is preserved in [`archive/initial-companion-import`](https://github.com/iamnikhil70/uav-control-engineering-vol2/tree/archive/initial-companion-import).
