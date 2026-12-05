# Controller parameter record

All gains act in continuous parallel form. Physical mass is 2 kg. All three design rates scale together, with damping ratio 0.85. Changing all rates by factor $a$ multiplies $K_D,K_p,K_i$ by $a,a^2,a^3$ respectively. Derivative always acts on filtered altitude in the comparison table below.

|Scale|Natural rate (s⁻¹)|Additional pole rate (s⁻¹)|$K_p$ N/m|$K_i$ N/(m s)|$K_D$ N s/m|
|---:|---:|---:|---:|---:|---:|
|0.75|0.90|0.30|2.538|0.486|3.660|
|1.00|1.20|0.40|4.512|1.152|4.880|
|1.35|1.62|0.54|8.22312|2.834352|6.588|

$T_f=0.06$ s, equivalent Simulink $N=16.6667$ s⁻¹. Use the expression `1/c.Tf` to preserve precision. $T_t=0.5$ s, $K_{aw}=2$ s⁻¹. No reference prefilter. $I(0)=0$ N, $q(0)=z(0)$. Limits off on Day 13, on in the final Day 14 case. Day 12 uses P alone at 2 N/m. Day 11 compares AW off and on without retuning. A Day 13 'PID on error' probe uses the same gains on a different derivative input.

For a new design record model, pole targets, feasibility bounds, gains, measurement filter, AW policy, rightmost pole, peak request, rise, overshoot, source CSV and justification for keeping or rejecting it. Use `results/student/day13_gain_record.csv` for your executed sweep.
