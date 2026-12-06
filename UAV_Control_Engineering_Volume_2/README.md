# UAV Control Engineering — Volume 2 (project folder)

This directory holds the executed Day 08 and Day 09 MATLAB experiments, their exported results, and saved Simulink diagrams.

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

Saved models `simulink/models/day08_baseline.slx` and `simulink/models/day09_drag.slx` were manually built and verified by the learner, according to their direct report. Detailed verification logs have not been separately inspected.

**Provenance:** The baseline code is from the supplied learning companion; the exported runs are the learner's committed evidence. No later-day exercise is claimed complete.
