# MATLAB command reference

Use this appendix beside the Command Window. It covers the MATLAB, Control System Toolbox and Simulink commands needed to build, inspect and verify this volume's experiments. Each group identifies its software requirement. Code in the right column shows the call you would type; the left column explains what it does and how to interpret it.

## Set up the examples

From the extracted project root run the setup below once for base MATLAB examples. The state-space and transfer-function sections introduce their own models. Simulink examples use models created by `build_volume2_models`.

```matlab
startup_volume2
[p,c,h,stop] = volume2_case(14);
y = simulate_vertical(p,c,h,stop);
t = y.t_s;  z = y.z_m;  v = y.v_mps;
e = y.r_m - z;
m = p.m;  k = p.drag;  tau = p.tau;
A = [0 1; 0 -k/m];  B = [0; 1/m];
file = fullfile(result_dir,'command_sheet.csv');
```

A semicolon suppresses display. Remove it to inspect a value. A percent sign starts a comment. Three periods continue one statement onto the next line. Single quotes delimit character vectors and double quotes delimit strings. All quoted block, file and variable names below are literal names.

## Find help, files and mistakes · Base MATLAB

|Command and purpose|Example|
|---|---|
|`help` prints a concise usage summary. `doc` opens the reference page, including options and examples.|`help ode45` / `doc ode45`|
|`lookfor` searches function summaries when you know the concept but not the name.|`lookfor interpolation`|
|`which` identifies the resolved function. Use `-all` to diagnose an older file shadowing the project version.|`which simulate_vertical -all`|
|`ver` lists product releases. `version` returns the MATLAB version for the notebook.|`ver` / `release = version('-release')`|
|`pwd` shows the current directory. `cd` changes it. `dir` lists matching files.|`pwd` / `cd(project_root)` / `dir('matlab/day*.m')`|
|`fullfile` assembles a portable path. `fileparts` splits it into directory, stem and extension.|`[folder,stem,ext] = fileparts(file)`|
|`isfile` and `isfolder` test a path. `mkdir` creates an output directory.|`isfolder(result_dir)` / `mkdir(fullfile(result_dir,'trial'))`|
|`addpath` makes functions in a folder discoverable. The supplied startup script sets these paths.|`addpath(fullfile(project_root,'matlab'))`|
|`whos` shows names, classes, sizes and storage. `class` identifies a single object's type.|`whos t y` / `class(y)`|
|`disp` displays a value. `fprintf` formats it with precision, units and a newline.|`disp(p)` / `fprintf('Mass %.2f kg\n',m)`|
|`dbstop if error` pauses at a failure in ordinary execution. `dbstack` shows the calls. `dbquit` exits debugging.|`dbstop if error` / `dbstack`|
|`clc` clears text from the Command Window display. `clearvars name` releases a named variable; `close(gcf)` closes the current figure.|`clearvars vcheck` / `clc`|
|`checkcode` flags potential code problems for inspection.|`checkcode(which('simulate_vertical'))`|

When a function is missing, first check the resolved path, then the product list. When an assertion fails, inspect values at the failure location before changing its tolerance.

## Build vectors, matrices and masks · Base MATLAB

|Command or operator and purpose|Example|
|---|---|
|`:` constructs a regularly spaced vector or selects a whole dimension. `end` denotes the last subscript.|`tgrid = (0:0.01:6).'` / `z(end)`|
|`linspace` specifies endpoints and sample count. Including both ends gives 601 samples for 600 intervals.|`tgrid = linspace(0,6,601).'`|
|`.'` transposes without conjugation. `(:)` reshapes to one column, useful before a residual check.|`t = t(:); z = z(:);`|
|`zeros` preallocates a numeric array. `ones` makes a unit-valued array. `eye` builds an identity matrix.|`X = zeros(numel(t),2); C = eye(2);`|
|`size` returns dimensions. `numel` counts elements. For a table, `height` counts rows and `width` counts variables.|`size(X)` / `height(y)` / `width(y)`|
|`[ ; ]` constructs matrices by rows. `[ , ]` concatenates compatible columns. `X(:,2)` selects column 2.|`X = [z v];  speed = X(:,2);`|
|`*` performs matrix multiplication. `.*`, `./` and `.^` act element by element on compatible arrays.|`a = 0.1*t.^2; power = y.u_N.*v;`|
|`>=` and `<` build logical masks. `&` combines elementwise conditions. A logical index extracts rows.|`win = t>=1 & t<12; zw = z(win);`|
|`find` returns matching indices. An empty result means the threshold was never reached.|`i90 = find(win & z>=0.9,1,'first');`|
|`diff` returns successive differences and shortens a vector by one.|`dt = diff(t); slope = diff(z)./dt;`|
|`unique` returns distinct levels. `nnz` counts nonzeros or true samples.|`unique(y.d_N)` / `nnz(y.clipped)`|
|`for` repeats a block, `if/elseif/else` selects a branch and `end` closes either. `@` creates a function handle.|`force = @(speed) -k*speed;`|

