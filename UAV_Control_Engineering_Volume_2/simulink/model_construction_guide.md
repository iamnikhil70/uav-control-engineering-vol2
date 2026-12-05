# Simulink laboratory construction guide

## Start with a blank model

Run `startup_volume2`. For the day's default inputs run `[p,c,events,stop]=volume2_case(14);`, replacing 14 with the day. In a **manually built** model either resolve these from the base workspace or copy them to its Model Workspace. A model workspace entry wins when the same name exists in both. For a **generated** model the builder stores its own copies. Use `Simulink.SimulationInput` as below to override those. Save your own variants under new filenames.

Use continuous blocks, variable-step `ode45`, maximum step `0.01` s, relative tolerance `1e-8` and absolute tolerance `1e-10`. The smallest nominal time constant is 0.06 s. The step ceiling supplies several internal steps over it; tolerances and refinement determine adequacy. The plant, sensor and controller are continuous. A 0.01 s output grid does not make the controller discrete. Enable **Single simulation output**. For each signal use a **To Workspace** block, Timeseries format, unlimited data points, decimation 1 and inherited sample time −1. Use the signal names below. A Scope is optional; separate force and length axes. Inspect units in the saved data.

`build_volume2_models` constructs seven separate reference diagrams in `simulink/models`. `build_volume2_models(14)` builds only the capstone. Existing files and open models are skipped. To use the native checks with a hand-built diagram, match model, log and workspace variable names. `run_simulink_capstone` also expects the default source/override and actuator-bypass conventions. A hand-built model with a different interface can be checked using the manual recipes.

## Common signal paths

![Continuous block wiring for the lagged, drag-damped plant. The triangles on the feedback wires point toward the subtraction ports. Each 1/s block is an Integrator.](../figures/reference/simulink_plant_wiring.png)

|Block and port|Parameter|Output and IC|
|---|---|---|
|Step or sum of Steps|Time in seconds, before 0, after the **change** in held level|Command in N, reference in m or load in N as labelled|
|Sum at vehicle|`++-` in order actual increment, external load, drag magnitude $k_d v$|Net force N|
|Inverse-mass Gain then Integrator|`1/p.m`, then IC `p.v0`|Acceleration m/s², then velocity m/s|
|Velocity into position Integrator|IC `p.z0`|Altitude m|
|Drag Gain fed by velocity|`p.drag`|Signed $k_d v$ in N, wired to **minus** port|
|Constant plus actual increment|`p.m*p.g`, Sum `++`|Total upward thrust `T_N`|
|Force-limit Saturation|Lower `p.Tmin-p.m*p.g`, upper `p.Tmax-p.m*p.g`|Feasible target `ul_N`|
|Lag Sum → Gain → Integrator|`ul_N-u_N`, gain `1/p.tau`, IC `p.u0`|Rate N/s, then actual increment `u_N`|

Draw the lag as a separate loop. The integrator output feeds both the negative port of the lag Sum and the positive port of the vehicle Sum. The actuator receives a **force-equivalent target**. Place the external load at the vehicle. In the generated lagged models a Switch selects the direct command at zero time constant. Its middle port receives `p.tau`, with selection criterion `u2 > 0`. The upper data port receives lagged thrust and the lower data port receives limited thrust. The lag integrator freezes at zero time constant. This permits exact bypass without a division by zero. In a hand build, a direct wire implements the same experiment.

In the builder each source consists of its initial level plus one Step per later row of `events`. For column $j$, Step $i$ occurs at `events(i,1)` and its increment is `events(i,j)-events(i-1,j)`. The columns are `[start_s r_m d_N ff_N]`. Continuous Step blocks expose exact schedule changes to the solver. In the GUI the two levels may be called *Initial value* and *Final value*. Earlier releases may use *Before* and *After*. The builder checks their programmatic names. A hand-bench can instead use individual explicit Steps below.

## Manual controller circuit for Days 11, 13 and 14

