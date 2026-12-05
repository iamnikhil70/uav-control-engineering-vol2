# Volume 2 laboratory report

**Author / date / revision / release** — Complete after running the project.

## Question and model

State the altitude task, reference datum, upward sign and evidence boundary. Draw the loop including the load port. Define absolute and incremental force, the hover calculation and each stored state.

## Design and method

Show the plant derivation, pole choices, resulting gains, units and anti-windup method. Attach the common comparison protocol, exact input schedule, initial conditions, model changes and solver/logging settings.

## Results

|Model|Rise s|Settling s|Overshoot %|Pre/final mean error m|Peak raw / actual increment N|Peak total N|Clip s|Load peak m|Recovery s|
|---|---|---|---|---|---|---|---|---|---|
|Ideal, drag only, lag + drag, full (one row each)|Enter local results|||||||||

Include the raw data paths and an altitude figure plus a force figure with axes, units and legend. Explain any NaN in words. Cite one comparison between adjacent models and one loaded/clean comparison.

## Verification, discrepancies and limitations

Tabulate test ID, expected value or law, allowed error, observed residual, status and log path. Explain one limiting case, one numerical refinement and one disagreement or finite-resolution effect. State which MATLAB, Simulink and independent checks were actually executed. Identify what physical measurements would be needed to validate the model.

## Completion

Link your notebook, controller record and final assessment. Mark each daily gate with evidence. Sign only the claims supported by those artifacts.
