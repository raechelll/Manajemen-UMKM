"""Reproducible, leakage-safe demand forecasting utilities.

All model evaluation is chronological.  Empty sales days remain in the series
as zero demand and outliers are reported, never silently removed.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import date
from math import sqrt
from typing import Any

import numpy as np
from sklearn.ensemble import RandomForestRegressor
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
from statsmodels.tsa.arima.model import ARIMA


@dataclass(frozen=True)
class ForecastEvaluation:
    forecast: np.ndarray
    metadata: dict[str, Any]


def _fit_predict(
    history: np.ndarray, steps: int, algorithm: str, params: dict[str, Any]
) -> np.ndarray:
    x = np.arange(len(history)).reshape(-1, 1)
    future = np.arange(len(history), len(history) + steps).reshape(-1, 1)
    if algorithm == "LINEAR_REGRESSION":
        return LinearRegression().fit(x, history).predict(future)
    if algorithm == "RANDOM_FOREST":
        depth = params.get("max_depth", 10)
        model = RandomForestRegressor(
            n_estimators=min(max(int(params.get("n_estimators", 100)), 10), 500),
            max_depth=None if depth is None else min(max(int(depth), 1), 50),
            random_state=42,
            n_jobs=1,
        ).fit(x, history)
        return model.predict(future)
    if algorithm != "ARIMA":
        raise ValueError(f"Unsupported algorithm: {algorithm}")
    order = params.get("order", [1, 1, 1])
    if not isinstance(order, list) or len(order) != 3:
        order = [1, 1, 1]
    safe_order = tuple(min(max(int(item), 0), 5) for item in order)
    fitted = ARIMA(history, order=safe_order).fit()
    return np.asarray(fitted.forecast(steps=steps), dtype=float)


def calculate_metrics(actual: np.ndarray, predicted: np.ndarray) -> dict[str, float | None]:
    actual = np.asarray(actual, dtype=float)
    predicted = np.asarray(predicted, dtype=float)
    nonzero = actual != 0
    denominator = float(np.sum(np.abs(actual)))
    return {
        "mae": round(float(mean_absolute_error(actual, predicted)), 4),
        "rmse": round(float(sqrt(mean_squared_error(actual, predicted))), 4),
        "mape": (
            round(float(np.mean(np.abs((actual[nonzero] - predicted[nonzero]) / actual[nonzero])) * 100), 4)
            if np.any(nonzero)
            else None
        ),
        "wape": (
            round(float(np.sum(np.abs(actual - predicted)) / denominator * 100), 4)
            if denominator > 0
            else None
        ),
        "r2": (
            round(float(r2_score(actual, predicted)), 4)
            if len(actual) >= 2 and float(np.var(actual)) > 0
            else None
        ),
    }


def count_iqr_outliers(values: np.ndarray) -> int:
    values = np.asarray(values, dtype=float)
    if len(values) < 4:
        return 0
    q1, q3 = np.percentile(values, [25, 75])
    iqr = q3 - q1
    if iqr == 0:
        return int(np.count_nonzero(values > q3))
    lower, upper = q1 - 1.5 * iqr, q3 + 1.5 * iqr
    return int(np.count_nonzero((values < lower) | (values > upper)))


def classify_data_quality(point_count: int, active_days: int) -> str:
    if point_count < 14 or active_days < 3:
        return "INSUFFICIENT"
    if point_count < 30 or active_days < 8:
        return "MINIMAL"
    activity_ratio = active_days / point_count
    if point_count < 90 or activity_ratio < 0.4:
        return "ADEQUATE"
    return "GOOD"


def evaluate_and_forecast(
    values: np.ndarray,
    dates: list[date],
    horizon: int,
    algorithm: str,
    params: dict[str, Any] | None = None,
) -> ForecastEvaluation:
    values = np.asarray(values, dtype=float)
    params = params or {}
    if len(values) != len(dates) or len(values) < 14:
        raise ValueError("At least 14 chronological daily points are required")
    if not np.all(np.isfinite(values)) or np.any(values < 0):
        raise ValueError("Demand series must contain finite non-negative values")

    active_days = int(np.count_nonzero(values))
    quality = classify_data_quality(len(values), active_days)
    if quality == "INSUFFICIENT":
        raise ValueError("At least three active sales days are required")

    actual_parts: list[np.ndarray] = []
    predicted_parts: list[np.ndarray] = []
    baseline_parts: list[np.ndarray] = []
    folds: list[dict[str, Any]] = []

    if len(values) >= 42:
        evaluation_method = "ROLLING_ORIGIN"
        initial_train = max(28, int(len(values) * 0.6))
        test_window = 7
        train_end = initial_train
        while train_end < len(values):
            test_end = min(train_end + test_window, len(values))
            if test_end - train_end < 2:
                break
            fold_actual = values[train_end:test_end]
            fold_prediction = np.maximum(
                _fit_predict(values[:train_end], len(fold_actual), algorithm, params), 0
            )
            actual_parts.append(fold_actual)
            predicted_parts.append(fold_prediction)
            baseline_parts.append(np.full(len(fold_actual), float(np.mean(values[train_end - 7:train_end]))))
            folds.append(
                {
                    "training_start": dates[0].isoformat(),
                    "training_end": dates[train_end - 1].isoformat(),
                    "testing_start": dates[train_end].isoformat(),
                    "testing_end": dates[test_end - 1].isoformat(),
                    "training_size": train_end,
                    "testing_size": test_end - train_end,
                }
            )
            train_end = test_end
    else:
        evaluation_method = "CHRONOLOGICAL_HOLDOUT"
        split = min(max(7, int(len(values) * 0.8)), len(values) - 2)
        fold_actual = values[split:]
        fold_prediction = np.maximum(
            _fit_predict(values[:split], len(fold_actual), algorithm, params), 0
        )
        actual_parts.append(fold_actual)
        predicted_parts.append(fold_prediction)
        baseline_parts.append(np.full(len(fold_actual), float(np.mean(values[split - 7:split]))))
        folds.append(
            {
                "training_start": dates[0].isoformat(),
                "training_end": dates[split - 1].isoformat(),
                "testing_start": dates[split].isoformat(),
                "testing_end": dates[-1].isoformat(),
                "training_size": split,
                "testing_size": len(values) - split,
            }
        )

    actual = np.concatenate(actual_parts)
    evaluated = np.concatenate(predicted_parts)
    metrics = calculate_metrics(actual, evaluated)
    baseline_metrics = calculate_metrics(actual, np.concatenate(baseline_parts))
    model_mae = float(mean_absolute_error(actual, evaluated))
    baseline_mae = float(mean_absolute_error(actual, np.concatenate(baseline_parts)))
    forecast = np.maximum(_fit_predict(values, horizon, algorithm, params), 0)
    first_fold, last_fold = folds[0], folds[-1]
    metadata: dict[str, Any] = {
        **metrics,
        "baseline": {
            "method": "SEVEN_DAY_MEAN",
            **baseline_metrics,
            "model_beats_baseline": model_mae < baseline_mae,
            "mae_improvement_percent": round((baseline_mae - model_mae) / baseline_mae * 100, 2) if baseline_mae > 0 else None,
        },
        "jumlah_data": len(values),
        "jumlah_training": first_fold["training_size"],
        "jumlah_testing": int(sum(fold["testing_size"] for fold in folds)),
        "training_start": first_fold["training_start"],
        "training_end": first_fold["training_end"],
        "testing_start": first_fold["testing_start"],
        "testing_end": last_fold["testing_end"],
        "evaluation_method": evaluation_method,
        "fold_count": len(folds),
        "folds": folds,
        "data_quality": quality,
        "historical_points": len(values),
        "active_sales_days": active_days,
        "coverage_days": len(values),
        "possible_outlier_count": count_iqr_outliers(values),
        "preprocessing": {
            "frequency": "DAILY",
            "missing_days": "ZERO_FILL",
            "outliers": "IQR_FLAG_ONLY",
            "negative_forecast": "CLIP_TO_ZERO",
        },
    }
    return ForecastEvaluation(forecast=forecast, metadata=metadata)
