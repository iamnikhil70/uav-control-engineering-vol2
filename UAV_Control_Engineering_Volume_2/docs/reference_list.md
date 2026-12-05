# Annotated references

Checked 2026-12-01. The MathWorks links are live official documentation. Use installed Help to check differences in a local release. Book topics are given without page numbers so that different printings remain usable. The academic papers motivate model structure and evidence requirements; all bench numbers come from the companion's own assumptions.

## Core reading

- **N1 · Control Systems Engineering, 8th ed.**. Norman S. Nise · Wiley · ISBN 9781119474227. Days 8–14. Continuous-time modeling, time response, reduction of subsystems, stability and steady-state error. Derive the closed loop by hand and read the transient in terms of poles. [Source](https://bcs.wiley.com/he-bcs/Books?action=contents&bcsId=11568&itemId=1119474221)

- **B1 · Small Unmanned Aircraft: Theory and Practice**. Randal W. Beard and Timothy W. McLain · Princeton University Press, 2012. Days 8–10, 12–14. Author-maintained companion, Chs. 2–4 on coordinates, kinematics/dynamics, forces and moments, Chs. 5–6 on linear models and autopilot design. Translate coordinates carefully. Its fixed-wing examples give aircraft context. [Source](https://github.com/tmclainut/uavbook)

- **M1 · tf — Transfer function model**. MathWorks. Days 8–10, 12–13. Creation with coefficient vectors. Reconstruct a denominator with the altitude integrator. [Source](https://www.mathworks.com/help/control/ref/tf.html)

- **M2 · ss — State-space model**. MathWorks. Days 8–10. Continuous matrices and outputs. Preserve the physical state order and initial state. [Source](https://www.mathworks.com/help/control/ref/ss.html)

- **M3 · feedback — Feedback connection of multiple models**. MathWorks. Days 12–13. Negative feedback sign and ordering. Construct reference and force-disturbance paths separately. [Source](https://www.mathworks.com/help/control/ref/inputoutputmodel.feedback.html)

- **M4 · pid — PID controller in parallel form**. MathWorks. Days 13. Continuous controller creation. Read the meanings and units of Kp, Ki, Kd and Tf. [Source](https://www.mathworks.com/help/control/ref/pid.html)

- **M8 · lsim — Compute time response simulation data of dynamic system to arbitrary inputs**. MathWorks. Days 8–10, 12–13. Input interpolation and initial conditions. Simulate held force histories using ZOH. [Source](https://www.mathworks.com/help/control/ref/dynamicsystem.lsim.html)

- **M9 · stepinfo — Rise time, settling time, and other step-response characteristics**. MathWorks. Days 13–14. RiseTimeLimits, SettlingTimeThreshold and final-value convention. Explain why a disturbed trace needs explicit windows. [Source](https://www.mathworks.com/help/control/ref/dynamicsystem.stepinfo.html)

- **M10 · ode45 — Solve nonstiff differential equations**. MathWorks. Days 8–14. State-derivative function, options and solution structure. Restart on each known input edge. [Source](https://www.mathworks.com/help/matlab/ref/ode45.html)

- **M11 · PID Controller**. MathWorks. Days 11, 13. Continuous parallel PID with filtered derivative. Compare derivative kick under an error step. [Source](https://www.mathworks.com/help/simulink/slref/pidcontroller.html)

- **M12 · PID Controller (2DOF)**. MathWorks. Days 11, 13–14. Setpoint weights, N, output limits and back-calculation. Map them to the manual circuit. [Source](https://www.mathworks.com/help/simulink/slref/pidcontroller2dof.html)

- **M13 · Saturation**. MathWorks. Days 11, 14. Upper and lower limits. Translate total-thrust bounds to deviation bounds. [Source](https://www.mathworks.com/help/simulink/slref/saturation.html)

- **M14 · Anti-Windup Control Using PID Controller Block**. MathWorks. Days 11, 13–14. Back-calculation, clamping and tracking. Identify the signal used to unwind the integrator. [Source](https://www.mathworks.com/help/simulink/slref/anti-windup-control-using-a-pid-controller.html)

- **M15 · Solver — Solver that computes states and outputs for simulation**. MathWorks. Days 8–14. Variable-step and fixed-step solver settings. Distinguish output times and internal steps. [Source](https://www.mathworks.com/help/simulink/gui/solver.html)

- **M16 · Step — Generate step function**. MathWorks. Days 8–14. Step time, initial and final values. Construct a pulse by summing signed changes. [Source](https://www.mathworks.com/help/simulink/slref/step.html)

## Supplementary reading

- **M5 · pidtune — PID tuning algorithm for linear plant model**. MathWorks. Days 13. Optional PIDF benchmark. Inspect crossover and compare on the same plant and architecture. [Source](https://www.mathworks.com/help/control/ref/dynamicsystem.pidtune.html)

- **M6 · Two-Degree-of-Freedom PID Controllers**. MathWorks. Days 13–14. Reference and measurement weights. Determine why c = 0 removes reference differentiation. [Source](https://www.mathworks.com/help/control/ug/two-degree-of-freedom-2-dof-pid-controllers.html)

- **M7 · step — Step response of dynamic system**. MathWorks. Days 9–10, 12–13. Interpret a unit-step response. Scale for 0.4 N and account for the one-second delay. [Source](https://www.mathworks.com/help/control/ref/dynamicsystem.step.html)

- **A2 · Data-Driven System Identification of Quadrotors Subject to Motor Delays**. Jonas Eschmann, Dario Albani and Giuseppe Loianno · arXiv:2404.07837, 2024. Days 10–11, 14. Motor time constant and thrust-curve identification. Distinguish a chosen simulation constant from an estimated parameter supported by measured signals. [Source](https://arxiv.org/abs/2404.07837)

- **A3 · Altitude Controller Design for Quadcopter UAV**. Muhammad Zaki Mustapa · Jurnal Teknologi 74(1), 2015 · DOI 10.11113/jt.v74.3993. Days 12–14. Modeling, PID altitude regulation and the interface used for real-time tests. Identify what additional evidence separates simulation evaluation from hardware validation. [Source](https://journals.utm.my/jurnalteknologi/article/view/3993)

## Optional advanced reading

- **A1 · Differential Flatness of Quadrotor Dynamics Subject to Rotor Drag for Accurate Tracking of High-Speed Trajectories**. Matthias Faessler, Antonio Franchi and Davide Scaramuzza · IEEE Robotics and Automation Letters, 2018 · DOI 10.1109/LRA.2017.2776353. Days 9, 14. Read the modeling of velocity-dependent rotor drag. Identify the assumptions behind a linear drag term and why a full multirotor coefficient cannot simply be copied into the vertical bench. [Source](https://arxiv.org/abs/1712.02402)

Wiley's catalog and indexed student companion identify the Nise edition. Direct retrieval of one regional Wiley product page returned HTTP 403 during checking. The student-companion link above and the ISBN identify the edition independently. Beard and McLain's author-maintained chapter index supplies the chapter names. For A1 the accessible author manuscript and the journal DOI identify the same work.
