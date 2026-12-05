# Verification and acceptance plan

Freeze the case definition and tolerance before running. Each maximum residual is over the common sampled interval in the named SI units. Require finite state values and complete time coverage. A NaN is acceptable only for a **performance metric** whose crossing or required dwell was never observed. It cannot pass a model-equivalence check.

## Mathematical verification

|Test|Independent prediction|What could fail|
|---|---|---|
|V08 hover and step|At rest $T=mg$ holds altitude. For a delayed +0.4 N step $z=0.1b^2$, $v=0.2b$, $b=\max(t-1,0)$.|Gravity repeated, wrong step time or mass.|
|V09 damping and limits|$F_d v\le0$ in both directions. At one vehicle time constant $v=(1-e^{-1})U/k_d$. At $k_d=0$ recover V08.|Positive feedback on velocity, dimension error, division by zero.|
|V10 motor|After one motor time constant, actual force has acquired $1-e^{-1}$ of a step. Positive lag delays buildup. Matrix exponential of held-input state model predicts displacement.|Command logged as actual, missing mass, wrong lag pole or interconnection.|
|V11 clipping and memory|At $u=L$ derivative nonnegative; at $u=H$ nonpositive. Isolated +5 N command rises to +2.38 N with exponential lag. On a high request back-calculation subtracts from integral drive.|Total limits mistaken for increment limits, sign error, wrong mismatch.|
|V12 feedback|Time-shifted damped oscillator solution in mathematical appendix; sustained negative load leaves $e=-d/K_p$.|Incorrect summing sign or disturbance injection.|
|V13 design|Match ideal cubic coefficients, check root signs and compare refined closed-loop step to rational transfer function with independent numerator. All six gain/plant combinations tested.|Wrong filter parameter, derivative input, stability or gain scaling.|
|V14 capstone|Immediate load-induced acceleration change $\Delta d/m$. Finite thrust bounds, signed impulse balance, feasible persistent load requires $I=-d$.|Incorrect steady trim, applying the motor filter to a load, spurious impulse or missed limit.|

## Numerical implementation checks

|Method and inputs|Acceptance and reason|
|---|---|
|Exact versus independent Python adaptive integration, Days 8–12|Maximum errors $10^{-8}$ m, m/s or N as indicated per CSV. Known forcing edges are integration boundaries. Smooth states and tight DOP853 tolerances make this meaningful at unit-order signal scales.|
|Exact Day 8–12 MATLAB states and force laws|$10^{-7}$ in indicated SI units for analytical ODE checks, $10^{-6}$ m for serial or feedback transfer-function comparisons. ode45 uses $10^{-8}$ relative, $10^{-10}$ absolute and 0.01 s maximum step. The tolerance exceeds solver local scales; it is tested over the entire history.|
|Day 13 linear gain sweep|Independent Python canonical step and total-force ODE within $10^{-7}$ m. MATLAB zero-order-held linear models versus ODE within $10^{-5}$ m, allowing numerical effects of higher-order rational arithmetic. Require real parts of internal poles below zero on each linear plant.|
|V14 fixed RK4 versus adaptive DOP853|For $h=0.01$ and 0.005 s, compare at every original grid time; $2\times10^{-5}$ m and $2\times10^{-4}$ N. These allowances are larger than observed clipping-corner errors and far below 0.02 m tracking band or 2.38 N command headroom. Switch crossings need not occur on RK stages.|
|V14 cross-language ODE and refinement|Compare z and v within $2\times10^{-5}$ in SI units, actual/requested increments within $2\times10^{-4}$ N. Refine MATLAB max step to 0.005 s and tighten tolerances tenfold on the same reporting grid. Require altitude change below $2\times10^{-5}$ m.|
|V14 momentum balance|Trapezoids on continuous forces, exact rectangles on external load. Tolerance $3\times10^{-4}$ N s at 0.01 s spacing covers quadrature through the fastest transient; observed independent residual is about $1.73\times10^{-4}$ N s. Compare with half-grid quadrature if it fails.|
|V14 constraints and holding|Positive overshoot past a physical force bound below $10^{-8}$ N is allowed for arithmetic roundoff. Final-window mean tracking error magnitude below 0.01 m is a **performance** gate for this case. An additional 60 s persistent-load test checks final error below $10^{-6}$ m and balancing integral force within $10^{-6}$ N.|
|Simulink daily models|Continuous state/force logs compared with 0.001 s MATLAB reference interpolated at native logged times. Thresholds $5\times10^{-5}$ m or m/s and $3\times10^{-4}$ N allow interpolation of curved traces. Skip only a direct-feedthrough force's exact event sample when side conventions differ. Day 13 two controller outputs on a common grid must agree to $10^{-6}$ N.|
|Simulink capstone variants|Output sample 0.01 s, identical events; compare all eight altitude runs to their matching MATLAB solutions within $5\times10^{-5}$ m and recompute sampled metrics. For metric inspection, crossing times can change by one bin per crossing; rise times use two crossings. Inspect near-threshold samples before interpreting a larger discrepancy.|

The $10^{-9}$ N clipping deadband is tiny relative to headroom and prevents roundoff at the limit from counting as saturation. A 0.01 s duration is a sampled interval estimate. Each on/off transition is localized to a sample interval. Tightening the continuous solver alone cannot increase the resolution of a sampled duration. The 2 cm band and 1 s dwell are declared performance definitions for a 1 m exercise. They are independent of integration tolerances.

## Execution order and failure handling

1. Read the register and enter predictions. Run physical balances and limiting cases before checking models against each other.
2. Run the seven MATLAB scripts and `verification_checks`. It reads the independently produced full-model CSV. If a local parameter has changed, label the run as a different experiment.
3. Build the seven Simulink diagrams, run `verify_simulink`, then `run_simulink_capstone`. Record version, warnings, native pass/fail and actual residuals.
4. For failures, locate the first divergent signal in time. At a force edge compare left and right values separately. Repeat with smaller internal steps and a denser output grid as separate experiments.
5. Keep a failed run and its repair in the notebook. A passing native comparison is evidence about software implementation. No software comparison establishes hardware validity.

## Evidence required for physical validation

A validation claim needs an independently measured input/output pair with calibrated force and height or speed, synchronized clocks, initial state and operating conditions. Parameter identification and validation need separate records. Neither empirical coefficients nor such records are included. Hardware validation status is **unperformed**.
