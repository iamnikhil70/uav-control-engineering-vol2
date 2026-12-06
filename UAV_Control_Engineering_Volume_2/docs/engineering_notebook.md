# Engineering notebook — UAV Control Engineering, Volume 2

This notebook records **observed experiments and checks**, not projected course progress. The baseline MATLAB scripts and numerical model are supplied companion code; the experiment outputs below are committed student-run artifacts. Dates refer to GitHub commit dates or documented chat observations, not to measured laboratory timestamps.

## Entry 01 — Day 08 | Ideal vertical plant

**Recorded evidence:** MATLAB outputs discussed on 2026-12-05 and committed on the `main` branch by 2026-12-06.

**Question:** Does a 0.4 N upward thrust increment on a 2 kg ideal hovering UAV reproduce the exact constant-acceleration motion?

**Prediction:** With step at 1 s and stop at 6 s, acceleration after the step is 0.2 m/s²; velocity reaches 1.0 m/s and altitude reaches 2.5 m.

**Work performed:** Executed `startup_volume2` and `day08_baseline_review`. The script used ODE simulation, state-space `lsim`, and the analytical solution; it exported a CSV and altitude plot.

**Observed:** End-of-run altitude 2.50000000000001 m; velocity 1.00000000000001 m/s. ODE altitude, ODE velocity, state-space altitude and state-space velocity residuals (from the reported MATLAB console) were 8.44e-15 m, 9.33e-15 m/s, 1.11e-14 m, 7.8e-16 m/s. All pass 1e-7.

**Interpretation:** Constant incremental thrust supplies constant acceleration, so velocity rises linearly and altitude quadratically. The open-loop altitude plant is a double integrator and does not hold a target altitude.

**Artifacts:** [CSV](../results/student/day08.csv), [plot](../figures/student/day08.png), [full lab record](day08_lab_notes.md).

**Simulink:** The learner reports manually building and verifying `day08_baseline.slx`. The model is committed. No numerical verification log has been independently inspected.

---

## Entry 02 — Day 09 | Linear damping and drag sweep

**Recorded evidence:** Commit `a96d29a` on 2026-12-06, with four exported MATLAB CSVs, velocity and altitude plots, and a saved Simulink model.

**Question:** With constant incremental thrust, can velocity approach a finite limit while altitude continues to rise? How does the effective drag coefficient alter that motion?

**Prediction:** For \(m=2\) kg and \(u=0.4\) N, \(m\dot v=u-k_dv\). When \(k_d=0.8\) N·s/m, terminal speed is 0.5 m/s and time constant 2.5 s. After 5 seconds of forcing (at simulation time 6 s), velocity is about 0.432332 m/s and altitude about 1.419169 m.

**Work performed:** Ran the companion's four-case MATLAB drag-sensitivity script, exporting numerical trajectories for \(k_d=0,0.4,0.8,1.6\) N·s/m. Two comparison figures were committed. Subsequently rechecked **all samples** in the four CSVs against the analytical equations.

**Observations:**

| \(k_d\) N·s/m | End velocity (m/s) | End altitude (m) |
| ---: | ---: | ---: |
| 0.0 | 1.000000 | 2.500000 |
| 0.4 | 0.632121 | 1.839397 |
| 0.8 | 0.432332 | 1.419169 |
| 1.6 | 0.245421 | 0.943224 |

The recomputed maximum error across these four runs was no greater than 9.99e-15 m/s for velocity and 1.07e-14 m for altitude, both substantially below 1e-7. At \(t=3.5\) s (2.5 s after the step), the \(k_d=0.8\) run gives \(v=0.316060\) m/s, or about 63.2% of terminal speed.

**Interpretation:** Drag opposes velocity and reduces the net accelerating force. Larger damping coefficients result in lower ultimate velocities and faster approach to those lower limits. Altitude continues to accumulate as long as velocity is positive; damping is not an altitude-hold controller.

**Artifacts:** [Full Day 09 lab notes](day09_lab_notes.md), [velocity figure](../figures/student/day09_v.png), [altitude figure](../figures/student/day09_z.png), and four CSVs linked from the lab record. The learner reports manually building and verifying the committed `day09_drag.slx` model. Detailed numerical Simulink comparison logs were not independently inspected.

**Outstanding:** Optionally attach reproducible Simulink verification screenshots/logs, perform the zero-input coast-down exercise, record software versions and document any parameter variations.

---

## Next notebook entry — Day 10 (not started)

Add an entry only after conducting actuator-lag simulations. Record a physical prediction, equations, parameter values, observations, error checks, file paths and any unresolved assumptions.

**Evidence discipline:** Numerical agreement confirms the implementation matches the chosen model; it does not establish the aerodynamic accuracy of a real UAV.
