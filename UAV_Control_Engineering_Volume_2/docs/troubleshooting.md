# Diagnose the first wrong signal

|Symptom|Small isolation test|Expected interpretation or repair|
|---|---|---|
|Startup says a function is undefined|Run `which volume2_parameters -all` and `which tf -all` after starting in the extracted root.|Project functions resolve inside this volume. `tf,ss,feedback,pid,lsim` require Control System Toolbox.|
|Zero command makes the vehicle fall|Inspect total thrust and net force at t=0.|At nominal hover total thrust is 19.62 N and net force is 0 N. Check for double gravity subtraction.|
|Correct curvature, wrong final altitude|Find first nonzero command and compare velocity immediately after.|The Day 8 step occurs at 1 s. A pre-edge ramp from interpolation adds impulse.|
|Vehicle accelerates in the direction of free motion|Remove input and inspect signed drag power.|$-k_d v^2$ must be nonpositive. Inspect the sign of the drag return.|
|Force is already at maximum at the first command sample|Plot raw, limited and actual separately.|Only the first two can jump when the motor has positive lag.|
|Zero-lag variant fails with Inf/NaN|Inspect inverse-time-constant block.|Select the direct path. Generated lagged models include a zero-time-constant switch.|
|Faster motor changes final thrust|Apply a held command without feedback.|The normalized actuator has unit DC gain. Check denominator ordering and command units.|
|Integrator runs away faster with AW|Read $u_\ell-u_c$ at an upper-bound event.|It is negative. Feed back the difference at the integral **input**, in N/s after multiplication by $K_{aw}$.|
|Unexpected setpoint spike on Day 13|Inspect the two controller outputs separately.|The ordinary PID-on-error probe has a finite filter kick. The 2DOF and manual controllers use derivative-on-measurement.|
|Gain change has no effect in Simulink|Inspect its model workspace and the SimulationInput.|Override the model's `c` struct in that workspace. Confirm the override appears in the simulation input, then rerun.|
|Two nearly identical plots fail a metric|Compare actual sample times, threshold band, disturbance window and dwell.|Re-evaluate states at the same times. Use half-grid tests on sampled timing.|
|Transfer curves disagree only with nonzero initial states|Repeat with zero states and compare free motion separately.|A zero-state TF omits stored energy and motion. Use a physically initialized SS or ODE model.|
|Step block name differs in your release|Inspect `get_param(block,'DialogParameters')` and installed Help.|Use its supported initial/final names. Record the exact change and rerun the check.|
|Daily model missing or an old version is used|Check `which v2_day14 -all` and the saved path.|Builder skips existing/open models. Keep personal edits and use a fresh extraction to test a regenerated reference.|
|Native log missing a field|Check To Workspace variable spelling, Timeseries format and Single simulation output.|Example: `out.get('z_m').Time`, with one scalar channel per named logger.|
|A settling value is NaN|Inspect the last violation and available dwell before 12 s.|Report it as unresolved in that window. Use a separately registered longer no-load run for more evidence.|
