# Verification report · reference edition

**Run date 2026-12-01.** Python 3.12.14, NumPy 2.3.5, SciPy 1.17.0 and Matplotlib 3.10.8. The supplied independent program completed **26 residual checks**. Its reference solver uses DOP853 with $10^{-11}$ relative tolerance, $10^{-13}$ absolute tolerance, maximum step 0.04 s and explicit segments at each forcing edge. It integrates total force and filtered velocity. MATLAB source uses deviation force and filtered altitude. An additional fixed-step RK4 comparison assesses the nonlinear capstone. The complete residual ledger and thresholds are in [verification.csv](../results/reference/verification.csv).

|Check|Observed maximum absolute residual|Allowed|
|---|---:|---:|
|Ideal delayed-step altitude|$3.11\times10^{-15}$ m|$10^{-8}$ m|
|Drag velocity against exponential|$1.56\times10^{-15}$ m/s|$10^{-8}$ m/s|
|Actuator force against exponential|$7.34\times10^{-13}$ N|$10^{-8}$ N|
|Cascade altitude against exact matrix propagation|$8.84\times10^{-15}$ m|$10^{-8}$ m|
|Limited actuator force against exponential|$6.98\times10^{-12}$ N|$10^{-8}$ N|
|P closed loop against forced oscillator|$2.56\times10^{-15}$ m|$10^{-8}$ m|
|Worst of six PID transfer-response checks|$2.04\times10^{-13}$ m|$10^{-7}$ m|
|RK4 at 0.01 / 0.005 s vs adaptive, altitude|$2.35\times10^{-6}$ / $1.46\times10^{-6}$ m|$2\times10^{-5}$ m|
|RK4 at 0.01 / 0.005 s vs adaptive, actual thrust|$3.90\times10^{-5}$ / $2.46\times10^{-5}$ N|$2\times10^{-4}$ N|
|Full model momentum balance on output grid|$1.73\times10^{-4}$ N s|$3\times10^{-4}$ N s|
|Full model force-bound violation|0 N|$10^{-8}$ N|
|Permanent −1 N load, final integral force minus +1 N at 60 s|$6.76\times10^{-11}$ N|$10^{-6}$ N|

## Capstone · simulated performance

|Plant|Rise s|Settle s|Overshoot %|Peak raw / actual increment N|Clip s|Peak load deviation m|Recovery s|
|---|---:|---:|---:|---:|---:|---:|---:|
|Ideal|1.25|Unresolved|21.10|4.514 / 4.514|0|0.1839|8.23|
|Drag|1.43|Unresolved|20.63|4.514 / 4.514|0|0.1738|8.59|
|Lag and drag|1.23|Unresolved|20.44|4.549 / 3.468|0|0.1789|8.42|
|Lag, drag and limit|1.76|9.91|9.01|4.512 / 2.264|0.45|0.1789|8.42|

All four rows use the same gains, initial states, reference and load. The first three rows allow unlimited force, so their implied total thrust can exceed the nominal hardware-style ceiling. “Unresolved” denotes insufficient pre-disturbance dwell inside the 2 cm band. Lower overshoot and a slower rise coexist in the clipped case. The load response of the two lagged cases happens to agree to the shown precision; the limiter acts during the reference transient. [All metrics, including signed errors and peak total thrust](../results/reference/capstone_metrics.csv)

For the constrained model the pre-load mean error is −0.01547 m. The final-second mean error is −0.001244 m. Peak total thrust is 21.8839 N, below 22 N even while the target is clipped. Motor lag explains why the actual and limited peaks differ. The clean-twin difference peaks at 0.17891 m. The negative sign of the final mean error indicates altitude slightly above reference. [Full constrained trace](../results/reference/capstone_limited.csv)

## Scope of the evidence

Mathematical checks include sign and units, limiting cases, closed forms and impulse balance. Implementation evidence includes two numerical integration methods, distinct state choices in the supplied languages, a matrix exponential and canonical transfer-function response. The MATLAB files passed static parsing/lint using MISS_HIT 0.9.44. Native MATLAB functions, block-library paths, model compilation, native numerical results and release-specific logging still need execution in MATLAB/Simulink. Use the acceptance commands in the README to add that evidence. No hardware validation or learner completion is recorded.
