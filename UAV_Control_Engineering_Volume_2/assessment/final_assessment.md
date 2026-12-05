# Final assessment · 100 marks

Use a blank notebook first. The supplied solution key contains grading notes. Award marks for correct signs, dimensions and reasoning. A simulated curve without a run definition earns no verification marks.

1. **Model and coordinates · 12.** Draw the force diagram. Derive the deviation equation with drag and an external force. State the total thrust necessary for stationary hover in a steady −0.6 N load at 2 kg.
2. **Drag response · 12.** Starting from a constant +0.4 N increment, derive both velocity and altitude for rest initial conditions, give the poles, then evaluate the speed after 2.5 s of forcing.
3. **Actuator and feasibility · 12.** At 2.2 kg and the nominal total thrust bounds, compute increment limits. For a +1 N request from hover, determine the actual increment after one time constant. Explain both nonlinear and dynamic mechanisms.
4. **Feedback paths · 14.** Derive $Z/R$ and $Z/D$ for a direct P-controlled drag plant and compute the steady position under $r=1$ m, $K_p=2$ N/m and $d=-0.4$ N. Interpret stability if drag is removed.
5. **PID design · 16.** Match a cubic on the 2 kg ideal plant to $\omega_n=1.2$, $\zeta=0.85$, $\alpha=0.4$. Give all gain units. Predict the two initial raw commands for a 1 m step with filtered D-on-error versus D-on-measurement.
6. **Saturation and integrator memory · 10.** With $u_c=5$ N, $H=2.38$ N and $e=0.5$ m compute the integral-force rate with and without back-calculation. Explain why the actual lagged force is a different feedback signal.
7. **Verification · 14.** A log shows altitude jumping instantly when the disturbance starts. Name two independent predictions that contradict it. Specify a numerical refinement and a residual threshold with units, and identify which property still requires physical evidence.
8. **Engineering judgment · 10.** Using one capstone comparison, report a benefit and a cost of limiting thrust, a force observation and one limitation on the inference. Include the comparison window and provenance.

For your sign-off attach one original prediction with its later correction or confirmation, one locally generated result and the native software version used. Record any unfinished native test as pending.