1. Form `e=r-z` with Sum `+-`. Feed `e` to Gain `c.kp` (N/m) and Gain `c.ki` (N/(m s)).
2. Branch measured `z` into Sum `z-q`, multiply by `1/c.Tf`, then integrate with IC `p.z0` to produce `q` in m. Feed `q` to the negative input of this same Sum. The *integrator input* is filtered slope in m/s. Multiply it by `c.kv` (N s/m) to produce derivative braking force.
3. Sum `ff + P + I - derivative_braking_force` to produce `uc_N`. Send that wire into the limiter. Branch the limiter output `ul_N` to the lag and to the positive port of a mismatch Sum. Put `uc_N` on the negative port.
4. Multiply mismatch by `c.kaw` (s⁻¹), add it to `c.ki*e` and **integrate the sum** with IC zero. The result is `I_N`. Return it to the raw-request sum. The integrator breaks the feedback path in time, so this construction has no direct algebraic loop.
5. With saturation bypassed the mismatch must be zero. To turn off anti-windup while keeping the limit active, set `c.kaw=0`. For the supplied capstone restore the nominal value 2 s⁻¹. Log `I_N` alongside the request and limit.

![The manual controller sums restoring force and integral force and subtracts filtered velocity feedback. Back-calculation enters the integral-force rate. Feedforward is zero in the illustrated PID runs.](../figures/reference/day13_pid_branches.png)

## Day-by-day builds and checks

|Day / name|Sources, circuit and time|Expected result and independent check|
|---|---|---|
|8 · `v2_day08`|At 1 s step force from 0 to 0.4 N. Direct actuator, zero drag, zero load. Integrate to 6 s.|$z=0.1\max(t-1,0)^2$, $v=0.2\max(t-1,0)$. A TF block `1/[m 0 0]` and an SS block with `A=[0 1;0 0], B=[0;1/p.m], C=[1 0], D=0, X0=[0;0]` are optional parallel witnesses.|
|9 · `v2_day09`|Keep Day 8 force, states and horizon. Branch velocity through `p.drag` into negative force port. Direct actuator.|Run coefficients 0, 0.4, 0.8 and 1.6 N s/m. For 0.8, expect $v(3.5)=0.31606$ m/s. Compare the entire log with the exponential velocity and integrated position laws in Day 9.|
|10 · `v2_day10`|Insert lag in the command path. Same force, load, ICs and horizon. Use 0.15 and 0.30 s then direct bypass.|At 1.15 s nominal $u=0.25285$ N. A serial pair of Transfer Fcn blocks `1/[tau 1]` and `1/[m drag 0]` gives a zero-state cross-check.|
|11 · `v2_day11`|Manual PID, force limit and lag. Set reference steps +4 m at 1 s and −4 m at 5 s. Stop 24 s. No external load.|Compare no AW, AW and unlimited outputs. Inspect $I,z$ at 5 s and verify total thrust in [0,22] N on constrained runs. Isolated +5 N force bench described below.|
|12 · `v2_day12`|Direct drag plant, no limit. $r=1$ m at 1 s, `Kp=2` N/m, sustained −0.4 N load at 20 s, stop 45 s. Return $z$ to the minus port.|Nominal poles $-0.2\pm j0.9798$. With load, the P case tends to 0.8 m. The open pulse variant tends to −0.5 m/s. Compare finite-time P response with the time-shifted load formula in the derivations.|
|13 · `v2_day13`|Manual PID, positive lag, drag, no limits. Reference +1 m at 1 s, stop 18 s. Compare the ideal plant by setting `p.tau=0; p.drag=0;`.|Compare manual request and 2DOF shadow block at every common timestamp within $10^{-6}$ N. Ordinary PID-on-error gives an additional initial derivative kick of about 81.33 N. Check both plant variants against the script.|
|14 · `v2_day14`|Manual PID, limiter, lag, drag. Reference +1 m at 1 s, load −1 N at 12 s then +1 N change at 16 s. Stop 30 s.|All cases and no-load twins via `run_simulink_capstone`. Compare maximum errors, not only plots. Full-model independent force, altitude and recovery predictions appear in the verification report.|

