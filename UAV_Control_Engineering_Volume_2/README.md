# UAV Control Engineering — Volume 2 | Working Directory

This is my working directory for the MATLAB and Simulink UAV vertical-dynamics experiments completed through Day 10.

[Full README](../README.md) · [Engineering notebook](docs/engineering_notebook.md) · [Day 10 lab record](docs/day10_lab_notes.md)

## Run the available MATLAB scripts

From this folder in MATLAB:

```matlab
startup_volume2
day08_baseline_review
day09_drag_model
```

My Day 10 sweep outputs are committed in `results/student/day10_tau_*.csv`, with the force and altitude comparison plots in `figures/student/`. The MATLAB Day 10 execution script isn't present on `main` yet; the [Day 10 lab record](docs/day10_lab_notes.md) documents the saved results.

## Native Simulink models

| Day | Model | Work |
| --- | --- | --- |
| 08 | [`day08_baseline.slx`](simulink/models/day08_baseline.slx) | Ideal vertical plant |
| 09 | [`day09_drag.slx`](simulink/models/day09_drag.slx) | Damped vertical plant |
| 10 | [`day10_actuator.slx`](simulink/models/day10_actuator.slx) | First-order actuator driving the damped plant |

I built and checked these models manually. I haven't committed separate numerical Simulink validation logs.

My next focus is independent derivation of differential equations, transfer functions, and state-space models before moving on to Day 11.
