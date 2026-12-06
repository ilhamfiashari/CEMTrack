import os
import unittest
from unittest.mock import patch

import numpy as np
from fastapi.testclient import TestClient

from app.inference import Scalers
from app.main import app, runtime
from tests.test_api_contract import valid_payload


class PredictionRegressionTest(unittest.TestCase):
    def test_non_finite_result_from_either_fuel_window_returns_422(self):
        client = TestClient(app)
        finite = {"co2_daily": [1.0]}
        for fuel_index in (0, 1):
            with self.subTest(fuel_index=fuel_index):
                results = [finite, finite]
                results[fuel_index] = {"co2_daily": [1.0, float("nan")]}
                with (
                    patch.dict(os.environ, {"AI_INTERNAL_TOKEN": "test-service"}),
                    patch.object(runtime, "recursive_forecast", side_effect=results),
                ):
                    response = client.post(
                        "/predict",
                        headers={"X-Internal-Token": "test-service"},
                        json=valid_payload(),
                    )

                self.assertEqual(response.status_code, 422)
                self.assertEqual(
                    response.json(), {"detail": "input produces a non-finite forecast"}
                )

    def test_recursive_window_feeds_back_predictions_and_preserves_other_features(self):
        window = np.arange(24 * 23, dtype=np.float32).reshape(24, 23) / 1000
        first = np.array([0.125, 0.25, 0.5], dtype=np.float32)
        second = np.array([0.25, 0.5, 0.75], dtype=np.float32)
        scalers = Scalers(0, 8, 0, 16, 0, 32)

        with patch.object(runtime, "predict", side_effect=[first, second]) as predict:
            result = runtime.recursive_forecast(
                "N-BEATS", window.tolist(), scalers, steps=2
            )

        first_model, first_window = predict.call_args_list[0].args
        second_model, second_window = predict.call_args_list[1].args
        self.assertEqual((first_model, second_model), ("N-BEATS", "N-BEATS"))
        np.testing.assert_array_equal(first_window, window)
        np.testing.assert_array_equal(second_window[:-1], window[1:])
        np.testing.assert_array_equal(second_window[-1, :7], window[-1, :7])
        np.testing.assert_array_equal(second_window[-1, 7:10], first)
        np.testing.assert_array_equal(second_window[-1, 10:], window[-1, 10:])
        self.assertEqual(result["daily_totals"], [21.0, 34.0])
        self.assertEqual(
            [result[gas] for gas in ("co2", "ch4", "n2o")], [3.0, 12.0, 40.0]
        )
        np.testing.assert_array_equal(result["actual_co2_daily"], window[:, 7] * 8)
