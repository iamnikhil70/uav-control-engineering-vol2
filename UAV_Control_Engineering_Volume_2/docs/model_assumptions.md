# Model assumptions and parameter provenance

|Assumption|Where it enters|Test or consequence|
|---|---|---|
|Fixed inertial vertical axis, upward positive; level vehicle|All thrust acts vertically in $m\dot v$|Tilting would change the vertical projection.|
|Constant 2 kg mass and $g=9.81$ m/s²|$T_0=19.62$ N and thrust-to-acceleration gain|Inherited illustrative Volume 1 baseline. Recompute hover and increment limits together after a mass change.|
|No contact or ground effect|$z$ is displacement from an arbitrary hover datum|Negative altitude in these files denotes displacement below that datum.|
|Still air, scalar velocity-dependent drag|$F_d=-k_d v$, $k_d=0.8$ N s/m|Dissipates power $k_d v^2$. Effective teaching coefficient, with no fitted airframe data.|
|Aggregate unit-gain first-order force actuator|$\tau_m\dot u=u_\ell-u$, $\tau_m=0.15$ s|Symmetric time constant, no transport dead time. The command is already in newtons.|
|Static total thrust limits|0 to 22 N, applied to the commanded total before lag|Initial actual thrust must also be feasible. No additional rate limit, allocation or battery sag.|
|Ideal altitude measurement and continuous computation|$y=z$, with optional derivative filter in controller|No sample-and-hold controller, quantization, delay, state observer or noise model.|
|External load is a specified vertical force|$d$ adds directly to actual thrust in deviation dynamics|Clean twin changes only this input. No aerodynamic gust model.|
|Filter and integral states start consistently|$q_0=z_0$, $I_0=0$, $u_0=0$ at nominal hover|For a preloaded equilibrium recompute $I_0,u_0$ before initializing.|
|Continuous deterministic simulation|State and load histories fully specified|No hardware, motion capture, altitude sensor or thrust stand data are supplied.|

### Decisions by day

Days 8–10 impose force increments directly as experimental commands. Days 8–9 use a direct actuator. Day 10 uses lag and retains Day 9 drag. Day 11 stresses the constrained loop. Day 12 simplifies it to proportional feedback on the drag plant to permit an exact solution. Day 13 tests controller design on the ideal then refined linear plant. Day 14 introduces the physical features cumulatively with common gains. This preserves the requested day order.

The nominal open-loop test uses $u_c=0.4$ N from 1 s, with zero altitude and velocity initially. No parameter in the package is a measurement of the learner's vehicle. Physical validation would require independent force and motion records with calibrated units, timestamps, operating conditions and uncertainties. A scalar vertical model cannot establish attitude stability, allocation margin or suitability for flight.
