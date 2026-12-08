# Day 10 — Actuator dynamics and thrust-response laboratory

**Date:** December 7–8, 2026  
**Status:** I ran and committed the three-case actuator-lag sweep, force and altitude plots, and the Simulink model I built manually.

## Objective

I extended the Day 9 damped vertical UAV model by adding dynamics between the *commanded* thrust increment and the *actual* thrust increment reaching the vehicle. I compared the response of an ideal actuator against first-order actuators with time constants of 0.15 s and 0.30 s.

## Model and assumptions

- UAV mass: \(m=2\) kg; gravitational acceleration: \(g=9.81\) m/s².
- Hover thrust: 19.62 N.
- Effective linear vertical drag coefficient: \(k_d=0.8\) N·s/m.
- Incremental command: \(u_c=0.4\) N after \(t=1\) s; zero beforehand.
- Zero initial incremental thrust, vertical velocity and altitude.
- Simulation window: 0–6 s, recorded at 0.01 s intervals (601 samples per run).
- The actuator response is an illustrative first-order approximation, not a measured BLDC/ESC model.
- No active altitude-feedback controller, actuator saturation, or external load in this experiment.

Actuator:

\[
\tau_m\dot u=u_c-u.
\]

Vehicle:

\[
m\dot v=u-k_dv,\qquad \dot z=v.
\]

With zero initial deviations, the transfer function from command to altitude is:

\[
\frac{Z(s)}{U_c(s)}=\frac{1}{(\tau_ms+1)s(ms+k_d)}.
\]

For \(\tau_m=0\), I treat the actuator as a direct connection \(u=u_c\), **not** as a gain \(1/0\).

## Experimental results

| \(\tau_m\) (s) | Actual \(u(1.15)\) (N) | \(u(6)\) (N) | \(v(6)\) (m/s) | \(z(6)\) (m) |
| ---: | ---: | ---: | ---: | ---: |
| 0 | 0.400000 | 0.400000 | 0.432332 | 1.419169 |
| 0.15 | 0.252848 | 0.400000 | 0.428013 | 1.354967 |
| 0.30 | 0.157388 | 0.400000 | 0.423105 | 1.292238 |

For a step of \(U_*=0.4\) N at \(t_0=1\) s, the first-order force response is

\[
u(t)=U_*\left[1-e^{-(t-t_0)/\tau_m}\right]\quad(t\ge t_0).
\]

At one time constant after the step, the actuator should reach \(1-e^{-1}\approx63.2\%\) of its requested change. My nominal \(\tau_m=0.15\) s trace reads \(u(1.15)=0.2528482235\) N.

I also checked every sample of the committed force CSVs against this exponential (or the direct-input case). The largest absolute discrepancy in those comparisons was about **6.7×10⁻¹¹ N**, below \(10^{-7}\) N.

## What I observed

- The thrust command changes at 1 s, while the actual actuator thrust takes time to rise.
- The 0.30 s actuator develops less force than the 0.15 s actuator over the early transient.
- Reduced early thrust means reduced early acceleration. The resulting velocity difference accumulates into an altitude difference.
- Both lagged actuators approach the same steady thrust, but **their altitude histories are not identical**.
- Aerodynamic drag still sets the terminal upward velocity under a sustained positive thrust increment.
- A purely open-loop actuator model does not correct an existing position offset.

## Simulink implementation

I built and checked `simulink/models/day10_actuator.slx` manually, with an actuator command-error Sum, inverse-time-constant Gain, actuator Integrator, and the Day 9 damped vehicle. I inspected the commanded-versus-actual thrust response and the velocity and altitude Scopes.

The native `.slx` model is committed. Separate numerical Simulink error logs or screenshots are not committed as independent test artifacts.

## Files

- [CSV: direct actuator](../results/student/day10_tau_0.csv)
- [CSV: 0.15 s actuator](../results/student/day10_tau_0.15.csv)
- [CSV: 0.30 s actuator](../results/student/day10_tau_0.3.csv)
- [Force comparison plot](../figures/student/day10_force.png)
- [Altitude comparison plot](../figures/student/day10_z.png)
- [My Simulink model](../simulink/models/day10_actuator.slx)

The MATLAB Day 10 execution script is not currently committed on `main`. The saved CSVs and figures document the executed experiment, but reproducing its original script from `main` alone will require adding that script.

## Technical understanding and remaining work

I distinguish commanded incremental thrust \(u_c\) from actual thrust \(u\). I understand why a time constant determines the buildup rate and why actuator lag changes position even when both actuators reach the same steady thrust.

I am now working on deriving governing differential equations, transfer functions, and physical state-space models independently. I want to practice unfamiliar mechanical and electrical systems before moving on to Day 11.

This simulation does not establish the actual motor/propeller time constant of a real UAV.
