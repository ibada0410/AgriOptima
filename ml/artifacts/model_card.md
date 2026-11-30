# AgriOptima model card

> **SYNTHETIC DATA WARNING.** These inputs are synthetic: **soil**. Yields and weather are real, so the metrics measure real seasons, but any feature built from a synthetic input carries no real information. Inputs flagged real: weather, yields.

## Intended use
Decision support for farmers in 14 Punjab districts: soil interpolation, season yield ranges
for wheat, rice, cotton, maize and sugarcane, and inputs to the crop allocation optimiser.
Not for credit, insurance or policy decisions.

## Yield models (`yield_<crop>.joblib`)
* Features: 12 season climate, 3 soil, 2 yield lags.
* Split by year: train ≤ 2015, validation 2016–2018, test > 2018.
* Model chosen on validation RMSE only, refit on train+validation, test evaluated once.
* Seed 42; single-threaded deterministic training.

| crop | selected model | test R² | RMSE | MAE | MAPE % | R² persistence | R² trend | R² mean | meets R² ≥ 0.82 |
|---|---|---|---|---|---|---|---|---|---|
| wheat | history_3yr_mean | 0.7844 | 0.2587 | 0.2179 | 6.804 | 0.8017 | -0.0727 | -0.7778 | no |
| rice | history_last_year | 0.4102 | 0.2987 | 0.2471 | 7.867 | 0.4102 | -0.0511 | -2.21 | no |
| cotton | history_3yr_mean | 0.3317 | 0.3779 | 0.2951 | 21.9 | -0.1014 | -0.0039 | -0.0068 | no |
| maize | ridge | 0.3513 | 1.751 | 1.238 | 18.04 | 0.2871 | -0.4069 | -2.278 | no |
| sugarcane | history_last_year | 0.4988 | 7.822 | 6.101 | 8.8 | 0.4988 | -0.6822 | -2.689 | no |

Yield units are t/ha. Beating the baselines matters more than the R² value itself.

## Low / median / high bands
LightGBM quantile models (10/50/90 %) fitted on training years, widened by a conformal
adjustment from the validation years. Target coverage 80%.

| crop | coverage raw | coverage calibrated | mean band width (t/ha) | conformal q |
|---|---|---|---|---|
| wheat | 0.286 | 0.704 | 0.596 | 0.095 |
| rice | 0.09 | 0.744 | 0.72 | 0.115 |
| cotton | 0.517 | 0.517 | 0.489 | 0.153 |
| maize | 0.333 | 0.615 | 2.114 | 0.158 |
| sugarcane | 0.184 | 0.697 | 15.22 | 0.114 |

Coverage is measured on a small test set (14 districts × a few years), so it is noisy.
Calibration assumes future years behave like the validation years; a yield trend breaks that.

## Soil interpolation (`kriging_models.joblib`)
70 sample points, leave-one-out CV. Chosen variograms: {'ph': 'spherical', 'nitrogen_pct': 'gaussian', 'moisture_pct': 'gaussian'}.
Cells show RMSE / R².

| method | ph | nitrogen_pct | moisture_pct |
|---|---|---|---|
| idw | 0.1635 / 0.763 | 0.00588 / 0.829 | 1.513 / 0.608 |
| kriging_exponential | 0.07669 / 0.948 | 0.00332 / 0.946 | 1.209 / 0.750 |
| kriging_gaussian | 1.75 / -26.174 | 0.00314 / 0.951 | 1.057 / 0.809 |
| kriging_spherical | 0.0738 / 0.952 | 0.00326 / 0.948 | 1.179 / 0.762 |
| mean_baseline | 0.3405 / -0.029 | 0.01445 / -0.029 | 2.452 / -0.029 |
| random_forest | 0.1198 / 0.873 | 0.0049 / 0.882 | 1.33 / 0.697 |

## Limitations
* District-level yields: within-district differences come only from kriged soil.
* Tree models cannot extrapolate trends beyond the training range.
* SHAP values describe the model, not agronomic cause and effect.

## Library versions
| library | version |
|---|---|
| numpy | 2.4.6 |
| pandas | 2.3.3 |
| scikit-learn | 1.9.1 |
| xgboost | 3.2.0 |
| lightgbm | 4.7.0 |
| shap | 0.51.0 |
| pykrige | 1.7.3 |
