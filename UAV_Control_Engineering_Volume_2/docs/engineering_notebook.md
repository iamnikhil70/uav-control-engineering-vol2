# Engineering notebook · reference author run

These entries document the package's independent simulations. Start a separate file from the [notebook template](notebook_template.md) for your own results.

## 2026-12-01 · E08–E10 · model ladder

**Question.** Will the refined state equations recover the known ideal law and produce the expected distinct time scales? **Predictions from the laws.** A +0.4 N delayed step on 2 kg gives 2.5 m at 6 s with zero drag. With drag the speed time constant is 2.5 s. With motor lag the force reaches 0.25285 N at 1.15 s.

**Run and observation.** Executed the independent Python reference, which uses held forcing levels and a fresh solve at each edge. Ideal altitude maximum residual was $3.11\times10^{-15}$ m. The cascaded force/vehicle model matched matrix-exponential displacement within $8.84\times10^{-15}$ m. These calculations fix the expected sign and force units. [Residual ledger](../results/reference/verification.csv)

## 2026-12-01 · E11 · release after saturation

**Prediction from the mismatch sign.** With positive error and the upper limit active, back-calculation can drive integral force downward. **Observation.** When the four-metre request ended at 5 s, the no-AW run had $I=9.275$ N and $z=5.205$ m. The corrected loop had $I=-1.868$ N and $z=3.061$ m. The peak altitudes were 5.349 and 3.105 m respectively. The two controllers reached different heights and velocities before release, so attributing the entire recovery difference to the instantaneous integral value would be too strong. [Release values](../results/reference/windup.csv)

## 2026-12-01 · E12–E13 · controller design

**Independent expectations.** A proportional loop under −0.4 N holds with a 0.2 m steady error. The matched PID cubic is stable on the ideal plant; the refined system needs a fresh pole check. **Observation.** The forced P trajectory matched its exact solution. All six filtered PID designs had negative rightmost pole real parts. In the refined sweep the peak request increased from 2.554 N at scale 0.75 to 8.313 N at scale 1.35. Both exceed 2.38 N upward headroom. [Gain sweep](../results/reference/gain_sweep.csv)

## 2026-12-01 · E14 · matched full-model pair

**Prediction from feasibility.** The initial proportional request exceeds upward headroom; a bounded force state should remain inside the physical interval. **Observation.** Clipping lasted 0.45 s at 0.01 s reporting resolution. Peak actual total thrust was 21.884 N. Force-bound violation was zero. The largest momentum residual was 0.000173 N s and decreased-step RK4 remained inside the state-error allowance. The one-second final mean error was −1.24 mm. See the [verification report](verification_report.md) for the paired load comparison, finite-window settling and solver details.

**Unresolved.** Native MATLAB and Simulink runs, and personal assessment evidence, are pending. Physical coefficients have no measured provenance.
