import unittest
from unittest.mock import patch

import numpy as np
from pydantic import ValidationError

from app.inference import Scalers, _sigmoid
from app.main import PredictionRequest, health, predict, runtime


def valid_payload(**overrides):
    payload = {
        "model_type": "LSTM",
        "data_bensin": [[0.0] * 23 for _ in range(24)],
        "data_diesel": [[0.0] * 23 for _ in range(24)],
        "scalers": {
            "co2_max": 100.0,
            "co2_min": 0.0,
            "ch4_max": 10.0,
            "ch4_min": 0.0,
            "n2o_max": 1.0,
            "n2o_min": 0.0,
        },
    }
    payload.update(overrides)
    return payload


class ApiContractTest(unittest.TestCase):
    def test_health_contract_does_not_expose_documentation_or_state(self):
        self.assertEqual(
            health(),
            {"status": "ok", "models": ["LSTM", "N-BEATS"]},
        )

    def test_request_accepts_both_supported_models(self):
        for model_type in ("LSTM", "N-BEATS"):
            with self.subTest(model_type=model_type):
                request = PredictionRequest(**valid_payload(model_type=model_type))
                self.assertEqual(request.model_type, model_type)

    def test_request_rejects_unsupported_model(self):
        with self.assertRaises(ValidationError):
            PredictionRequest(**valid_payload(model_type="CNN"))

    def test_request_requires_exactly_twenty_four_timesteps(self):
        for count in (23, 25):
            with self.subTest(count=count), self.assertRaises(ValidationError):
                PredictionRequest(
                    **valid_payload(data_bensin=[[0.0] * 23 for _ in range(count)])
                )

    def test_request_requires_exactly_twenty_three_features_per_timestep(self):
        malformed = [[0.0] * 23 for _ in range(24)]
        malformed[7] = [0.0] * 22

        with self.assertRaisesRegex(
            ValidationError, "each timestep must contain exactly 23 features"
        ):
            PredictionRequest(**valid_payload(data_diesel=malformed))

    def test_predict_dispatches_both_fuel_windows_with_same_model_and_scalers(self):
        request = PredictionRequest(**valid_payload(model_type="N-BEATS"))
        forecast = {
            "co2": 1.0,
            "ch4": 2.0,
            "n2o": 3.0,
            "daily_totals": [],
            "co2_daily": [],
            "ch4_daily": [],
            "n2o_daily": [],
            "actual_co2_daily": [],
            "actual_ch4_daily": [],
            "actual_n2o_daily": [],
        }

        with patch.object(runtime, "recursive_forecast", return_value=forecast) as mocked:
            response = predict(request)

        self.assertEqual(response["model_type"], "N-BEATS")
        self.assertEqual(response["bensin"], forecast)
        self.assertEqual(response["diesel"], forecast)
        self.assertEqual(mocked.call_count, 2)
        for model_type, timesteps, scalers in (call.args for call in mocked.call_args_list):
            self.assertEqual(model_type, "N-BEATS")
            self.assertEqual(len(timesteps), 24)
            self.assertIsInstance(scalers, Scalers)

    def test_scaler_denormalization_uses_independent_bounds_for_each_gas(self):
        scalers = Scalers(10.0, 20.0, 100.0, 120.0, -2.0, 2.0)
        actual = scalers.denormalize(np.array([[0.0, 0.5, 1.0]], dtype=np.float32))
        np.testing.assert_allclose(actual, [[10.0, 110.0, 2.0]])

    def test_sigmoid_is_finite_on_both_extreme_branches(self):
        actual = _sigmoid(np.array([-1000.0, 0.0, 1000.0], dtype=np.float32))
        self.assertTrue(np.isfinite(actual).all())
        np.testing.assert_allclose(actual, [0.0, 0.5, 1.0], atol=1e-7)


if __name__ == "__main__":
    unittest.main()
