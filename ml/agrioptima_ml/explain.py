"""Per-prediction SHAP contributions for the saved point models."""
from __future__ import annotations

import logging

import numpy as np
import pandas as pd
import shap

from . import config as C
from .i18n import feature_label, tr

log = logging.getLogger("agrioptima")


def tree_or_linear_shap(artifact: dict, X: pd.DataFrame) -> tuple[np.ndarray, float]:
    """Return (contributions [n_rows, n_features], base_value) for the point model.

    Tree models use SHAP's TreeExplainer. Ridge is linear, so its exact SHAP value
    is coef * standardised feature (the training mean of each standardised feature is 0).
    """
    model, name = artifact["model"], artifact["model_name"]
    X = X[artifact["features"]]
    if name in C.HISTORY_CANDIDATES:
        # the forecast is one feature, so that feature carries the whole difference from the base
        values = np.zeros(X.shape, dtype=float)
        values[:, list(X.columns).index(model.feature)] = model.predict(X) - model.base_
        return values, float(model.base_)
    if name == "ridge":
        scaler, ridge = model[0], model[1]
        values = scaler.transform(X) * ridge.coef_
        return np.asarray(values, dtype=float), float(ridge.intercept_)
    try:
        explainer = shap.TreeExplainer(model)
        values = explainer.shap_values(X)
        base = float(np.ravel(explainer.expected_value)[0])
        return np.asarray(values, dtype=float), base
    except Exception as exc:  # shap/xgboost version mismatch: use the library's own TreeSHAP
        log.warning("TreeExplainer failed (%s); using native TreeSHAP", type(exc).__name__)
        if name == "xgboost":
            import xgboost as xgb

            contrib = model.get_booster().predict(xgb.DMatrix(X), pred_contribs=True)
        else:
            contrib = model.predict(X, pred_contrib=True)
        contrib = np.asarray(contrib, dtype=float)
        return contrib[:, :-1], float(contrib[0, -1])


def _sentence(text: str) -> str:
    return text[:1].upper() + text[1:]


def top_drivers(artifact: dict, row: pd.DataFrame, k: int = 5) -> list[dict]:
    """The k features with the largest absolute contribution for one prediction."""
    values, base = tree_or_linear_shap(artifact, row)
    features = artifact["features"]
    order = np.argsort(-np.abs(values[0]), kind="stable")[:k]
    # a history forecast depends on one feature only: do not list factors with no effect
    order = [i for i in order if abs(values[0][i]) > 1e-9] or list(order[:1])
    out = []
    for i in order:
        f = features[i]
        contribution = float(values[0][i])
        meta = C.FEATURE_LABELS.get(f, {"label": f, "unit": ""})
        key = "yield.driver_raised" if contribution >= 0 else "yield.driver_lowered"
        label = feature_label(f)
        out.append(dict(
            feature=f, label=label, unit=meta["unit"], value=float(row[f].iloc[0]),
            contribution_t_ha=contribution,
            text=_sentence(tr(key, factor=label, amount=f"{abs(contribution):.2f}")),
        ))
    return out
