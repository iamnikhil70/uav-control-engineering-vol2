# Master continuity record · end of Volume 2 preparation

**Project.** UAV Control Engineering — From First-Principles Modeling to MATLAB, Simulink, ROS 2, SITL, LQR and MPC. The learner reports Volume 1 complete and published. The supplied Volume 1 archive established a 2 kg mass, 9.81 m/s² gravity, upward-positive z, physical [z; v] states, a +0.4 N test at 1 s, and independent analytical checks. Its handbook uses daily A–N sections, recall before lab, separate reference/student records and evidence-based completion gates. This volume follows those conventions. [Volume 1 repository](https://github.com/iamnikhil70/uav-control-engineering-vol1)

**Curriculum decision.** The current request explicitly assigns Days 8–14 to baseline, drag, lag, limits, feedback, PID and capstone in that order. This supersedes the older future-volume sketch in the archive. Day 11 previews a supplied controller solely to demonstrate windup. Its formal design follows on Day 13. No edits to Volume 1 are part of this package.

**Carry forward.** Physical state order begins with altitude and velocity. Add actual force increment only when a lag is active. Append integral force in N and filtered altitude in m for the manual controller. Raw request `uc_N`, limited request `ul_N`, actual increment `u_N` and total thrust `T_N` have different interfaces. The code convention `p.drag` versus `c.kv` separates aerodynamic damping and controller derivative gain.

**Nominal bench.** Linear drag 0.8 N s/m, motor time constant 0.15 s, absolute force limits 0–22 N, deviation limits −19.62 to +2.38 N. Parallel gains 4.512, 1.152, 4.88 in their documented units. Derivative on measured altitude with filter 0.06 s, back-calculation 2 s⁻¹. All new quantities are illustrative. The capstone steps to 1 m at 1 s, adds −1 N at 12 s and removes it at 16 s, ending at 30 s.

**Status for the next conversation.** Companion ready. Independent simulation report available. Native execution, learner milestones, hardware validation and repository publication for Volume 2 have no recorded completion. Before advancing, transfer the learner's release, results, discrepancy notes and daily gate decisions into this record. Start a teaching conversation at the day requested by the learner; ask the recall questions before disclosing worked solutions.

**Beyond the present bench.** A future volume can build on the force interfaces and reuse the matched reference case. Attitude, sensing, digital implementation, ROS 2, SITL, LQR and MPC are outside this volume. No future software stack or hardware is assumed.
