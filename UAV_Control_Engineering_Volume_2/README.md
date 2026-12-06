# UAV Control Engineering — Volume 2 (project folder)

This is the working folder for my Day 08 and Day 09 MATLAB and Simulink experiments. I've kept the models, generated data, figures, and experiment notes together.

- [Repository overview and progress](../README.md)
- [Engineering notebook](docs/engineering_notebook.md)
- [Day 08 lab log](docs/day08_lab_notes.md)
- [Day 09 lab log](docs/day09_lab_notes.md)

## Run

Set MATLAB's **Current Folder** to this directory and execute:

```matlab
startup_volume2
day08_baseline_review
day09_drag_model
```

The scripts write `results/student/day08.csv`, the four `day09_drag_*.csv` traces, and the corresponding figures in `figures/student/`.

I built and verified `simulink/models/day08_baseline.slx` and `simulink/models/day09_drag.slx` manually. I may add the Simulink verification screenshots and detailed numerical checks later.

I use the supplied companion code as my MATLAB baseline and keep my own executed results and Simulink models here. Days 10–14 are still ahead.
