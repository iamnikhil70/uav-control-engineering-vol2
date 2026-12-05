# UAV Control Engineering — Volume 2: Plant Refinement and PID Altitude Control

A seven-day laboratory companion for understanding how an altitude error becomes a force request, how much of that force reaches a simulated vehicle, and how to verify the resulting motion. Begin with the [learning handbook](docs/handbook_source.md). The separate repository name is `uav-control-engineering-vol2`. [Volume 1 on GitHub](https://github.com/iamnikhil70/uav-control-engineering-vol1)

The plant represents one upward-positive vertical coordinate of a level vehicle near hover. It starts with the 2 kg Volume 1 mass, adds linear drag, first-order aggregate thrust response and asymmetric thrust-increment limits, then closes a continuous altitude loop. The controller uses proportional and integral altitude error, filtered derivative on measurement, and back-calculation. All numerical parameters are illustrative. Attitude, rotor allocation, calibrated motor commands, sensors, onboard software, ROS 2, SITL and hardware tests fall outside this volume.

## Illustrated manual and command reference

Open [the Volume 2 manual](UAV_Control_Engineering_Volume_2.pdf) for the seven days in reading order, illustrated force and feedback diagrams, MATLAB bench listings, Simulink construction, assessment, answers and appendices. Appendix C is the MATLAB command reference. Its [searchable Markdown edition](docs/matlab_command_reference.md) groups functions by task and gives a purpose and example for each entry. The supplied PDF is identical to the standalone download.

The editable daily chapters are in [handbook_source.md](docs/handbook_source.md). The worked solutions, mathematical reference, Simulink build instructions, command reference, verification records, notebook template and annotated bibliography are taken from their corresponding Markdown files in this package. Run `python experiments/draw_manual_figures.py` to regenerate the additional analytical plots and signal diagrams with NumPy and Matplotlib. The existing independent simulation generates the numerical reference results.

## Start here

1. Extract the entire ZIP. In MATLAB set Current Folder to `UAV_Control_Engineering_Volume_2` and run `startup_volume2`.
2. Open the handbook to the day you are working on. Write the recall answers and a prediction in a copy of the [notebook template](docs/notebook_template.md).
3. Run the day's MATLAB script. Build its Simulink diagram using the [construction guide](simulink/model_construction_guide.md). The optional builder creates editable native models locally.
4. Save your own observations under `results/student` and `figures/student`. Reference results supplied with this download are labelled separately. Scripts use stable filenames, so copy any previous student run you want to keep before repeating it.

|Day|MATLAB command|Principal comparison|
|---|---|---|
|8|`day08_baseline_review`|Volume 1 ideal ODE and physical state space vs closed form|
|9|`day09_drag_model`|Four drag settings vs analytical velocity and altitude|
|10|`day10_motor_dynamics`|Direct and two lagged actuators vs an exponential and cascade|
|11|`day11_actuator_saturation`|Clipped force bench, constrained loop with/without anti-windup, unlimited loop|
|12|`day12_feedback_control`|Open force pulse vs P feedback under the same sustained load|
|13|`day13_pid_design`|Three pole-rate choices on ideal and refined linear plants|
|14|`day14_capstone`|Four matched plant variants, each with and without the external load|

## Software and native acceptance

MATLAB is required for the `.m` labs. Control System Toolbox supplies `tf`, `ss`, `lsim`, `feedback`, `pid` and pole analysis; it also supports the optional `pidtune` comparison. Simulink is required for block construction, simulation and logging. All default gains are calculated directly. No automatic block tuner, specialized UAV toolbox or hardware support package is needed. Native release compatibility remains to be confirmed; record `ver` and use your installed documentation for block dialog names.

```matlab
startup_volume2
% Run the daily scripts by name after working through their labs.
day14_capstone               % MATLAB metrics, logs and independent reference checks
build_volume2_models         % seven .slx files under simulink/models
verify_simulink              % compares default daily block diagrams with ODE logs
run_simulink_capstone        % four matched cases and clean twins, native metrics
```

`verification_checks` can also run independently after startup. The reference Python program requires NumPy, SciPy and Matplotlib. From the extracted project root, `python experiments/reference_simulation.py` regenerates the supplied reference CSVs and plots. It writes into the reference directories. Python is optional for the MATLAB path.

## What is included

|Location|Contents|
|---|---|
|[Handbook](docs/handbook_source.md) and [derivations](docs/mathematical_derivations.md)|Seven A–N lessons, examples, laboratory instructions, independent checks and readings|
|[Plant assumptions](docs/model_assumptions.md) and [controller record](docs/controller_parameter_record.md)|Units, calibration status, nominal parameters and how gains were chosen|
|`config`, `matlab`, `simulink`|Shared configurations, daily labs, block-by-block construction, model builder and native capstone runner|
|[Experiment register](experiments/experiment_register.csv) and [verification plan](docs/verification_plan.md)|Controlled variations, evidence, acceptance thresholds and numerical tests|
|[Source register](docs/reference_list.md) and [reading guide](references/reading_guide.md)|Books, official MathWorks documentation and technical papers checked 2026-12-01|
|`results/reference` and `figures/reference`|Executed independent simulations. All eight loaded/clean time histories, comparison metrics, poles, gain sweep, windup evidence and labelled figures|
|[Engineering notebook](docs/engineering_notebook.md) and [completion report](docs/volume2_completion_report.md)|Reference execution record, student templates, progress and limitations|
|[Assessment](assessment/final_assessment.md)|Daily prompts, final assessment and separate worked answers|

## Verification and progress

The independent Python reference passed **26 checks**, including analytical step responses, exact matrix propagation, six PID transfer-response comparisons, time-step refinement and integrated force balance. In the full simulated capstone, the 1 m reference step produced a 1.76 s rise, 9.01% pre-load overshoot and 0.45 s of clipping. The −1 N disturbance caused a peak altitude difference of 0.179 m relative to the no-load twin. [Verification report](docs/verification_report.md)

The MATLAB sources were statically parsed using MISS_HIT. Native MATLAB and Simulink execution is pending. This ZIP supplies model-construction code and manual instructions; native `.slx` files are created on a Simulink installation. No aircraft measurements or flight validation were performed. The companion is prepared, and the learner's seven daily gates remain open. [Milestones](docs/milestones.md)