Inspect `size(z)` and `size(t)` before subtracting. A column minus a row can silently create an entire matrix through implicit expansion.

## Solve differential equations and check physics · Base MATLAB

|Command and purpose|Example|
|---|---|
|`ode45` integrates a first-order state derivative from an initial condition. This example solves the free-decay velocity ODE.|`sol = ode45(@(s,vv) -k*vv/m,[0 6],1);`|
|`odeset` sets error tolerances and internal step ceiling. Pass the options as the fourth argument to `ode45`.|`opt = odeset('RelTol',1e-8,'MaxStep',0.01);`|
|`deval` evaluates a solution structure at selected times inside its interval. Columns in its output correspond to times.|`vcheck = deval(sol,[0 1 2]);`|
|`exp` evaluates an exponential. `expm1` computes the small difference exp(x)−1 accurately near zero.|`vstep = -(0.4/k)*expm1(-k*t/m);`|
|`expm` gives the matrix exponential for a linear system's state transition over a time step.|`Phi = expm(A*0.01);`|
|`eig` returns eigenvalues of a state matrix. `roots` returns roots of a polynomial written in descending powers.|`eig(A)` / `roots([m k 0])`|
|`trapz` integrates tabulated samples with trapezoids. `cumtrapz` retains the cumulative history.|`imp = cumtrapz(t,y.u_N-k*v);`|
|`cumsum` accumulates interval contributions. Use left rectangles for a held external load.|`Jd = [0; cumsum(diff(t).*y.d_N(1:end-1))];`|
|`interp1` evaluates a tabulated signal on a different grid. Choose linear interpolation for a smooth state and previous-value hold for a held command.|`z2 = interp1(t,z,2.005,'linear');`|
|`abs`, `max` and `min` find magnitudes and extrema. Nested min/max implements an asymmetric clip.|`ul = min(2.38,max(-19.62,y.uc_N));`|
|`all`, `any` and `isfinite` test logical conditions. `assert` stops execution when an acceptance criterion fails.|`assert(all(isfinite(z)) && any(y.clipped))`|

**Try it.** Compute `m*(v-v(1))-imp-Jd` and take the largest absolute value. The units are N s. This residual asks whether the net impulse accounts for the change in momentum on the capstone output grid.

## Model linear dynamics · Control System Toolbox

For the following entries start with `s=tf('s'); Gv=1/(m*s^2+k*s); Gm=1/(tau*s+1); G=Gm*Gv;`. The linear plant maps a commanded increment in N to altitude in m with inactive limits.

