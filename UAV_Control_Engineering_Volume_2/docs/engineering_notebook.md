# Engineering notebook — UAV Control Engineering, Volume 2

I'm keeping this notebook to track my predictions, simulations, results, and engineering observations as I progress through Volume 2. I use the companion MATLAB code as a starting point and record the work I've actually run. Dates below refer to my experiment discussions or Git commits.

## Entry 01 — Day 08 | Ideal vertical plant

**Date:** December 5–6, 2026.

**Question:** Does a 0.4 N upward thrust increment on a 2 kg ideal hovering UAV reproduce the exact constant-acceleration motion?

**Prediction:** With step at 1 s and stop at 6 s, acceleration after the step is 0.2 m/s²; velocity reaches 1.0 m/s and altitude reaches 2.5 m.

**What I did:** I executed `startup_volume2` and `day08_baseline_review`. The script used ODE simulation, state-space `lsim`, and the analytical solution; it exported a CSV and altitude plot.

**My results:** End-of-run altitude 2.50000000000001 m; velocity 1.00000000000001 m/s. ODE altitude, ODE velocity, state-space altitude and state-space velocity residuals (from the reported MATLAB console) were 8.44e-15 m, 9.33e-15 m/s, 1.11e-14 m, 7.8e-16 m/s. All pass 1e-7.

**What I learned:** Constant incremental thrust supplies constant acceleration, so velocity rises linearly and altitude quadratically. The open-loop altitude plant is a double integrator and does not hold a target altitude.

**Artifacts:** [CSV](../results/student/day08.csv), [plot](../figures/student/day08.png), [full lab record](day08_lab_notes.md).

**Simulink:** I built `day08_baseline.slx` manually and verified its response. I've committed the model; I haven't uploaded a separate numerical verification log.

---

## Entry 02 — Day 09 | Linear damping and drag sweep

**Date:** December 6, 2026. My Day 09 results and model were committed in `a96d29a`.

**Question:** With constant incremental thrust, can velocity approach a finite limit while altitude continues to rise? How does the effective drag coefficient alter that motion?

**Prediction:** For \(m=2\) kg and \(u=0.4\) N, \(m\dot v=u-k_dv\). When \(k_d=0.8\) N·s/m, terminal speed is 0.5 m/s and time constant 2.5 s. After 5 seconds of forcing (at simulation time 6 s), velocity is about 0.432332 m/s and altitude about 1.419169 m.

**What I did:** I ran the four-case MATLAB drag-sensitivity experiment, exporting numerical trajectories for \(k_d=0,0.4,0.8,1.6\) N·s/m. I saved two comparison graphs. The exported CSV samples were also checked against the analytical equations.

**Observations:**

| \(k_d\) N·s/m | End velocity (m/s) | End altitude (m) |
| ---: | ---: | ---: |
| 0.0 | 1.000000 | 2.500000 |
| 0.4 | 0.632121 | 1.839397 |
| 0.8 | 0.432332 | 1.419169 |
| 1.6 | 0.245421 | 0.943224 |

The maximum error calculated from my saved CSV data was no greater than 9.99e-15 m/s for velocity and 1.07e-14 m for altitude, both substantially below 1e-7. At \(t=3.5\) s (2.5 s after the step), the \(k_d=0.8\) run gives \(v=0.316060\) m/s, or about 63.2% of terminal speed.

**What I learned:** Drag opposes velocity and reduces the net accelerating force. Larger damping coefficients result in lower ultimate velocities and faster approach to those lower limits. Altitude continues to accumulate as long as velocity is positive; damping is not an altitude-hold controller.

**Artifacts:** [Full Day 09 lab notes](day09_lab_notes.md), [velocity figure](../figures/student/day09_v.png), [altitude figure](../figures/student/day09_z.png), and four CSVs linked from the lab record. I built and verified the committed `day09_drag.slx` Simulink model myself. I haven't added a detailed numerical Simulink comparison log yet.

**Next:** I want to add verification screenshots if useful, try a zero-input coast-down experiment, and note any parameter variations.

---

## Next notebook entry — Day 10 (not started)

I'll add my Day 10 entry after running the actuator-lag experiments. I plan to record my predictions, equations, settings, plots, error checks, and conclusions.

**Reminder to myself:** A simulation matching the analytical equations shows the numerical model is consistent. It doesn't mean the drag coefficient has been measured on a real UAV.
