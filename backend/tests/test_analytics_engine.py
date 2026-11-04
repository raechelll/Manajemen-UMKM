from datetime import date, timedelta

import numpy as np

from app.services.analytics_engine import (
    calculate_metrics,
    classify_data_quality,
    evaluate_and_forecast,
)


def daily_dates(count: int) -> list[date]:
    start = date(2026, 1, 1)
    return [start + timedelta(days=index) for index in range(count)]


def test_zero_actuals_do_not_break_percentage_metrics() -> None:
    metrics = calculate_metrics(np.array([0, 0, 10, 20]), np.array([3, 0, 8, 22]))
    assert metrics["mape"] == 15.0
    assert metrics["wape"] == 23.3333
    assert metrics["mae"] == 1.75


def test_holdout_is_chronological_and_reports_reproducible_metadata() -> None:
    values = np.array([0, 2, 0, 3, 0, 4, 0, 5, 0, 6, 0, 7, 0, 8, 0, 9, 0, 10, 0, 11], dtype=float)
    result = evaluate_and_forecast(values, daily_dates(len(values)), 5, "LINEAR_REGRESSION")
    metadata = result.metadata

    assert metadata["evaluation_method"] == "CHRONOLOGICAL_HOLDOUT"
    assert metadata["training_end"] < metadata["testing_start"]
    assert metadata["jumlah_training"] + metadata["jumlah_testing"] == len(values)
    assert metadata["preprocessing"]["missing_days"] == "ZERO_FILL"
    assert metadata["preprocessing"]["outliers"] == "IQR_FLAG_ONLY"
    assert len(result.forecast) == 5
    assert np.all(result.forecast >= 0)


def test_rolling_origin_never_leaks_future_observations() -> None:
    values = np.array(([0, 3, 0, 4, 2, 0, 5] * 8), dtype=float)
    result = evaluate_and_forecast(
        values,
        daily_dates(len(values)),
        7,
        "RANDOM_FOREST",
        {"n_estimators": 25, "max_depth": 4},
    )
    metadata = result.metadata

    assert metadata["evaluation_method"] == "ROLLING_ORIGIN"
    assert metadata["fold_count"] >= 2
    for fold in metadata["folds"]:
        assert fold["training_end"] < fold["testing_start"]
        assert fold["training_size"] < len(values)

    repeated = evaluate_and_forecast(
        values,
        daily_dates(len(values)),
        7,
        "RANDOM_FOREST",
        {"n_estimators": 25, "max_depth": 4},
    )
    np.testing.assert_allclose(result.forecast, repeated.forecast)


def test_sparse_series_and_outlier_are_reported_not_silently_removed() -> None:
    values = np.zeros(35, dtype=float)
    values[[2, 10, 20, 30]] = [1, 2, 3, 100]
    result = evaluate_and_forecast(values, daily_dates(35), 3, "LINEAR_REGRESSION")

    assert result.metadata["data_quality"] == "MINIMAL"
    assert result.metadata["historical_points"] == 35
    assert result.metadata["active_sales_days"] == 4
    assert result.metadata["possible_outlier_count"] >= 1


def test_insufficient_data_is_rejected_instead_of_fabricated() -> None:
    assert classify_data_quality(13, 10) == "INSUFFICIENT"
    values = np.zeros(20, dtype=float)
    values[[1, 12]] = [5, 7]
    try:
        evaluate_and_forecast(values, daily_dates(20), 3, "LINEAR_REGRESSION")
    except ValueError as exc:
        assert "three active sales days" in str(exc)
    else:
        raise AssertionError("Sparse data with fewer than three active days must be rejected")