|Command and purpose|Example|
|---|---|
|`tf` builds a transfer function from numerator and denominator coefficients or creates the symbolic-looking LTI variable s.|`Gv = tf(1,[m k 0]);`|
|`ss` builds a state-space model. Here both physical states are outputs and there is one force input.|`P = ss(A,B,eye(2),zeros(2,1));`|
|`series` cascades models. For these scalar blocks ordinary LTI multiplication gives the same transfer.|`G = series(Gm,Gv);`|
|`feedback` closes negative feedback by default. Multiplication order sets which input the resulting model represents.|`Tr = feedback(2*Gv,1); Td = feedback(Gv,2);`|
|`pole` and `zero` return model poles and transmission zeros. `damp` reports natural frequencies and damping ratios.|`pole(Tr)` / `zero(Tr)` / `damp(Tr)`|
|`isstable` tests asymptotic stability of the LTI model. `dcgain` evaluates static gain if the limit is meaningful.|`isstable(Tr)` / `dcgain(Tr)`|
|`minreal` removes cancelling or redundant dynamics to a specified tolerance. Inspect internal plant/controller poles separately.|`Tred = minreal(Tr,1e-7);`|
|`step` returns a unit-step response and times. Scale the system when the step amplitude has physical units.|`[zs,ts] = step(0.4*Gv,0:0.01:6);`|
|`lsim` simulates a specified input signal. Here a zero-order hold fixes the interpolation between samples.|`zh = lsim(G,y.ul_N,t,'zoh');`|
|`initial` evaluates unforced response from physical state-space coordinates.|`[free,ts] = initial(P,[1;0.3],0:0.01:6);`|
|`bode` gives the magnitude/phase frequency response. `margin` displays the open-loop gain and phase margins.|`bode(Gm)` / `margin(2*Gv)`|
|`tfdata` or `ssdata` extracts coefficients or matrices from a model object for inspection.|`[num,den] = tfdata(Gv,'v');`|

The `lsim` example predicts only the commanded-input response with zero initial state. To reconstruct the loaded plant response also add `lsim(Gv,y.d_N,t,'zoh')`. A sampled smooth controller command held between rows introduces interpolation error. Keep that difference distinct from a model error.

## Design a controller and measure a response

The first four rows require Control System Toolbox; the remaining rows use base MATLAB. The examples below reuse the nominal controller `c`. For tracking use a no-load step segment and its known target.

|Command and purpose|Example|
|---|---|
|`pid` creates a parallel controller. The fourth argument is the derivative filter time in seconds.|`Cy = pid(c.kp,c.ki,c.kv,c.Tf);`|
|`pid` also represents a PI reference path. For derivative on measurement the reference and measurement paths differ.|`Cr = pid(c.kp,c.ki);`|
|`pidtune` generates a candidate for a linear plant. Inspect its crossover and margins, then test the actual limited loop separately.|`[Ct,info] = pidtune(G,'PIDF');`|
|`stepinfo` estimates rise, settling and overshoot. Supply the target in metres explicitly when using response data.|`S = stepinfo(z(win),t(win)-1,1);`|
|`mean` returns an average. The final-second mean is a finite-window tracking estimate.|`eFinal = mean(e(t>=29));`|
|`max` combined with `abs` gives peak magnitude. Signed maximum alone can miss a larger negative request.|`uPeak = max(abs(y.uc_N));`|
|`sum` adds contributions. Count actual clipped interval durations, allowing for nonuniform timestamps.|`tsat = sum(diff(t).*y.clipped(1:end-1));`|
|`isnan` tests a missing metric. `isempty` identifies a threshold never crossed in the chosen window.|`isempty(find(win & z>2,1))`|
|`round` is useful for indices on a known uniform grid. MATLAB indexing begins at one.|`i = 1+round(1.15/p.dt);`|

Define `win = t>=1 & t<12` before using `stepinfo`. Its settling convention can differ from the project's additional one-second dwell. For a report, `capstone_metrics` applies the precise rules to matching loaded and clean tables.

## Plot, label and preserve results · Base MATLAB

|Command and purpose|Example|
|---|---|
|`figure` starts a new figure. `plot` draws paired samples. `hold on` retains the current axes to add a second series.|`figure; plot(t,z); hold on; plot(t,y.r_m,'--');`|
|`stairs` draws a held signal with flat intervals and vertical transitions.|`figure; stairs(t,y.d_N);`|
|`xlabel`, `ylabel` and `title` assign measured quantity, units and experimental context.|`xlabel('Time (s)'); ylabel('Force (N)');`|
|`legend` identifies series in plotting order. `grid on` adds a reading guide.|`legend('External load'); grid on`|
|`tiledlayout` divides a figure into related panels. `nexttile` selects the next set of axes.|`figure; tiledlayout(2,1); nexttile; plot(t,z);`|
|`xlim` and `ylim` set view limits. `xline` and `yline` mark events or boundaries.|`xlim([0 30]); xline(12,'--');`|
|`gcf` returns the current figure. `exportgraphics` and `print` write graphics to disk.|`exportgraphics(gcf,fullfile(figure_dir,'lab.png'));`|
|`table` stores named columns. `array2table` converts a numeric matrix into columns with names.|`tab = table(t,z,v);`|
|`readtable` and `writetable` read and write a CSV with headers. Access a named column using dot notation.|`writetable(y,file); copy = readtable(file);`|
|`save` retains MATLAB variables in a MAT-file. `load` with an output returns a struct and preserves existing variables.|`save(fullfile(result_dir,'trial.mat'),'p','c','y')`|
|`sprintf` constructs formatted strings for run names or plot legends.|`tag = sprintf('tau_%0.2f_s',tau);`|

