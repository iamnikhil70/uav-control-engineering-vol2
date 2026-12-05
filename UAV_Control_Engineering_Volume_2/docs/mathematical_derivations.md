# Derivation and verification desk reference

Use the daily handbook for the physical explanations. Here the same relations are rearranged into forms useful for independent checks.

## Mechanical and actuator state equations

Direct plant with state $[z,v]^T$: $\dot z=v$, $\dot v=(-k_d v+u+d)/m$. Thus $A=\begin{bmatrix}0&1\\0&-k_d/m\end{bmatrix}$; the two input columns for $u,d$ are each $[0,1/m]^T$. Altitude output $C=[1,0]$, $D=[0,0]$. At $k_d=0,d=0$ this is exactly Volume 1.

For a lagged actuator put $x=[z,v,u]^T$ and inputs $w=[u_\ell,d]^T$. Read off one coefficient for each state and input in each derivative.

$$
\dot x=
\begin{bmatrix}0&1&0\\0&-k_d/m&1/m\\0&0&-1/\tau_m\end{bmatrix}x+
\begin{bmatrix}0&0\\0&1/m\\1/\tau_m&0\end{bmatrix}w,\qquad
z=[1,0,0]x.
$$

$D=[0,0]$. In row 2, force divided by mass is acceleration. In row 3 every term has units N/s. Row 1 integrates velocity. This gives three physical modes. Adding a constant dummy coordinate of value 1 lets a held command enter a homogeneous matrix system. On a constant-input segment, $[x(t);1]=\exp(M\,\Delta t)[x_i;1]$, where the upper-right column of $M$ is $Bw$ and its bottom row is zero. This gives the cascade reference in `reference_simulation.py` without integrating the ODE numerically step by step.

## Transfer-function register

All dynamic ratios below are zero-state LTI maps. A switching limiter requires the time-domain law instead. $s$ is in s⁻¹.

|Map|Input → output and conditions|Poles and response|
|---|---|---|
|$1/(ms^2)$|Actual force N → altitude m, no drag|Double zero pole, parabolic response to constant force.|
|$1/(ms+k_d)$|Actual force N → velocity m/s, positive drag|$-k_d/m$, terminal speed $U/k_d$.|
|$1/[s(ms+k_d)]$|Actual force N → altitude m, positive drag|Zero and $-k_d/m$. Late ramp reflects terminal speed.|
|$1/(1+\tau_m s)$|Feasible increment N → actual increment N|$-1/\tau_m$. Monotonic approach to a constant target from a consistent initial state.|
|$G=1/[(1+\tau_m s)s(ms+k_d)]$|Raw request N → altitude m, limiter inactive|Previous three plant poles. Finite actuator buildup changes early curvature.|
|$G_v/(1+C G)$|Vehicle load N → altitude m in a linear negative-feedback loop|Closed-loop modes, subject to path cancellations. A load bypasses the actuator before entering the vehicle.|
|$CG/(1+CG)$ and $1/(1+CG)$|Reference m → altitude m or error m, one controller on error|Closed-loop poles from $1+CG=0$ after clearing denominators and checking cancellations. Their sum as transfer maps equals 1.|
|$K_p/(ms^2+k_ds+K_p)$|Reference m → altitude m, direct P-controlled drag plant|Pair solving the quadratic. Stable for all three coefficients positive. Unit steady gain.|
|$1/(ms^2+k_ds+K_p)$|Load N → altitude m in the same P loop|Same poles; static displacement $d/K_p$.|
|$K_p+K_i/s+K_Ds$|Error m → request N, textbook ideal PID|Integral pole at zero when $K_i\ne0$; ideal derivative singular on steps.|
|$K_p+K_i/s+K_Ds/(1+T_f s)$|Error m → request N for filtered one-input PID, or measurement branch of 2DOF|Poles 0 and $-1/T_f$ for nominal nonzero gains. Finite high-frequency derivative gain $K_D/T_f$.|
|$1/(1+T_f s)$ and $s/(1+T_f s)$|Measured altitude m → filtered altitude m or filtered slope m/s|Both have pole $-1/T_f$. A constant altitude ultimately produces zero slope.|
|$G C_r/(1+G C_y)$|Reference m → altitude m, derivative on measurement, inactive limits|Reference PI numerator and feedback PIDF denominator shape transient separately. Fifth-order denominator for nominal refined case below.|

## Closed-form Day 12 load test

With $m=2,k_d=0.8,K_p=2$, the normalized forced equation is $z''+0.4z'+z=r+d/2$. For a unit step at zero the constant solution is 1. The homogeneous solution is $e^{-0.2b}(A\cos\omega b+B\sin\omega b)$, $\omega=\sqrt{0.96}$. The initial altitude gives $A=-1$. Initial velocity zero gives $-0.2A+\omega B=0$, hence $B=-0.2/\omega$. Define $f(b)=0$ for $b<0$, otherwise

$$
f(b)=1-e^{-0.2b}\left(\cos(\omega b)+0.2\sin(\omega b)/\omega\right).
$$

Thus $z(t)=f(t-1)-0.2f(t-20)$. The factor −0.2 comes from load divided by stiffness. For the open pulse, integrating force balance on $[0,\infty)$ gives $k_d\Delta z=\int u\,dt$ if both endpoint velocities vanish and there is no imposed load.

## Closed-loop polynomial with actuator and derivative filtering

Let $P=s(ms+k_d)(1+\tau_m s)$ so $G=1/P$. Put the feedback controller over a common denominator:

$$
C_y=\frac{(K_p s+K_i)(1+T_f s)+K_Ds^2}{s(1+T_f s)}=\frac{N_y}{D_y}.
$$

Then $1+GC_y=1+N_y/(P D_y)=(P D_y+N_y)/(P D_y)$. The closed-loop characteristic polynomial is

$$
\chi(s)=s(1+T_f s)P(s)+(K_p s+K_i)(1+T_f s)+K_Ds^2.
$$

The altitude reference numerator is $(K_p s+K_i)(1+T_f s)$ for derivative-on-measurement. The vehicle load numerator is $(1+\tau_m s)s(1+T_f s)$ because a force applied at the mass bypasses the motor. Inspect full state modes as well as reduced input/output poles at any cancellation. With zero lag, drag and filter time, $\chi(s)=ms^3+K_Ds^2+K_ps+K_i$. This is an algebraic limit for design. Implement a zero-lag actuator by a direct path.

## Two realizations of the derivative measurement

If $T_f\dot q=z-q$, set $w=\dot q$. Differentiating gives $T_f\dot w=v-w$. At $q(0)=z(0)$ we have $w(0)=0$. Feedback can therefore use $(z-q)/T_f$ or a filter of $v$ with output $w$. The Python reference uses the latter, with total thrust as a state; MATLAB uses filtered altitude and thrust increment. This change of coordinates provides a distinct software implementation. Separate force-balance and exact-solution checks are still needed to assess the underlying mathematics.

## Feasibility and steady state

At settled height $v=\dot v=0$, so $u=-d$ and $T=mg-d$. Static compensation is possible only if $T_{\min}\le mg-d\le T_{\max}$. At a stable unsaturated PID equilibrium $\dot I=K_i e=0$ implies $e=0$ for nonzero $K_i$. Then the integral contribution equals $-d$ when feedforward is zero. This argument characterizes an equilibrium. Convergence requires stability and is checked independently on the relevant model.
