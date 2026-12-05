# Worked solutions and marking notes

Use after making an attempt. Each numbered triplet refers to the matching handbook section I. These are analytical or simulated reference answers.

## Day 8

1. $u=ma=2(-0.3)=-0.6$ N, hence $T=19.62-0.6=19.02$ N.
2. With zero increment $v=-0.2$ m/s persists and $z=1-0.2(2)=0.6$ m.
3. Driving $m\dot v=u$ with 19.62 N produces +9.81 m/s². A hover test would immediately expose the duplicated baseline. At a finite input jump both $z$ and $v$ remain continuous.

## Day 9

1. With no input $v=0.3e^{-t/2.5}$. The area under this curve is $0.3(2.5)=0.75$ m.
2. At +1 m/s the force is −0.8 N and at −1 m/s it is +0.8 N. Power is −0.8 W in both cases.
3. Changing the sign yields $m\dot v=+k_d v$. The velocity pole moves from −0.4 to +0.4 s⁻¹. Even an unforced initial velocity grows exponentially. Position retains the zero pole.

## Day 10

1. At $2\tau_m$, $1-e^{-2}=0.8647$. For 90%, solve $e^{-b/\tau_m}=0.1$, hence $b=\tau_m\ln10=0.3454$ s.
2. $u=0.4e^{-1}=0.1472$ N at 0.15 s after release; total force is 19.7672 N.
3. A load acts at the vehicle force junction. Its open-loop transfer to position is $G_v$; the commanded input sees $G_m G_v$. A thrust stand measuring aggregate vertical force under nominal assumptions would read $T_0+0.4(1-e^{-1})=19.87285$ N at one time constant after a positive step.

## Day 11

1. Static feasibility requires $2\le mg\le22$, giving $2/9.81\le m\le22/9.81$ kg, approximately 0.204–2.243 kg. Equality leaves zero authority in one direction.
2. Without correction $\dot I=1.152(0.2)=0.2304$ N/s. With AW add $2(2.38-3)=-1.24$ N/s for a net −1.0096 N/s.
3. Limiting displayed altitude would bound a measurement; physically constraining altitude would imply contact or another mechanism. Neither automatically limits the actuator request. Observe the raw and feasible commands separately.

## Day 12

1. With $K_p=1$ N/m, $z_\infty=1-0.4/1=0.6$ m and $e_\infty=0.4$ m. The system has positive damping and stiffness.
2. Positive feedback $u=K_p(r+z)$ gives $ms^2+k_d s-K_p=0$. The product of roots is negative, so one root is positive and one negative.
3. The impulse remains 0.8 N s and the new coefficient is 0.4 N s/m. At rest again $\Delta z=0.8/0.4=2$ m. A controller that could measure and respond to the overshoot would be a different experiment.

## Day 13

1. Multiply $K_D$ by 0.75, $K_p$ by $0.75^2$, and $K_i$ by $0.75^3$. This gives 3.66 N s/m, 2.538 N/m and 0.486 N/(m s).
2. Force balance requires $u=+0.6$ N. At rest with zero error and no feedforward the whole increment is $I=+0.6$ N. Static feasibility requires $T_{\min}\le mg+0.6\le T_{\max}$.
3. The parallel filtered derivative multiplies slope by $1/(1+s/N)$, identical to $1/(1+T_fs)$ when $N=1/T_f$. Halving $T_f$ doubles $K_D/T_f$, increasing high-frequency sensitivity. A finite reference step still produces no reference derivative kick when its derivative weight is zero.

## Day 14

1. Doubling $u_c$ need not double $\min(H,\max(L,u_c))$. The saturation breaks superposition and changes the integral trajectory through the correction.
2. Preserve the original readout as unresolved and repeat the no-load step over a longer horizon or delay the disturbance in a separately registered case. Use the same tolerance and dwell. Observe whether the trace eventually remains inside the band.
3. A downward step must instantly change acceleration by −0.5 m/s². A positive initial loaded-minus-clean displacement curvature, or a momentum residual when integrating the known negative load, would catch a sign error. With $d=0$ the wrong sign has no observable effect.

## Final assessment marking guide

1. **12.** Upward thrust and downward weight (3); $T_0=mg$, $u=T-T_0$ (3); $m\dot v=u-k_d v+d$ with consistent units (3); $T=mg-d=20.22$ N (3).
2. **12.** Solve shifted first-order velocity equation (3); integrate to $z=(U/k_d)[b-\tau_v(1-e^{-b/\tau_v})]$ (3); $0,-0.4$ s⁻¹ altitude poles and interpretation (3); $v=0.31606$ m/s after 2.5 s (3).
3. **12.** $T_0=21.582$ N (2); bounds −21.582 and +0.418 N (3); +1 N clips to +0.418 N (3); after one time constant actual increment $0.418(1-e^{-1})=0.2642$ N, distinguish target and lagged state (4).
4. **14.** Derive reference numerator $K_p$ (3), load numerator 1 (3), common denominator $ms^2+k_ds+K_p$ (3); final altitude 0.8 m (2); with zero drag imaginary-axis modes and no asymptotic decay (3).
5. **16.** Correct target factorization and expansion (4); three gain values with units (6); measurement derivative gives 4.512 N initially, filtered error derivative adds $4.88/0.06=81.33$ N, giving approximately 85.845 N (4); correct zero-state and inactive-limit assumption (2).
6. **10.** $K_i e=0.576$ N/s (2); mismatch −2.62 N (2); net $0.576-5.24=-4.664$ N/s (3); using actual thrust would also react to unsaturated actuator lag (3).
7. **14.** Integrability and continuity of position/velocity under bounded force (3); known sign and magnitude of acceleration jump or paired-position curvature (3); halve internal step with original output grid (2); compare, for example, max altitude residual to $2\times10^{-5}$ m for this capstone (3); a physical parameter or closed-loop performance claim requires calibrated real measurements (3).
8. **10.** In the simulated lag+drag versus constrained pair, rise lengthens from 1.23 to 1.76 s and overshoot falls from 20.44% to 9.01% before 12 s (4); 0.45 s clipped and 2.264 N peak actual increment in the full case (2); provenance, window and matched conditions (2); dependence on this gain set, demand and operating point (2).