**Try it.** Show requested, limited and actual increment on a single force axis. Label time in seconds, force in newtons and record the upward headroom. A second panel can show altitude with its own units. The lab scripts save those figures separately.

## Build and run block diagrams · Simulink

Start with `build_volume2_models(14); mdl='v2_day14'; load_system(mdl);` after project startup. Use a new model name for construction experiments. Calls that change the active model persist when you save it.

|Command and purpose|Example|
|---|---|
|`simulink` opens the start page. `open_system` opens a model; `load_system` loads it in memory without opening its editor.|`open_system(mdl)`|
|`new_system` creates a blank model in memory. `bdIsLoaded` checks whether that name is already loaded.|`bdIsLoaded(mdl)`|
|`add_block` copies a library block. `add_line` connects a source output to a destination input by port numbers.|`add_block('simulink/Math Operations/Gain',[m2 '/K'])`|
|`get_param` queries block or model settings. `set_param` changes them on the loaded model.|`get_param(mdl,'Solver')`|
|`find_system` locates blocks. Filter by block type to trace every continuous integrator.|`ints = find_system(mdl,'BlockType','Integrator');`|
|`Simulink.SimulationInput` creates run-specific overrides. Methods return an updated object.|`in = Simulink.SimulationInput(mdl);`|
|`setVariable` supplies a variable to the specified model workspace for a run.|`in = in.setVariable('c',c,'Workspace',mdl);`|
|`setModelParameter` changes a simulation setting for this run. `setBlockParameter` overrides a single block setting.|`in = in.setModelParameter('StopTime','30');`|
|`sim` executes the model. The configured To Workspace loggers return timeseries in the simulation output.|`out = sim(in); log = out.get('z_m');`|
|`Time` and `Data` are timeseries properties. Inspect the native grid before comparing traces.|`ts = log.Time(:); zs = log.Data(:);`|
|`save_system` writes a model. `close_system` closes it; a zero flag discards unsaved in-memory edits.|`save_system(m2); close_system(m2,0);`|

**Construction example.** Set `m2='my_gain_demo'` to an unused name, then call `new_system(m2)`. Add the Gain from the table, a Constant from `simulink/Sources/Constant` named `Source`, and connect them using `add_line(m2,'Source/1','K/1')`. Set `set_param([m2 '/K'],'Gain','0.5')`. A 1 N input then becomes 0.5 m/s² if the gain represents inverse mass in kg⁻¹. The block diagram gets its physical meaning from those declared signal units.

## Companion functions at a glance

|Project entry point|Function and expected evidence|
|---|---|
|`startup_volume2`|Set project paths and output folders. Run once from the extracted root in each new session.|
|`volume2_parameters` / `controller_parameters(m,scale)`|Return the illustrative physical parameters or compute the coefficient-matched continuous gains.|
|`[p,c,h,stop]=volume2_case(day)`|Load the model variant, controller, held event rows and stopping time for Days 8–14.|
|`y=simulate_vertical(p,c,h,stop)`|Integrate the piecewise ODE and return a table of command, force, state and error signals with units.|
|`capstone_metrics(loaded,clean)`|Return the one-metre experiment's tracking and load-rejection measures from a matched pair.|
|`day14_capstone` / `verification_checks`|Run the MATLAB case matrix and independent reference comparisons, or execute the checks separately.|
|`build_volume2_models` / `verify_simulink`|Construct editable daily diagrams and compare their nominal logs with evaluated ODE traces.|
|`run_simulink_capstone`|Run the four native model cases with their no-load twins and save comparable metrics.|

For product-specific syntax, use `doc functionName` in the installed release. The annotated references in this manual give direct official pages for the main control and simulation commands.
