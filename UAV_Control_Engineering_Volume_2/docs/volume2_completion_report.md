# Volume 2 completion report

**Companion preparation — complete.** The seven-day curriculum, derivations, MATLAB sources, reproducible Simulink construction, experiments, references and assessment are supplied for the separate `uav-control-engineering-vol2` repository.

**Illustrated edition.** The standalone PDF includes all daily lessons, a MATLAB bench listing for each day, force and control diagrams, a Simulink wiring guide and an appendix of MATLAB command examples. Its editable command reference is supplied in `docs/matlab_command_reference.md`.

**Independent simulation — executed.** Twenty-six reference residual checks passed. The full constrained model tracked the one-metre reference with a 1.76 s rise time and 9.01% sampled pre-load overshoot. The −1 N, four-second load produced a maximum 0.179 m separation from its clean twin. Model scope and tolerance definitions accompany the [verification report](verification_report.md).

|Completion item|Current evidence|Next evidence to enter|
|---|---|---|
|Physical derivation|Handbook and equation appendix, analytic test cases|Learner derivations and daily explanations|
|Software construction|Sources and model builder statically parsed|Local MATLAB release, built SLX files, native checks|
|Numerical verification|Python results, RK4 refinements, closed forms and impulse residual|Local ODE and Simulink logs compared with the same run specification|
|Engineering interpretation|Reference notebook and matched performance table|Learner notebook, selected plots and completed report|
|Assessment|Prompts, rubric and worked solutions supplied|Learner score and corrections|
|Physical validation|No experimental data supplied or collected|Independent calibrated measurements would be required|

The reference run demonstrates the effect of a particular illustrative drag, lag, saturation and controller. Its result supports no claim about measured performance of an aircraft. Learner sign-off and native acceptance remain open.
