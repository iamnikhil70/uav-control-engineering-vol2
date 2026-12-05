# Independent simulation data

Produced by `experiments/reference_simulation.py`. `capstone_limited.csv` and the other seven loaded/clean time histories record 0–30 s inclusive at 0.01 s. The thirteen columns carry units in their names; `clipped` is a dimensionless command-limit flag. The reference uses filtered velocity internally. The MATLAB trace additionally logs filtered altitude in `q_m`. Both controller representations are derived in the mathematical appendix.

`capstone_metrics.csv` contains one row per plant, evaluated against its own zero-load twin. A `nan` settling time means the pre-load window could not certify the specified dwell. `windup.csv` records the release experiment. `gain_sweep.csv` contains the six linear tuning cases. `linear_poles.csv` lists nominal refined closed-loop poles. `verification.csv` records residual, threshold and units per numerical check. Values originate in deterministic illustrative simulations.
