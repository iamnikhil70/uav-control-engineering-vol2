# UAV Control Engineering — Volume 2: Plant Refinement and PID Altitude Control

**Laboratory handbook · Days 8–14 · companion to Volume 1**

An aircraft at hover already produces a large upward force. How can a controller move it up by one metre, bring it to rest, and hold it there? Volume 1 gave us a vertical force balance and two integrations. This volume keeps that balance visible as we add three things you can distinguish in a log — a force opposing motion, a motor that takes time to develop thrust, and a limit on the force it can supply. Only then do we ask what force a feedback controller should request.

## How to work a day

Use one notebook entry per experiment. Begin with B, sketch the response from physical reasoning, then derive E on paper. F is a worked example you can uncover after your prediction. In G and H, build your own version before inspecting the companion implementation. Record numerical residuals and one physical interpretation. Keep [worked answers](../assessment/solutions.md) closed until you have an attempt. Future teaching sessions can start with the recall test for the day you choose.

|Day|Question you should be able to answer|Evidence to retain|
|---|---|---|
|[8](#day-08)|What does zero input mean at hover?|A reconstruction in total-force and deviation coordinates|
|[9](#day-09)|Can velocity settle while altitude keeps changing?|A terminal-speed prediction and drag sweep|
|[10](#day-10)|Which force is available immediately after a command step?|A thrust checkpoint at one time constant|
|[11](#day-11)|What happens to the stored integral when a request is clipped?|Two release traces and an integral-force comparison|
|[12](#day-12)|Can a precomputed impulse hold altitude under a sustained load?|Two control architectures tested with the same force disturbance|
|[13](#day-13)|How do desired decay rates become PID gains in newtons?|A coefficient match, pole check and gain comparison|
|[14](#day-14)|Which model change accounts for an observed performance difference?|Matched simulations, force logs, metrics and a verification report|

## Bench card

PID means proportional–integral–derivative control. An electronic speed controller (ESC) drives a motor; BLDC denotes a brushless DC motor. A linear time-invariant (LTI) model has fixed coefficients and obeys superposition. A transfer function (TF) describes its zero-state input/output behaviour. IC means initial condition, and AW in a plot or filename means anti-windup.

The datum is a nominal hover height. Negative $z$ denotes a height below that datum. World up is positive. $v=\dot z$ and $d$ denotes an imposed external vertical force, positive upward. All force signals below refer to the combined propulsion system. Time is continuous. A sampling interval in a CSV specifies when we record the model.

|Signal|Physical location and units|Value at nominal hover|
|---|---|---|
|$r,y,e$|Requested altitude, sensed altitude ($y=z$), difference $r-y$, all m|0, 0, 0 for the chosen datum|
|$T_0$|Weight support $mg$, N|19.62 N|
|$u_c$|Controller's requested increment, N|0 N|
|$u_\ell$|Feasible increment sent to actuator, N|0 N|
|$u$|Increment actually produced after actuator dynamics, N|0 N|
|$T_c,T$|Feasible total command $T_0+u_\ell$ and actual total $T_0+u$, N|19.62 N each|
|Motor command, $\omega$|Electrical/digital command in its own units, shaft speed in rad/s|No conversion or speed value specified|

An illustrative 2 kg mass, $g=9.81$ m/s², initial $z=v=u=0$, and a +0.4 N increment at 1 s carry over from Volume 1. New examples use $k_d=0.8$ N s/m, $\tau_m=0.15$ s, and total thrust limits $[0,22]$ N. These are teaching choices. A slow enough actuator makes the lag visible on a plot, and the upper limit makes a modest altitude step reach saturation. Air is stationary and the vehicle stays level. A negative disturbance is a force supplied to the simulated mass. It does not model a wind field.

## Finding the laboratory

The [MATLAB command reference](matlab_command_reference.md) pairs the syntax for each task with a physical example. Run `startup_volume2` before the project-based listings. It adds the project folders to the MATLAB path. In the printed manual, the construction guide and reference sheet are Appendices B and C.

Run `startup_volume2` in the extracted folder. It displays the MATLAB release and software list and sets the local paths. Each G section names an executable. The [construction guide](../simulink/model_construction_guide.md) gives reproducible block settings for H. The [verification plan](verification_plan.md) gives the independent tests and tolerances. The [source register](reference_list.md) resolves every reading ID. For a first visit, keep the supplied numerical reference plots covered until you have a written prediction.

For scalar transfer functions below, $s$ is the Laplace variable, with units s⁻¹. A pole is a value of $s$ at which the denominator vanishes after common factors are considered. A pole $s=-a$ produces a time scale $1/a$. A pole at zero represents a memory of an integral. A transfer-function input/output ratio assumes zero initial deviations and a linear, time-invariant model. Whenever a limiter is active we return to time-domain force balance.

<a id="day-08"></a>

# Day 8 — Recover the Volume 1 plant

## A. Learning objectives

Reconstruct the ideal plant from a free-body diagram, translate a force history between total and deviation coordinates, and establish a baseline trace that later models must recover. State exactly which state is continuous at an input step.

## B. Prerequisite recall

Close the manual. On a drawing of the vehicle, mark up, thrust and weight. What total force does the propulsion system produce when a stationary vehicle has zero acceleration? If the net force becomes zero while the vehicle is descending, what happens next? Write the state order of your Day 6 model. Which initial conditions did you use for a transfer-function comparison?

## C. Theory lesson

A sensor can report the same altitude for a vehicle resting on a support and a vehicle hovering in free air. The second situation requires thrust throughout. Select a free body containing the vehicle, motors and propellers. In our vertical approximation, the external forces of interest are the upward reaction from the air and gravity. “Steady” requires that the derivatives of the chosen states vanish. For the altitude state this requires zero velocity. For the velocity state this requires a zero sum of forces.

Choosing a hover force as a baseline is like choosing the quiescent current in a power circuit. The operating point supplies a persistent physical quantity. Incremental equations track changes around it. Here the change of coordinates is exact because thrust already enters linearly. A normalized ESC command would need a map to physical thrust before this equation could accept it. A units check at a plant input can expose a wrong interface before you press Run.

## D. Physical interpretation

Suppose $u=-0.4$ N. With the nominal mass the propulsion system still exerts $19.22$ N upward. The weight is larger, so velocity changes in the downward direction. If the initial velocity is positive, the vehicle can continue climbing as it slows. Always describe acceleration from net force, velocity from accumulated acceleration, and altitude from accumulated velocity. These are three different observable quantities.

The ideal bench gives the actuator no memory. An imposed force step makes acceleration jump. A finite step in acceleration changes the slope of velocity and the curvature of altitude. It cannot instantaneously change velocity or altitude because its integral over a zero-duration interval is zero.

![Equal upward thrust and downward weight at hover. A 0.4 N thrust increment gives upward acceleration; arrow lengths are schematic.](../figures/reference/day08_force_balance.png)

## E. Mathematical derivation

Use $+\hat z$ upward. Write Newton's second law, evaluate it at rest, substitute the new input, then cancel the operating-point terms.

$$
m\dot v=T-mg,\qquad 0=T_0-mg,\qquad T=T_0+u.
$$

$$
m\dot v=T_0+u-mg=u,\qquad \dot z=v,\quad \dot v=u/m.
$$

Newtons divided by kilograms give metres per second squared. Integrate constant $u=U$ over elapsed time $b$ starting at $(z_i,v_i)$.

$$
v(b)-v_i=\int_0^b U/m\,dt=Ub/m,
$$

$$
z(b)-z_i=\int_0^b(v_i+Ut/m)\,dt=v_i b+Ub^2/(2m).
$$

For a step at $t_s$ from rest, use $b=\max(t-t_s,0)$. This trick describes an initially stationary system. With nonzero initial velocity include its free motion throughout the pre-step interval.

Collect the state coefficients by rows. The position derivative uses one copy of $v$, and the velocity derivative uses only the input. Thus $A=[0,1;0,0]$, $B=[0;1/m]$, $C=[1,0]$, $D=0$ for an altitude measurement. With both physical states as outputs use $C=I_2$ and a two-row zero $D$. Taking Laplace transforms at zero initial state gives $sZ=V$, $msV=U$ and $ms^2Z=U$. The altitude-to-force ratio is $Z/U=1/(ms^2)$ in m/N. Its two poles at zero explain why a steady increment produces an unbounded parabola. A bounded-input bounded-output test asks whether every bounded input has bounded output. This constant input already supplies a counterexample.

## F. Worked numerical example

Cover the last line and compute your own checkpoints. At $t=1$ s the command changes to +0.4 N. The motor is ideal, so $T=20.02$ N. From rest the acceleration is $0.4/2=0.2$ m/s². At $t=3$ s there have been two seconds of acceleration. The answers are $v=0.4$ m/s and $z=0.4$ m. At $t=6$ s, $v=1.0$ m/s and $z=2.5$ m. A value of 3.6 m would correspond to six full seconds of acceleration. That specific discrepancy is evidence about the input clock.

## G. MATLAB laboratory

Write a five-line analytical reference using an elapsed-time vector before opening `day08_baseline_review`. Predict three times, including one before the step. Run the script. It integrates the force law, passes the same held force through a physical-state `ss` model, and compares each to the constant-acceleration law. `lsim(...,'zoh')` holds a tabulated input between samples. A ramp interpolation starts changing the force before the specified edge.

Inspect `results/student/day08.csv`. At one row compute $(T-mg)/m$. Use two adjacent velocity samples away from a step to estimate the same acceleration. Explain why finite differencing exactly at a force change requires specifying left or right. Change only initial velocity to +0.3 m/s in a separate run using `simulate_vertical` and a zero force profile. Derive the new reference before evaluating the error.

**MATLAB bench listing.** Predict the altitude at the end of a delayed force step. This listing runs in base MATLAB.

```matlab
m = 2; U = 0.4; ts = 1;
t = (0:0.01:6).';
b = max(t-ts,0);          % seconds since the step
v = U*b/m;                % m/s
z = U*b.^2/(2*m);         % m
assert(abs(z(end)-2.5) < 1e-10)
disp([t(end),v(end),z(end)])
```

The three numbers are time in seconds, velocity in m/s and altitude in metres. The square acts on each elapsed-time sample.

## H. Simulink laboratory

Build Step → Gain $1/m$ → Integrator $v$ → Integrator $z$. Put 1 s, 0 N and 0.4 N into the Step time, initial and final fields. Set both integrator initial conditions to zero. Log the two integrators individually in SI units. Run variable-step ode45 to 6 s, maximum step 0.01 s, relative tolerance $10^{-8}$ and absolute tolerance $10^{-10}$. A parallel branch adding $mg$ to $u$ gives total thrust for inspection. Check $z(t)$ against the expression in E at the logger's own timestamps. Use the guide's common logging settings and save the model as `v2_day08.slx` if building manually.

## I. Exercises

1. At 2 kg find the force command required for $-0.3$ m/s² acceleration. Give both the total and increment.
2. Set $v_0=-0.2$ m/s and $z_0=1$ m. Predict the unforced state after 2 s.
3. Feed the *total* hover value into the deviation plant on paper. What specific acceleration would betray the error?

## J. Engineering interpretation

The position record alone may hide two mistakes that partially cancel, for example a low mass and a late force onset. A retained baseline includes the input, velocity, altitude and time grid. Refined plants can now be compared at the first signal where a discrepancy arises.

## K. Common mistakes and debugging

An unexpected fall at zero increment often means gravity was subtracted twice. Inspect the force sum before adjusting numerical settings. Zero altitude with the expected velocity suggests checking the connection to the position integrator. If a TF model disagrees only for nonzero initial states, write the free response separately or use physical state space.

## L. Completion gate

Produce the force diagram, state matrix and a finite maximum residual for both physical states. Target $10^{-7}$ m and $10^{-7}$ m/s on this smooth, piecewise-polynomial case. Explain why reducing the output interval cannot correct an incorrect $T_0$. Preserve the CSV and the release information.

## M. Daily notebook entry

Record your predicted $z(6)$, the time of the first nonzero acceleration, the actual two residuals and a dimensional check of the force input. Copy the assumption you think will first fail under a fast command and say which signal would show it.

## N. Suggested reading

Use Nise on time-domain models and the MathWorks `ss` and `lsim` pages to connect matrix coordinates to simulated outputs. Compare the original Day 6/7 state conventions with the bench card. See N1, M1, M2 and M8 in the source register.

<a id="day-09"></a>

# Day 9 — Drag changes what can settle

## A. Learning objectives

Add an opposing force with consistent signs, derive the time responses in two state coordinates, and determine which output can approach a constant under sustained thrust. Explain how choosing an operating range affects a drag approximation.

## B. Prerequisite recall

Sketch velocity and altitude for yesterday's constant increment. Which curve has a constant slope? If upward thrust exactly balances weight but the vehicle already has upward speed, what force could slow it? Write the units a coefficient must have when multiplying velocity to yield a force.

## C. Theory lesson

Air and a moving vehicle exchange momentum. The vertical force also depends on rotor flow and geometry. A useful first exercise represents the net velocity-dependent increment by a single coefficient. With still air, the velocity relative to the surrounding air equals the simulated vertical speed. For a drag coefficient $k_d>0$, $F_d=-k_d v$ changes direction when the direction of travel changes. Its mechanical power is $F_d v=-k_d v^2$, nonpositive on ascent and descent. That energy test checks the sign at every speed.

A common alternative for a body in flow is $F_d=-c_q|v|v$, where $c_q$ has units kg/m. Its slope away from zero is $-2c_q|v|$. Around a given nonzero speed $v_*$, subtract the steady force to obtain $\Delta F_d\simeq-2c_q|v_*|\Delta v$. At zero the slope of this particular quadratic law vanishes. A positive linear term near hover can instead be an effective description of rotor-related effects or an empirical fit over a small velocity range. The value here is illustrative. The model assumes identical effective damping on ascent and descent and a constant air reference. Strong inflow changes or high speeds need different evidence.

## D. Physical interpretation

A positive force step first accelerates the vehicle just as it did on Day 8. Drag starts at zero when velocity is zero. Each subsequent increase in velocity increases the opposing force, leaving less net force for acceleration. Once $k_d v$ equals $U$, velocity is constant. Position still accumulates that velocity. Conversely, with $U=0$ and $v>0$, the stored kinetic energy dissipates and the vehicle coasts through a finite displacement.

![Analytical response to a held 0.4 N increment for three drag coefficients. The plotted clock starts at force onset.](../figures/reference/day09_drag_response.png)

## E. Mathematical derivation

Insert drag into the total-force balance and subtract hover. For zero-state transfer functions take the transforms one line at a time.

$$
m\dot v=T-mg-k_d v=u-k_d v,\qquad m\dot v+k_d v=u.
$$

$$
(ms+k_d)V=U,\qquad V/U=1/(ms+k_d),\qquad sZ=V.
$$

$$
Z/U=\frac{1}{s(ms+k_d)}=\frac{1}{ms^2+k_d s}.
$$

Velocity per force has one pole at $-k_d/m$ and static gain $1/k_d$ in (m/s)/N. Altitude per force (m/N) adds the pole at zero. The integrator is necessary because a vehicle can coast to a new height and remain there. Both $ms^2$ and $k_d s$ have units kg/s², hence N/m. The second row of $A$ is now $[0,-k_d/m]$. Input $B$ and position output $C$ retain their previous meanings.

For a constant input the steady velocity follows from $0=U-k_d v_\infty$, so $v_\infty=U/k_d$. Define $\tau_v=m/k_d$. Subtract that steady solution to obtain $\dot w=-w/\tau_v$, where $w=v-v_\infty$. Separating variables or differentiating an exponential gives $w(b)=w(0)e^{-b/\tau_v}$. Integrate once more.

$$
v(b)=v_\infty+(v_i-v_\infty)e^{-b/\tau_v},
$$

$$
z(b)=z_i+v_\infty b+(v_i-v_\infty)\tau_v(1-e^{-b/\tau_v}).
$$

Check the zero-drag limit at fixed finite $b$ before dividing by $k_d$. For $v_i=0$, expand $1-e^{-b/\tau_v}=b/\tau_v-b^2/(2\tau_v^2)+\cdots$. Velocity tends to $(U/k_d)b/\tau_v=Ub/m$. In position the two first-order terms cancel, leaving $Ub^2/(2m)$. A direct zero-coefficient branch in code avoids a division by zero. The identity `expm1(x)` evaluates $e^x-1$ accurately for small $x$.

## F. Worked numerical example

Apply 0.4 N to the 2 kg mass with $k_d=0.8$ N s/m. The ratio $2/0.8=2.5$ s sets the velocity time scale. The terminal speed is $0.4/0.8=0.5$ m/s. One time constant after the step, $v=0.5(1-e^{-1})=0.3161$ m/s. At that instant drag is approximately $-0.2528$ N and acceleration is $0.0736$ m/s². At the end of our run ($b=5$ s), $v=0.4323$ m/s and $z=0.5[5-2.5(1-e^{-2})]=1.4192$ m. Compare these with the ideal 1.0 m/s and 2.5 m. The last velocity sample is still below terminal speed.

## G. MATLAB laboratory

Predict terminal speeds for $k_d=0.4,0.8,1.6$ N s/m. Write down which has the longest time constant. Run `day09_drag_model`. It also runs the zero-drag control case and evaluates an independent closed form on each output grid. Calculate the fraction of terminal speed attained by 6 s before comparing terminal values. Overlay the speed curves separately from the altitude curves, as the script does. Repeat one run starting at $v_0=-0.5$ m/s with $u=0$ and compare against $v_0 e^{-t/\tau_v}$. Is its initial acceleration upward or downward?

**MATLAB bench listing.** Predict the nominal drag trace and compare the entire numerical history after running project startup.

```matlab
[p,c,h,stop] = volume2_case(9);
y = simulate_vertical(p,c,h,stop);
b = max(y.t_s-1,0);  tv = p.m/p.drag;
vinf = h(end,4)/p.drag;
vExact = -vinf*expm1(-b/tv);
zExact = vinf*(b + tv*expm1(-b/tv));
assert(max(abs(y.v_mps-vExact)) < 1e-7)
assert(max(abs(y.z_m-zExact)) < 1e-7)
```

The initial force sets the acceleration. The ratio of constant force to damping sets the terminal speed. Use the separate zero-drag branch in the daily source when the coefficient is zero.

## H. Simulink laboratory

Branch the velocity integrator's output into a Gain $k_d$. Route the resulting force to the **minus** input of a Sum with the +0.4 N step on the plus input. Send net force through $1/m$ and the two integrators. Preserve the zero initial conditions, 6 s horizon and Day 8 solver. Log $z,v$ and, when diagnosing signs, the drag contribution before subtraction. Set the gain to zero for the recovery test. With $k_d=0.8$, verify the speed at 3.5 s and compare altitude against F. A Transfer Fcn comparison uses numerator `1` and denominator `[p.m p.drag 0]`. Its zero initial state matches the integrators here.

## I. Exercises

1. Derive the final coasting displacement with $U=0$, $v_i=0.3$ m/s and nominal positive drag.
2. Evaluate $F_d v$ for $v=\pm1$ m/s. Explain the sign without using a pole argument.
3. Sketch what happens on a long horizon if the drag path enters the sum with a plus sign. Identify the pole that moved.

## J. Engineering interpretation

A larger damping coefficient both reduces the terminal speed and makes it approach that lower speed faster. A shorter time constant alone says nothing about how far the vehicle travels. The amount of drag should be identified with independent data before drawing conclusions about an actual aircraft.

## K. Common mistakes and debugging

A missing trailing zero in the altitude denominator yields a speed response with the wrong output units. A velocity that grows exponentially in a free-coast experiment indicates energy is being added. An altitude that stays constant at terminal speed means that one of the integrations has been omitted.

## L. Completion gate

Reproduce the ideal run at zero drag, show $F_d v\le0$ in both directions, and bound maximum velocity and altitude residuals by $10^{-7}$ in their respective SI units. Explain the zero pole. Retain the coefficient sweep and the elapsed time used for the one-time-constant checkpoint.

## M. Daily notebook entry

Record a pair of runs with the same input and different coefficients. For each, distinguish terminal prediction, final observed velocity and displacement at 6 s. Explain in one sentence what data would determine whether this linear approximation fits a real vehicle.

## N. Suggested reading

Use Nise for first-order response, Beard and McLain for the frame used to define aerodynamic forces, and Faessler, Franchi and Scaramuzza for a research example of velocity-dependent rotor drag. Distinguish their operating regime from this one-axis illustration. See N1, B1, A1 and M1.


### Notebook bench — remove the thrust step

A constant-force run can hide a reversed drag sign for a short time. A coast-down experiment provides a sharper test. Set the actual increment and external load to zero, start at $z_0=0$, and repeat the direct-actuator experiment with opposite initial velocities. Keep $m=2$ kg and $k_d=0.8$ N s/m. Now the stored kinetic energy supplies the motion.

|Initial velocity (m/s)|Predicted acceleration at release (m/s²)|Velocity after 2.5 s (m/s)|Limiting displacement (m)|
|---|---:|---:|---:|
|+0.5|−0.2|+0.184|+1.25|
|−0.5|+0.2|−0.184|−1.25|

To obtain each prediction, first divide the unloaded force equation by mass. This gives a velocity decay rate of $k_d/m=0.4$ per second. After one time constant the velocity is the initial value divided by Euler's number. The area under the velocity curve gives the final displacement $m v_0/k_d$. Change only the initial-velocity field between runs. In each run compare the sign of acceleration at release, velocity after one time constant, and the displacement approached over a longer interval. Label the last measured displacement with the simulated stopping time.

**Notebook question.** Both cases lose kinetic energy. Explain why their final displacements have opposite signs and why the vehicle can come nearly to rest away from its starting altitude.

<a id="day-10"></a>

# Day 10 — The force takes time to develop

## A. Learning objectives

Separate a requested increment from an actual increment, derive a first-order response from a rate law, and cascade actuator and vehicle models with the intermediate signal still visible.

## B. Prerequisite recall

What gives the speed response on Day 9 an exponential shape? Which force in Newton's law must be physically present at that instant? At the exact instant of a step, can a state stored in an integrator change discontinuously under a bounded input?

## C. Theory lesson

An ESC applies electrical drive to a motor. Winding current produces torque, rotor inertia resists a change in angular speed, and changing rotor speed changes propeller thrust. A local static approximation sometimes writes a single propeller's thrust as $b_\omega\omega^2$ over a specified range. At a nonzero hover speed its incremental slope would be $2b_\omega\omega_0$. Neither the slope nor a command-to-speed map is given here. A controller interface expressed in newtons lets us study aggregate force response without manufacturing a throttle calibration.

Our first approximation says the *rate* of change of actual thrust is proportional to the difference between requested feasible thrust and current thrust. A large mismatch produces a fast initial change. As the mismatch shrinks, so does the rate. Its proportionality constant has units s⁻¹. The inverse of that constant is the time constant $\tau_m$. The response starts immediately with finite slope. A pure transport delay, by contrast, holds the old response for a definite dead time. If test data showed both features, one possible model would include a delay followed by a lag. Here only lag is included.

## D. Physical interpretation

On Day 9 the commanded force reached the vehicle directly. Now two independent energy-storage effects matter. Vehicle inertia introduces a velocity state. The actuator approximation introduces a force state. A bench test of force against time can distinguish the actuator lag even when altitude, which integrates twice, changes almost imperceptibly. A single symmetrical lag omits different acceleration/deceleration time constants, detailed BLDC electrical dynamics, propeller aerodynamics, command nonlinearities, battery voltage and individual motor allocation.

![Analytical force buildup following a 0.4 N command. The dots mark one time constant on each curve.](../figures/reference/day10_motor_step.png)

## E. Mathematical derivation

Let the feasible total command be $T_c$ and actual total be $T$. Start from $\tau_m\dot T=T_c-T$. The hover operating point is constant. Substitute $T=T_0+u$ and $T_c=T_0+u_\ell$, giving

$$
\tau_m \dot u=(T_0+u_\ell)-(T_0+u)=u_\ell-u.
$$

Today no limit acts, so $u_\ell=u_c$. Each term is a force, including $\tau_m\dot u$ in s·N/s. For $u(0)=0$, transform the derivative and gather $U$ terms.

$$
\tau_m sU=U_c-U,\qquad (1+\tau_m s)U=U_c,\qquad G_m=U/U_c=1/(1+\tau_m s).
$$

This force-to-force transfer has unit DC gain and one pole $-1/\tau_m$. For a constant target $U_*$, let $w=u-U_*$. Then $\dot w=-w/\tau_m$ and $u(b)=U_*+(u_i-U_*)e^{-b/\tau_m}$. At one time constant the remaining mismatch is $e^{-1}$ of its initial magnitude.

The vehicle still sees *actual* $u$. If initial deviations vanish, $Z=G_v U$ and $U=G_m U_c$. Substitute to obtain

$$
Z/U_c=G_mG_v=\frac{1}{(1+\tau_m s)s(ms+k_d)}.
$$

The poles are $0,-k_d/m,-1/\tau_m$. The original pole at zero still allows altitude to grow without bound under a constant positive command. The product has units m/N. An external force added at the vehicle bypasses $G_m$ and goes through $G_v$ alone. This location matters again on Day 14.

In physical states $[z,v,u]^T$ the derivative rows are $v$, $(-k_d v+u+d)/m$ and $(u_c-u)/\tau_m$. Each state has its own units. Two inputs, $u_c$ and $d$, are needed if the load is allowed to vary independently. The matrix form is collected in the derivations appendix.

## F. Worked numerical example

For $\tau_m=0.15$ s the pole is $-6.667$ s⁻¹. A 0.4 N increment at 1 s yields an initial thrust slope of $0.4/0.15=2.667$ N/s. At 1.15 s, $u=0.25285$ N and $T=19.87285$ N. At 1.45 s the fraction is $1-e^{-3}=95.02\%$. The vehicle acceleration at onset is zero because actual thrust still balances weight and initial velocity is zero. Immediately afterward its rate of change starts at $2.667/2=1.333$ m/s³. Doubling $\tau_m$ halves the initial thrust slope and doubles the time needed for a given fraction.

## G. MATLAB laboratory

Draw $u_c,u$ on the same axis and predict $z$ for direct, 0.15 s and 0.30 s actuators. Run `day10_motor_dynamics`. It checks the actual increment against the exponential and checks altitude against the combined transfer function with a held input. Read the CSV at $t=1.15$ s. Compare the error in actual force there with the error in commanded force and explain which drives acceleration. If changing the time constant moves the steady-force level, inspect the actuator numerator and denominator order. In a local exercise extend the run so you can observe that all three reach approximately the same late-time speed.

**MATLAB bench listing.** Compute the isolated actuator checkpoint and compare altitude with the series plant. The transfer functions use Control System Toolbox.

```matlab
[p,c,h,stop] = volume2_case(10);
y = simulate_vertical(p,c,h,stop);
Gm = tf(1,[p.tau 1]);
Gv = tf(1,[p.m p.drag 0]);
zSeries = lsim(Gm*Gv,y.ff_N,y.t_s,'zoh');
assert(max(abs(zSeries-y.z_m)) < 1e-6)
uAtTau = h(end,4)*(1-exp(-1));  % N
disp(uAtTau)
```

Supply the commanded increment to the series model. Feeding the already lagged actual force into the series model would count the lag twice.

## H. Simulink laboratory

Insert a Sum, Gain `1/p.tau` and Integrator with IC `p.u0` in front of the drag vehicle. Feed $u_\ell$ to the positive sum input and the integrator output $u$ to the negative input. Send $u$ to the vehicle's positive force port. Log both command and actual increment. Alternatively use a Transfer Fcn with numerator `1` and denominator `[p.tau 1]` for the zero-state actuator. Use the same ode45 settings as Day 9. Plot $u$ alongside the predicted exponential. A zero-time-constant test must bypass this dynamic block with a wire. Dividing by zero does not represent an instant actuator.

## I. Exercises

1. What fraction of the target has been reached after two time constants? At what elapsed time will it reach 90%?
2. If a 0.4 N steady increment is suddenly commanded back to zero, predict actual force after 0.15 s.
3. Mark the input path for a downward force imposed directly on the vehicle. Which transfer factor would you omit on this path?

## J. Engineering interpretation

Identical final thrust can conceal different transient force deficits. The integral of the force deficit is a lost impulse. With zero drag, the asymptotic velocity deficit relative to an ideal actuator after a positive step is $U_*\tau_m/m$. Integrate $U_*e^{-b/\tau_m}/m$ to see why. Even a fast motor has a visible effect when a controller changes the requested force frequently.

## K. Common mistakes and debugging

If you see a jump on the logged actual-thrust curve, follow its wire upstream. The signal may be a command. A force response that grows as a ramp suggests the negative feedback from the actuator state is missing. An extra subtraction of $mg$ after the actuator creates a spurious descent at startup.

## L. Completion gate

Show $63.21\%$ buildup at one time constant, recover the direct-actuator comparison by bypassing the lag, and identify all three poles by physical origin. The force-law tolerance is $10^{-7}$ N, and the cascaded altitude comparison uses $10^{-6}$ m. Include a sketch explaining why a lag and a dead time look different at onset.

## M. Daily notebook entry

Record the three signal names at the cascade interfaces, the force checkpoints for both motor time constants and the chosen initial actuator state. Include one observation you could use to reject a one-time-constant model.

## N. Suggested reading

Use N1 on first-order systems. Eschmann, Albani and Loianno illustrate how model identification can separate a thrust curve and a time constant. Inspect their definition of motor delay before comparing it with the lag in this lab. See A2, M1, M8 and M10.

<a id="day-11"></a>

# Day 11 — Limits, feasibility and integral memory

## A. Learning objectives

Translate total-thrust limits to operating-point coordinates. Place the limit in the command path, demonstrate windup in a controlled simulation and explain why an anti-windup correction has a particular sign.

## B. Prerequisite recall

Can a negative thrust *increment* still correspond to upward total thrust? What is the largest upward increment if the mechanism can produce 22 N and is already producing 19.62 N? Before closing any loop, sketch the response to a request of +5 N using yesterday's model.

## C. Theory lesson

A mathematical controller can return any real number. A physical actuator has a finite range. We model this by replacing the request with the nearest feasible value whenever it lies outside the allowed interval. This memoryless limiter is followed by the actuator lag. Its output can change at once while the force state remains continuous. A limit is a nonlinearity. Doubling a large request need not double either the limited command or altitude response, so a global transfer function cannot describe this bench.

To see a second consequence we use an altitude-error accumulator as a supplied instrument. Feedback here means that the controller compares a target height with measured height and uses the difference to request force. A proportional branch requests more upward force when the target is higher. An integral branch stores a force adjustment that grows while the error persists. A velocity-sensitive branch brakes motion. The complete tuning derivation is on Day 13. Today compare the *same* controller with and without a correction to its memory. This leaves the plant and the requested profile identical.

## D. Physical interpretation

Imagine the demand is high and you keep tallying how far below the requested height you are. Even if the actuator already commands maximum force, your tally keeps increasing. Later the target falls, but the old tally continues to request upward force. This is integrator windup. The condition that matters is simultaneous persistent error and an inability to apply the requested actuator input. A clipped actuator used by itself has no error integrator to wind up.

![The same physical force interval in total and hover-relative coordinates. The zero-increment point lies close to the upper limit.](../figures/reference/day11_thrust_limits.png)

## E. Mathematical derivation

Start with the achievable total-thrust interval. Subtract the same $mg$ from all three parts of the inequality. Define $L=T_{\min}-mg$ and $H=T_{\max}-mg$.

$$
T_{\min}\le T\le T_{\max}\ \Longrightarrow\ L\le T-mg=u\le H.
$$

$$
u_\ell=\min(H,\max(L,u_c)),\qquad \tau_m\dot u=u_\ell-u.
$$

If $u=H$, its derivative is $(u_\ell-H)/\tau_m\le0$. At $u=L$ its derivative is nonnegative. Starting inside the interval, the continuous force state therefore stays inside. This argument requires a positive time constant. With a direct actuator $u=u_\ell$ is bounded algebraically. A steady hover is feasible only when $T_{\min}\le mg\le T_{\max}$. At equality the reserve in one direction vanishes.

Let $I$ be the integral contribution in **newtons**. With $e=r-z$ metres, $\dot I=K_i e$ has units N/s. Back-calculation adds a correction proportional to the portion of the request the limiter could not pass.

$$
\dot I=K_i e+K_{aw}(u_\ell-u_c),\qquad K_{aw}=1/T_t.
$$

If $u_c>H$, the added term is negative and unwinds excessive upward command. If $u_c<L$, the sign reverses. Within the limits it vanishes. $T_t$ in seconds sets how quickly the memory responds to this mismatch. Our example uses 0.5 s, longer than the 0.15 s motor time scale and shorter than the main position transient. This is a design choice to test. Using actual $u$ in that subtraction would also react to ordinary motor lag in an unsaturated manoeuvre. Conditional integration is another approach: freeze the error-driven accumulation when it pushes further into an active limit, resume it when it would take the request back inside.

## F. Worked numerical examples

At 2 kg the permitted increment is $[-19.62,2.38]$ N. A +5 N step requests 24.62 N total, clips to 22 N total and, after 0.15 s, yields $u=2.38(1-e^{-1})=1.5044$ N. Initially, from rest, the direct actuator's largest possible upward acceleration would be $2.38/2=1.19$ m/s². A lagged actuator starting at hover initially supplies zero net force.

With the same 22 N ceiling and a mass of 2.2 kg, hover needs $21.582$ N and the upward reserve falls to $0.418$ N. At 2.3 kg even a stationary hover against gravity cannot be sustained. Changing mass changes both force-to-acceleration scaling and the feasible increment interval.

For the four-metre stress reference, the supplied $K_p=4.512$ N/m produces $u_c=18.048$ N at onset. $I=0$, the vehicle is stationary, and $K_i e=1.152(4)=4.608$ N/s. Back-calculation adds $2(2.38-18.048)=-31.336$ N/s. The initial net $\dot I=-26.728$ N/s demonstrates how an integrator can decrease even during positive tracking error.

## G. MATLAB laboratory

First use the isolated 5 N bench in `day11_actuator_saturation`. Check requested, limited and actual forces at 1.15 s. Next sketch the integral contribution just before and just after a four-metre reference returns to zero at 5 s. Run the closed-loop experiment and compare (i) no limits, (ii) limits with $K_{aw}=0$, and (iii) limits with $K_{aw}=2$ s⁻¹. Record $I(5)$, altitude at release, maximum altitude and largest requested increment. Which of those quantities could actually be constrained by the actuator specification? Compare your evidence to the reference figure after recording it.

![Reference simulation of integral force and altitude during the four-metre command and release](../figures/reference/day11_windup.png)

**MATLAB bench listing.** Open two copies of the same experiment in memory and change only the anti-windup gain.

```matlab
[p,c,h,stop] = volume2_case(11);
corrected = simulate_vertical(p,c,h,stop);
c.kaw = 0;
windup = simulate_vertical(p,c,h,stop);
i = find(corrected.t_s >= 5,1,'first');
disp([windup.I_N(i), corrected.I_N(i)])
headroom = [p.Tmin p.Tmax] - p.m*p.g;
disp(headroom)
```

Read the first pair in newtons of stored integral force at release. The second pair contains the two feasible thrust increments. Only the correction has been changed.

## H. Simulink laboratory

Place Saturation between raw request and lag. Use limits `p.Tmin-p.m*p.g` and `p.Tmax-p.m*p.g`. For the isolated bench connect a +5 N step and disable the feedback branches. For the altitude experiment use the manual PID circuit in the construction guide, with $r=4$ m from 1 to 5 s, $d=0$ and zero initial states. Feed the difference of limited and raw request through `c.kaw` to the **input** of the integral-force Integrator. At 24 s inspect $I,u_c,u_\ell,u,z$. Set `c.kaw=0` in a second run, preserving all else. The default model generated for Day 11 is the corrected loop. Use the guide's override recipe to obtain both comparison runs and the open bench.

## I. Exercises

1. Derive the mass interval allowing static hover for $T_{\min}=2$ N and $T_{\max}=22$ N.
2. An upper-clipped command has $e=0.2$ m, $u_c=3$ N and $H=2.38$ N. Calculate $\dot I$ with and without the correction.
3. If you instead limited altitude to a maximum value, which physical constraint would that implement? Could the commanded thrust still exceed 22 N total?

## J. Engineering interpretation

The stress experiment is intentionally demanding. Compare when the integral changes sign and how quickly the vehicle can shed velocity after the reference drops. Recovery depends on both the stored force and the altitude/velocity reached at release. Anti-windup can trade a slower initial rise for less overshoot. It cannot make an infeasible force available.

## K. Common mistakes and debugging

If both force traces clip at ±22 N around hover, total and incremental bounds have been mixed. An actual force that momentarily differs from the limit is expected during lag buildup. Windup corrections that drive the integrator *further* into the upper limit usually indicate a reversed subtraction. Check the signed mismatch at the first saturated sample.

## L. Completion gate

Provide a feasibility calculation, the force-bound invariance argument, three stress traces and one numerical result that discriminates windup from simple force clipping. Recover the unconstrained response with inactive limits. Verify the isolated step force against its exponential within $10^{-7}$ N.

## M. Daily notebook entry

Record the absolute thrust rating, derived increment limits and mass together. Tabulate $I(5)$ and $z(5)$ for the two constrained cases. Explain the direction of the first correction and whether your result justifies a general claim about the best anti-windup setting.

## N. Suggested reading

Read MathWorks on Saturation and its anti-windup example, especially the feedback of a saturated minus unsaturated output. Use the two-degree-of-freedom block's parameter documentation when matching conventions. See M11–M14.

<a id="day-12"></a>

# Day 12 — Close the altitude loop

## A. Learning objectives

Construct and reduce a negative-feedback loop, distinguish a reference from a force disturbance, and show why an open-loop input can hit a nominal altitude yet drift under an unknown load.

## B. Prerequisite recall

Can the drag plant remain at any constant altitude with zero increment? Does it know which altitude you want? Sketch two possible paths by which a force could reach the mass. Which of those paths originates outside the actuator?

## C. Theory lesson

An open-loop strategy computes a force history in advance. Its design may use excellent physics, yet once started it applies that history regardless of the measured output. Feedback adds a measurement and a comparison. A reference specifies the desired output in metres. A sensor produces $y$, here a perfect instantaneous copy of $z$. A summing junction forms $e=r-y$ and a controller turns this error into a request in newtons. A positive gain means that a vehicle measured too low receives an increased upward command. That is negative feedback because the resulting rise reduces the original error.

The block labelled “plant” depends on the chosen pair of input and output ports. From commanded force to altitude it contains both actuator and vehicle. From a load force acting on the mass to altitude it contains the vehicle dynamics alone. Label the two ports before applying any block-diagram formula. The following signal-flow sketch also locates the limiter introduced yesterday.

![Altitude feedback and the two force paths. The external load enters after the actuator. On Day 12 the limit and actuator are bypassed.](../figures/reference/day12_feedback_path.png)

Here all feedback measurements are noiseless. Unity feedback means a measurement gain of one in a common coordinate system. A sensor returning centimetres would require a conversion before this summing junction.

## D. Physical interpretation

A proportional law $u_c=K_p(r-z)$ acts like a spring whose equilibrium height follows the reference. Displacement from equilibrium creates restoring force. In the direct drag plant $k_d v$ plays the role of a damper. Without any damping, a proportional correction accelerates the mass through the desired height. The sign of feedback alone says little about how quickly oscillation decays. Today's lesson temporarily uses the direct actuator, no saturation and a proportional controller to make this point analytically testable.

## E. Mathematical derivation

Denote the controller transfer by $C$, actuator by $G_m$, and vehicle by $G_v$. Put $G=G_mG_v$ for the linear loop and use zero initial deviations. First set $d=0$. Then $E=R-Z$, $U_c=CE$ and $Z=GU_c$. Substitute and bring the output terms together.

$$
Z=GC(R-Z)=GCR-GCZ,\quad (1+GC)Z=GCR,
$$

$$
T_r(s)=Z/R=\frac{CG}{1+CG},\qquad S(s)=E/R=1-T_r=\frac{1}{1+CG}.
$$

$CG$ is dimensionless because metres per newton multiply newtons per metre. The characteristic equation is $1+CG=0$ after clearing denominators. Its roots govern the loop's natural modes. Check the full internal dynamics if algebra cancels factors. A left-half-plane pole has a decaying exponential; a pole on the imaginary axis can sustain oscillation. A positive real part means growth.

Now inject $d$ after the actuator. By superposition $Z=G_mG_v C(R-Z)+G_v D$. Collect terms to obtain $Z/D=G_v/(1+CG)$ at $R=0$, in m/N. A different disturbance port would change the numerator. This derivation holds while the loop is linear.

For $G_m=1$, $C=K_p$ and $G_v=1/(ms^2+k_d s)$, multiply numerator and denominator by $ms^2+k_d s$.

$$
T_r=\frac{K_p}{ms^2+k_ds+K_p},\quad
T_d=\frac{1}{ms^2+k_ds+K_p}.
$$

Direct time-domain substitution gives the same physics: $m\ddot z+k_d\dot z+K_p z=K_p r+d$. For a constant load at a settled operating point, $z_\infty=r+d/K_p$, so $e_\infty=-d/K_p$. A nonzero position error provides the balancing force for proportional control. With $d=0$, positive drag and $K_p>0$, the unforced mode decays and the final position equals the constant reference. With zero drag the poles are $\pm j\sqrt{K_p/m}$ and the steady-state argument alone cannot guarantee settling.

## F. Worked numerical examples

For $K_p=2$ N/m, $m=2$ kg and $k_d=0.8$ N s/m, divide the characteristic polynomial by 2 to get $s^2+0.4s+1$. Completing the square yields $(s+0.2)^2+0.96=0$. The poles are $-0.2\pm j0.9798$ s⁻¹. The oscillation envelope decays on a 5 s scale. A downward 0.4 N sustained load ultimately leaves a positive 0.2 m error for a 1 m reference.

Design an open-loop input for the *same* one-metre displacement. Integrate the unloaded plant equation from initial to final rest: $m[v_f-v_i]+k_d[z_f-z_i]=\int u\,dt$. Both endpoint velocities vanish, so an impulse of $0.8$ N s is sufficient. A rectangular pulse of 0.8 N for one second gives that impulse; the vehicle coasts to its final height after the pulse. Under a sustained $d=-0.4$ N it instead tends to a downward speed of $-0.4/0.8=-0.5$ m/s when the command is zero. Its position keeps drifting.

## G. MATLAB laboratory

Predict both controlled and open-loop heights long after the load starts. Run `day12_feedback_control`. Inspect the time from 1 to 20 s before drawing conclusions about disturbance rejection. The command pulse is predetermined, while the P experiment changes force continuously with the measured error. The two tests share a one-metre reference, force disturbance, physical plant and initial state. Their command traces should differ. Explain why forcing identical control effort would defeat this comparison. The script uses `feedback(Kp*G,1)` for reference tracking and `feedback(G,Kp)` for the force path. Compare the sum of their simulated responses with integrated Newtonian motion.

**MATLAB bench listing.** Create separate linear paths for a reference in metres and an external load in newtons.

```matlab
[p,c,h,stop] = volume2_case(12);
y = simulate_vertical(p,c,h,stop);
Gv = tf(1,[p.m p.drag 0]);
Tr = feedback(c.kp*Gv,1);
Td = feedback(Gv,c.kp);
zRef = lsim(Tr,y.r_m,y.t_s,'zoh');
zLoad = lsim(Td,y.d_N,y.t_s,'zoh');
assert(max(abs(zRef+zLoad-y.z_m)) < 1e-6)
```

Superposition is valid here because the actuator is direct, saturation is disabled and feedback is proportional. The capstone uses loaded/clean pairs to evaluate the nonlinear case.

## H. Simulink laboratory

Connect reference Step (1 m at 1 s) to the positive port of an error Sum. Route altitude to its negative port. Feed Gain `2` N/m into the direct vehicle; add a second Step, $-0.4$ N at 20 s, at the force summing junction. Simulate to 45 s. For the open-loop case disconnect the controller and add two force Steps: +0.8 N at 1 s and −0.8 N at 2 s. Keep the load wired. Log $z,d,u_c$. Both models start from rest. Compare the two late-time predictions from F and the exact closed-loop formula in the verification appendix at logged times.

## I. Exercises

1. Halve $K_p$. What are the expected steady altitude and error under the same downward force?
2. Reverse the sign at the altitude feedback port on paper, then derive the new characteristic polynomial. How many positive real roots does it have?
3. With $d=0$, halve the actual drag in the open-loop test while retaining the precomputed pulse. Where will the vehicle end up?

## J. Engineering interpretation

The open-loop trajectory may perform well when its calibration matches the plant. Feedback supplies an error-dependent restoring force when the plant or the environment departs from the prediction. In this example the P controller bounds the altitude error under constant load. Eliminating the residual requires storing a nonzero compensating force even at zero error.

## K. Common mistakes and debugging

If a 1 m reference enters the vehicle directly, check the units at the connection. If the open-loop branch responds to an unexpected load by changing its command, it still contains a feedback path. A stable but oscillatory plot can agree with the pole calculation. Waiting for an arbitrary last sample to “look right” is a poor settling test.

## L. Completion gate

Derive both closed-loop paths and check their units. Show the closed-loop numerical trace agrees with its independent forced-oscillator solution. Explain the sign of the load offset and why the open-loop final height ceases to exist with the load applied. Include your diagram and the recorded late-time values.

## M. Daily notebook entry

Record the reference, feedforward pulse area and time of the load onset. Compare the predicted pole decay rate with the spacing and shrinking amplitude of measured peaks. Record one statement that depends on the load being a force at the vehicle input.

## N. Suggested reading

Use N1 on block reduction, stability and steady-state errors. Read the MathWorks `feedback` examples and identify which signal is returned by unity feedback. Compare a textbook autopilot diagram with this one-axis loop in B1. See M3, M8 and A3.

<a id="day-13"></a>

# Day 13 — Design and test a PID altitude controller

## A. Learning objectives

Obtain gains from a desired characteristic polynomial, distinguish derivative-on-error from derivative-on-measurement, realize a filtered derivative without differentiating a sampled step, and test the same gains against a more demanding plant.

## B. Prerequisite recall

Why did proportional feedback on the ideal mass oscillate? Under Day 12's permanent downward load, what upward increment must the controller store if the final tracking error is to be zero? Which lab signal can jump when the reference changes?

## C. Theory lesson

A controller needs three kinds of information. Present position error suggests a restoring force. Error accumulated over time suggests that a persistent load or bias needs compensation. The rate at which altitude is changing warns that the vehicle may pass through its target with considerable velocity. The three actions have different units before weighting, so they cannot be added directly.

For a textbook PID acting on a single error signal, $u_c=K_p e+K_i\int e\,dt+K_D\dot e$. With zero controller memory its Laplace form is $C_e=U_c/E=K_p+K_i/s+K_Ds$. A nonzero $K_i$ contributes a pole at zero. The ideal derivative grows in magnitude with frequency and makes the unfiltered controller improper as a standalone input/output model. In the ideal design calculation it supplies damping. In an implementation we choose which signal to differentiate and limit its bandwidth. We write $K_D$ for the controller derivative gain, `c.kv` in code, and $k_d$ for the plant's drag coefficient, `p.drag`.

With a step in $r$, $\dot e=\dot r-\dot z$ contains an impulse, even if the vehicle is motionless. This is derivative kick. Acting on measured altitude alone gives $-K_D\dot z$ and still opposes vehicle motion. A filter further limits high-frequency gain. Sensor noise and real sampling would matter in a physical implementation; the present sensor is ideal.

## D. Physical interpretation

A proportional gain in N/m resembles a spring stiffness. A derivative gain in N s/m supplies a braking force that changes sign with the direction of motion. An integral gain in N/(m s) makes one metre of error sustained for one second change the integral *force* by $K_i$ newtons. The gravity operating point still supplies $mg$. At a new stationary height with no external load, the required steady increment is zero. With a steady downward force of 1 N the required increment is +1 N. With integral action a stable, feasible loop can store this value while $e=0$.

For a fixed reference, ideal PD on the ideal plant gives $m\ddot z+K_D\dot z+K_p z=K_p r$. This explains damping before introducing a third-order polynomial. Pure PI on the ideal mass yields $ms^3+K_p s+K_i$ with no $s^2$ term. For positive gains the sum of the roots is zero, which rules out all roots having strictly negative real parts. Integral action alone is a poor cure for missing damping here.

![The manual controller sums restoring force and integral force and subtracts filtered velocity feedback. Back-calculation enters the integral-force rate. Feedforward is zero in the illustrated PID runs.](../figures/reference/day13_pid_branches.png)

## E. Mathematical derivation

Design first on the ideal, direct, unsaturated 2 kg plant. For pole matching, set the reference and external load to zero. Write the force law as $m\ddot z=-K_p z+I-K_D\dot z$, where $\dot I=-K_i z$. Differentiate once, substitute $\dot I$, and group derivatives.

$$
m z^{(3)}+K_D\ddot z+K_p\dot z+K_i z=0,\qquad
s^3+(K_D/m)s^2+(K_p/m)s+K_i/m=0.
$$

This polynomial describes the same homogeneous motion for derivative-on-error and derivative-on-measurement. Their reference numerators differ. For example, with an ideal derivative on measurement, differentiate the forced equation to obtain numerator $K_p s+K_i$ from $r$ to $z$. Derivative on error adds $K_Ds^2$ in that numerator. Closed-loop poles alone cannot determine overshoot for these two reference paths.

Choose a desired damped pair with natural frequency $\omega_n$ (s⁻¹) and damping ratio $\zeta$ (dimensionless). The roots of $s^2+2\zeta\omega_n s+\omega_n^2$ have real part $-\zeta\omega_n$ when $0<\zeta<1$. Introduce a third real pole $-\alpha$ for the third state. These are design targets, not observed frequencies. Multiply the factors explicitly.

$$
(s+\alpha)(s^2+2\zeta\omega_n s+\omega_n^2)
=s^3+(2\zeta\omega_n+\alpha)s^2+(\omega_n^2+2\zeta\omega_n\alpha)s+\alpha\omega_n^2.
$$

Match like powers to obtain $K_D=m(2\zeta\omega_n+\alpha)$, $K_p=m(\omega_n^2+2\zeta\omega_n\alpha)$ and $K_i=m\alpha\omega_n^2$. The coefficients scale as kg/s, kg/s² and kg/s³, respectively. Written in force and displacement units these are N s/m, N/m and N/(m s). Positive gains alone do not prove stability of a general cubic. For this ideal polynomial the strict cubic Routh condition in addition to positive coefficients is $K_D K_p>m K_i$. Multiplying stable desired factors satisfies it by construction.

To implement a filtered derivative, store a filtered copy $q$ of altitude. Choose $T_f\dot q=z-q$. Then $\dot q=(z-q)/T_f$ approximates the measured slope without differentiating the reference.

$$
Q/Z=1/(1+T_fs),\qquad \mathcal L\{\dot q\}/Z=sQ/Z=s/(1+T_fs).
$$

The derivative transform uses zero initial deviations. Both paths have a pole at $-1/T_f$; the second has a zero at the origin and bounded high-frequency magnitude $1/T_f$. Use $q(0)=z(0)$ so a stationary nonzero initial altitude produces no false derivative. The implemented force law is

$$
u_c=K_p(r-z)+I-K_D(z-q)/T_f,\quad \dot I=K_i(r-z)+K_{aw}(u_\ell-u_c).
$$

In the unsaturated case define $C_r=K_p+K_i/s$ and $C_y=C_r+K_D s/(1+T_f s)$. The request is $C_r R-C_y Z$ in transform coordinates. With $Z=GU_c$, carry $GC_y Z$ to the left to obtain $Z/R=GC_r/(1+GC_y)$. $C_r$ has a pole at zero; $C_y$ adds the filter pole. For the refined plant the feedback characteristic equation also contains the actuator pole and drag dynamics. Evaluate its roots again. A two-degree-of-freedom controller here means the reference and measurement have different derivative weights.

## F. Worked numerical examples

Choose $\zeta=0.85$ for appreciable nominal damping, $\omega_n=1.2$ s⁻¹ for a seconds-scale response and $\alpha=0.4$ s⁻¹ for a slower integral mode. At 2 kg, $2\zeta\omega_n=2.04$, $\omega_n^2=1.44$ and $2\zeta\omega_n\alpha=0.816$. Therefore $K_D=2(2.04+0.4)=4.88$, $K_p=2(1.44+0.816)=4.512$, $K_i=2(0.4)(1.44)=1.152$ in the units above. The target pair is $-1.02\pm j0.6321$ s⁻¹ and the real target pole is $-0.4$ s⁻¹.

Select $T_f=0.06$ s, which gives a 16.67 s⁻¹ filter pole magnitude, well above the target pair's frequency. For the 1 m step, the derivative-on-measurement command starts at 4.512 N. A filtered derivative on the error produces an additional initial $4.88/0.06=81.33$ N for the same step. The presence of a filter makes that kick finite; selecting its input removes the reference contribution. With nominal lag and drag, the refined linear poles are approximately $-18.03$, $-2.353\pm j2.653$, $-0.501\pm j0.178$ s⁻¹. Actual damping and forced-response peaks must be evaluated on this model.

## G. MATLAB laboratory

Write the coefficient match and predict how scaling every desired pole rate by 1.35 affects the units and magnitude of each gain. Run `day13_pid_design`. It constructs `pid(Kp,Ki,Kd,Tf)` for the measurement branch and a PI model for the reference branch. It compares the linear reference transfer function with the manual time-domain implementation. Examine two plots, first on the ideal vehicle, then on the refined linear plant, with limits disabled in both. Compare the recorded rightmost pole, percent overshoot and peak request for scales 0.75, 1 and 1.35. Record whether each request would fit Day 11's limits.

For an optional software-designed benchmark use `[candidate,info]=pidtune(G,'PIDF')` in the final linear-plant workspace. Record its crossover and internal stability. Reconstruct the corresponding measurement/reference paths before judging tracking. A change of tuning method does not make a change of derivative architecture disappear.

![Reference simulation of both plant gain sweeps and their unconstrained force requests](../figures/reference/day13_gain_sweep.png)

**MATLAB bench listing.** Check a filtered design on the refined linear plant, retaining separate reference and measurement weights.

```matlab
[p,c,h,stop] = volume2_case(13);
s = tf('s');
G = 1/((p.tau*s+1)*(p.m*s^2+p.drag*s));
Cy = pid(c.kp,c.ki,c.kv,c.Tf);
Cr = pid(c.kp,c.ki);
Tr = minreal(Cr*feedback(G,Cy),1e-7);
poles = pole(feedback(G*Cy,1));
assert(all(real(poles)<0))
y = simulate_vertical(p,c,h,stop);
zTF = lsim(Tr,y.r_m,y.t_s,'zoh');
assert(max(abs(zTF-y.z_m)) < 1e-5)
```

The return path includes derivative action. The reference path includes proportional and integral action. Replacing both paths by one PID changes the response to a step.

## H. Simulink laboratory

Build the manual P, I and filtered-measurement D paths as in the guide. Next place a **PID Controller** block in continuous, parallel PID form on $e$. Use `P=c.kp`, `I=c.ki`, `D=c.kv` and filter coefficient `N=1/c.Tf`. Feed its output to a logger. Add a **PID Controller (2DOF)** with $r,y$ on separate inputs, $b=1,c=0$ as setpoint weights, the same gains and zero integrator/filter IC. Feed it the same trajectory as the manual controller. The supplied model uses the manual output to close the loop and logs both block outputs. Compare the two-degree-of-freedom output with $u_c$ and measure the one-degree-of-freedom kick. Then use the 2DOF output as the sole plant drive in a separate copy and check the same altitude history. Run to 18 s without limits. Repeat with the ideal vehicle by bypassing the actuator and zeroing the drag.

## I. Exercises

1. Derive the gains at scale 0.75 without expanding the polynomial again. Check against the script.
2. Find the needed steady integral force for a permanent $d=-0.6$ N with zero error. State the feasibility condition.
3. Explain why $N$ in the Simulink block is the reciprocal of $T_f$ for the continuous parallel filter used here. What happens to the high-frequency derivative gain if $T_f$ is halved?

## J. Engineering interpretation

A faster target can increase force demand faster than it improves tracking. The control design therefore needs two checks: nominal stability and physically available force. The filtered and lagged plant is fifth order, so the familiar second-order overshoot formula is insufficient for this forced response. A candidate with acceptable pole locations can still have excessive overshoot or sustained clipping.

## K. Common mistakes and debugging

When only the first sample has a large discrepancy, inspect derivative weighting and initial filtered altitude. When oscillation changes in every case, inspect units of $N$ and whether you chose parallel or ideal form. A zero pole introduced by naive transfer-function division can be an algebraic cancellation; check the actual state dynamics and the reduced reference map separately.

## L. Completion gate

Give a hand derivation of gains and their units, a record of all six plant/gain combinations, and one example where pole information needs interpretation alongside control effort. On each linear case the integrated and transfer-function altitude histories should agree within $10^{-5}$ m. Demonstrate agreement between manual and 2DOF commands, and explain the deliberate difference in the ordinary PID probe.

## M. Daily notebook entry

Record chosen target rates, gains, derivative input, $T_f$, $K_{aw}$ and limit status. Include your rationale for keeping or changing one setting. Cite a measured simulated quantity and a physical constraint in the same sentence.

## N. Suggested reading

Read N1 on transient response and stability, M4–M6 on parallel gains and tuning, M11–M12 on controller architecture, and A3 on a published altitude-control application. Use the latter to identify what would have to be calibrated before a simulation gain could be considered for hardware.

<a id="day-14"></a>

# Day 14 — Can you defend the altitude-control experiment?

## A. Learning objectives

Make a fair comparison across model refinements, measure tracking and force demand with explicit definitions, isolate the effect of a disturbance, and make a verification claim another engineer can reproduce.

## B. Prerequisite recall

Draw separate arrows for $u_c,u_\ell,u$ and $d$. Which of them can jump at 1 s with a lagged actuator? At what force port should a downward load be added? Which signal would tell you whether the command was clipped during an apparently smooth altitude response? Write a prediction for each before reading the reference outcomes.

## C. Theory lesson

A reference step asks whether a loop can move to a new height and come to rest there. A disturbance test asks how far a load displaces the same controlled vehicle from the trajectory it would otherwise have followed. They answer different questions. If a step response has residual settling motion when the load starts, subtracting the target height mixes that motion with the load response. Give each model a clean twin with identical settings and zero disturbance. The difference in altitude isolates the causal effect of the applied load for this particular test. In a nonlinear system that difference can depend on the trajectory and size of the disturbance.

Keep the order of the model changes fixed. Begin with the ideal mass, add drag, add the actuator lag, then enable the limits with back-calculation. Each row differs from its predecessor by one physical feature. The correction becomes active only when clipping creates a mismatch. The full versus ideal comparison measures their combined effect. Compare adjacent rows to attribute a change more narrowly. Identical numerical parameters for the controller include derivative filtering in every row. “Ideal” describes the vehicle and actuator in the first row.

## D. Physical interpretation

At the first reference edge a direct actuator can realize the entire proportional request. The lagged actuator still produces hover thrust at that instant. In the limited case even its target cannot exceed +2.38 N. These cases can have the same $z(1)$ and $v(1)$ and then diverge. At 12 s the load acts directly on the mass. The immediate change in acceleration is $\Delta d/m=-1/2=-0.5$ m/s². At this instant a continuous altitude signal contains no jump alerting the controller. Corrective thrust develops from the subsequent motion and accumulated error.

![Reference and load schedules for the loaded and clean capstone runs. Disturbance recovery is timed from removal at 16 s.](../figures/reference/day14_event_schedule.png)

## E. Mathematical derivation and measurement rules

Use the full controller from Day 13 and $\dot z=v$, $m\dot v=u+d-k_d v$, $\tau_m\dot u=u_\ell-u$. Start all physical states and controller memory at nominal hover. Use $r=0$ before 1 s then $r=1$ m; apply $d=-1$ N on $[12,16)$ s and zero elsewhere. Stop at 30 s. Record every 0.01 s. The time grid is shared even when internal solver steps differ.

A 1 m step has 10% and 90% levels of 0.1 and 0.9 m. If their first sample crossing times are $t_{10}$ and $t_{90}$, rise time is $t_{90}-t_{10}$. For a general nonzero step of amplitude $\Delta r$ use the normalized progress $(z-z_{\mathrm{initial}})/\Delta r$. This volume's metric code intentionally implements the specified positive 1 m event only.

|Quantity|Operational definition for the capstone|
|---|---|
|Tracking window|$1\le t<12$ s. Times of settling are measured from the reference edge.|
|Settling time|First sampled entry after the last violation of $\lvert z-1\rvert\le0.02$ m, with at least 1 s remaining continuously inside the observed window. Report NaN if the record cannot certify it.|
|Overshoot|$100\max(0,\max(z)-1)$ percent on the tracking window for the 1 m step.|
|Error|Signed mean of $e=1-z$ on $[11,12)$ and $[29,30]$ s. These are finite-window estimates. Theoretical steady error under a feasible constant load is zero for a stable unsaturated PID with integral action.|
|Effort|Report maxima of $\lvert u_c\rvert,\lvert u_\ell\rvert,\lvert u\rvert$ and maximum actual total $T$ across the full record. These are force quantities. Electrical energy would require additional variables.|
|Saturation duration|Sum $\Delta t_i$ for intervals whose left endpoint has $\lvert u_c-u_\ell\rvert>10^{-9}$ N. This counts a clipped request even while lagged actual thrust is still inside the bounds.|
|Disturbance peak|Maximum $\lvert z_{\mathrm{loaded}}-z_{\mathrm{clean}}\rvert$ from 12 to 30 s, including motion after the load ends.|
|Recovery|First entry into $\lvert z_{\mathrm{loaded}}-z_{\mathrm{clean}}\rvert\le0.02$ m after 16 s that persists to the end with at least 1 s of evidence. Report time elapsed since removal.|

For an independent conservation check integrate the net-force equation from 0 to $t$. The left side integrates to $m[v(t)-v(0)]$. On the right, integrate the held load by exact rectangle areas and use trapezoids for the smoothly varying actual increment and velocity.

$$
m[v(t)-v(0)]=\int_0^t (u-k_d v)\,dt+\int_0^t d\,dt.
$$

Both sides have units kg m/s or N s. A wrong force sign or a forgotten mass factor spoils the balance. A coarse output grid introduces quadrature error even for a very accurate underlying solution. That distinction explains why this test has its own tolerance. Position alone cannot establish momentum balance.

## F. Worked numerical examples

Predict the command at onset: $K_p e=4.512(1)=4.512$ N. Therefore $T_{c,\mathrm{feasible}}=19.62+2.38=22$ N, while actual $T(1^+)=19.62$ N. At the load onset both members of a clean/loaded pair have identical states. The expected acceleration difference is $-0.5$ m/s². For a very short elapsed time $\epsilon$, the first difference in position is approximately $-0.25\epsilon^2$ m when $\epsilon$ is measured in seconds. A jump in altitude at 12 s would violate the plant structure.

**After your first attempt**, compare with the independent full-model simulation. The rise time is 1.76 s, the sampled settling time is 9.91 s after the step, and pre-load overshoot is 9.01%. The peak raw request is 4.512 N; the peak actual increment is about 2.264 N. The full model spends 0.45 s clipped. The load changes altitude by up to 0.179 m relative to the clean twin and takes 8.42 s after removal to recover under the stated rule. A long recovery is compatible with a stable loop. For several unconstrained rows the finite pre-load record does not certify settling. Preserve their NaNs.

![Reference simulation showing matched plant runs, the different force signals, and disturbance-only altitude deviation](../figures/reference/day14_capstone.png)

## G. MATLAB laboratory

Run `day14_capstone` after predicting at least one response change for each adjacent pair. Inspect `day14_metrics.csv` and the loaded and clean files for one row. Recompute rise time, clipping duration and one disturbance metric from the CSV without using `capstone_metrics`. Run `verification_checks` and identify which tests compare with an analytical law and which compare with independent numerical output. Reduce `p.maxStep` and tighten tolerances in a separate run; compare on the original reporting grid. To examine duration rounding, halve `p.dt` too, then compare sampled metrics separately from state residuals.

**MATLAB bench listing.** Recreate the constrained run and its clean twin, then verify one physical quantity separately.

```matlab
[p,c,h,stop] = volume2_case(14);
hClean = h; hClean(:,3) = 0;   % remove only the load
loaded = simulate_vertical(p,c,h,stop);
clean = simulate_vertical(p,c,hClean,stop);
disp(capstone_metrics(loaded,clean))
t = loaded.t_s; v = loaded.v_mps;
J = cumtrapz(t,loaded.u_N-p.drag*v);
Jd = [0; cumsum(diff(t).*loaded.d_N(1:end-1))];
residual = p.m*(v-v(1)) - J - Jd;
assert(max(abs(residual)) < 3e-4)
```

The residual is in N s. Both force integration and momentum change must refer to the same time interval and upward-positive coordinate convention.

## H. Simulink laboratory

Use the Day 11 manual controller with its limiter and lag. Change source levels to the Day 14 schedule above, extend stop time to 30 s and set all states to their hover values. Log $r,d,z,v,u_c,u_\ell,u,T,I$. Run once with load and once with zero load. Connect the load directly before the inverse-mass gain. Build the ideal, drag-only and unlimited-lag variants using the guide's bypass instructions. Compare logged continuous states at common timestamps. Before comparing the force traces specify which side of the discontinuity your logger stored. The supplied `verify_simulink` automates comparisons for each default daily model.

## I. Exercises

1. If the reference is doubled, can you double the full-model step trace to predict the new response? Identify the first equation that breaks the argument.
2. Inspect a case with NaN settling. Which experimental change could distinguish actual poor settling from a record that is too short? Preserve the original capstone as a separate run.
3. If two implementations coincide but both have the wrong sign on $d$, which independent observations here should fail? Why might two clean trajectories still agree?

## J. Engineering interpretation

Write one claim with all its conditions. For example, for the supplied one-metre reference, gains, limits, initial state and force pulse, enabling the limit slows the measured rise and reduces pre-load overshoot relative to the unlimited lagged plant. The lower overshoot alone does not prove that every reference or operating point benefits from clipping. Force reserve, elapsed time under the limit and recovery all affect whether the observed tradeoff is acceptable.

## K. Common mistakes and debugging

An output-grid convention can shift a crossing by one sample. A sustained mismatch beginning at an event suggests checking event time, holds and the location of the force input. A disagreement that persists with step refinement calls for inspecting units, state order, controller architecture and saturation location. If only the recovery number changes, compare clean twins and recovery windows before adjusting a gain.

## L. Completion gate

Deliver the signed model equations, parameter/controller record, four matched cases and clean twins, annotated figures, saved numeric results, a finite-state residual check, the impulse check and one solver refinement. Report unresolved metrics explicitly. Record which native tests you actually ran. Use the completion report and final assessment to explain every force and major block in your own words.

## M. Daily notebook entry

Enter the reference and disturbance event table, all initial states, solver settings, logging grid, peak requested and actual thrust, clipping duration and a model limitation. Keep a short discrepancy narrative even for a passing run: report the largest observed numerical discrepancy, its units and the preselected threshold. Refer to your own CSV and figure filenames.

## N. Suggested reading

Use N1 on step-response measures, M9 on the distinction between measured final value and imposed target in step analysis, M10 and M15 on numerical integration and solver configuration, and A3 on the evidence a physical altitude experiment requires. Continue with the [assessment](../assessment/final_assessment.md) after the verification report is complete.