For each day log `r_m,d_N,z_m,v_mps,uc_N,ul_N,u_N,T_N`. All default states are zero in deviation coordinates. For a stationary nonzero initial altitude set filtered altitude IC equal to measured altitude. An actuator IC `p.u0=0` denotes **total thrust equal to weight**.

## Reproduce variants by overriding model workspace data

```matlab
[p,c,events,stop] = volume2_case(11);
model = 'v2_day11';
load_system(model)
in = Simulink.SimulationInput(model);
in = in.setVariable('p',p,'Workspace',model);
in = in.setVariable('events',events,'Workspace',model);
in = in.setVariable('c',c,'Workspace',model);
corrected = sim(in);
c.kaw = 0;
off = in.setVariable('c',c,'Workspace',model);
withoutAW = sim(off);
p.Tmin = -inf; p.Tmax = inf;
unlimited = sim(off.setVariable('p',p,'Workspace',model));
```

Start each new variant from `volume2_case(day)`. In a generated model that contains a Saturation block, set the absolute bounds to ±Inf to disable its effect. The default parameter `p.limit` selects the model topology at build time, so changing only that flag on an already built model will not bypass the block. Every variant below keeps the default row count. The builder encodes one Step per row.

- **Day 11 isolated bench.** Set `c.kp=0; c.ki=0; c.kv=0; c.kaw=0;`. Set `events=[0 0 0 0;1 0 0 5;5 0 0 5]` and `in=in.setModelParameter('StopTime','4')`. Override `c,events,p` after restoring nominal bounds. Compare the actual force with $2.38(1-e^{-(t-1)/0.15})$ for $t\ge1$.
- **Day 12 open-loop alternative.** Set `c.kp=0`. Replace events with `[0 0 0 0;1 1 0 0.8;2 1 0 0;20 1 -0.4 0]`. Leave stop time at 45 s. The feedback gain of zero removes the measured altitude's influence on thrust.
- **Day 13 controller blocks.** Use Continuous → PID Controller and Continuous → PID Controller (2DOF), controller PID, parallel, continuous time, built-in filter, I and filter ICs 0, internal output limits off. Set P/I/D/N from the manual circuit with `N=1/c.Tf`. On the 2DOF block, connect $r$ to port 1 and $z$ to port 2. Use proportional setpoint weight `b=1` and derivative setpoint weight `c=0` (this dialog parameter is separate from the configuration struct `c`). Ordinary PID takes the single error signal. The builder logs these block outputs in parallel on the *same measured trajectory*. For an independent **closed loop with the block**, save a copy, disconnect the manual request from the plant drive, and reconnect the 2DOF output. Leave output limits off on Day 13. Evaluate `z_m` against your manual-loop log. For the built-in block's anti-windup variant enable output limits, set them in increment units, select back-calculation and `Kb=2`. Keep one effective command limit at the intended location.
- **Day 14 comparison.** For the ideal case set `p.tau=0; p.drag=0; p.Tmin=-inf; p.Tmax=inf`. Restore drag for row 2, then lag for row 3, then nominal bounds for row 4. For clean twins zero column 3 of `events`. `run_simulink_capstone` applies these changes, samples loggers at 0.01 s, checks each altitude against the ODE case and saves all eight logs.

## Read a log and check it

```matlab
out = sim('v2_day08');
a = out.get('z_m');
b = max(a.Time(:)-1,0);
err_m = max(abs(a.Data(:)-0.1*b.^2));
assert(isfinite(err_m) && err_m<1e-7)
```

Use `verify_simulink` after building all seven models. It compares continuous signals on logged grids to MATLAB solutions sampled every 0.001 s, with a linear interpolation allowance. For algebraic force jumps it uses the held input profile and excludes the exact transition from the force-only comparison when left/right logging conventions can differ. The scripts check bounds and exact force steps separately. If a result fails, save the failing log, inspect the earliest differing port and record the solver version, time and sign before changing a parameter. No native Simulink execution was available during package preparation.
