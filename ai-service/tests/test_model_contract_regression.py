import os
import unittest
from unittest.mock import patch

import numpy as np
from fastapi.testclient import TestClient

from app.main import app, runtime
from tests.test_api_contract import valid_payload


class ModelContractRegressionTest(unittest.TestCase):
    def test_fixed_reference_window_keeps_the_shipped_models_numerically_stable(self):
        window = (np.arange(24 * 23, dtype=np.float32).reshape(24, 23) % 16) / 16
        expected = {
            "LSTM": [0.16601855, 0.15221646, 0.11127824],
            "N-BEATS": [0.11140110, 0.10822634, 0.14265747],
        }

        for model, prediction in expected.items():
            with self.subTest(model=model):
                actual = runtime.predict(model, window)
                self.assertEqual(actual.shape, (3,))
                np.testing.assert_allclose(actual, prediction, rtol=2e-5, atol=2e-6)

    def test_switching_fuel_windows_switches_forecasts_without_mixing_them(self):
        payload = valid_payload(model_type="N-BEATS")
        payload["data_diesel"] = [[0.25] * 23 for _ in range(24)]
        swapped = {
            **payload,
            "data_bensin": payload["data_diesel"],
            "data_diesel": payload["data_bensin"],
        }
        token = "model-contract-fixture"
        with (
            patch.dict(os.environ, {"AI_INTERNAL_TOKEN": token}),
            TestClient(app) as client,
        ):
            headers = {"X-Internal-Token": token}
            original = client.post("/predict", json=payload, headers=headers)
            reordered = client.post("/predict", json=swapped, headers=headers)

        self.assertEqual(original.status_code, 200)
        self.assertEqual(reordered.status_code, 200)
        first, second = original.json(), reordered.json()
        self.assertEqual(first["model_type"], second["model_type"])
        self.assertEqual(first["bensin"], second["diesel"])
        self.assertEqual(first["diesel"], second["bensin"])
        self.assertNotEqual(first["bensin"]["co2_daily"], first["diesel"]["co2_daily"])

    def test_incorrect_row_length_bypasses_inference_and_keeps_error_contract(self):
        payload = valid_payload()
        payload["data_diesel"][5] = [0.0] * 22
        token = "model-contract-fixture"
        with (
            patch.dict(os.environ, {"AI_INTERNAL_TOKEN": token}),
            patch.object(runtime, "recursive_forecast") as forecast,
            TestClient(app) as client,
        ):
            response = client.post(
                "/predict", json=payload, headers={"X-Internal-Token": token}
            )

        self.assertEqual(response.status_code, 422)
        detail = response.json()["detail"]
        self.assertEqual([item["loc"] for item in detail], [["body", "data_diesel"]])
        self.assertTrue(all(set(item) == {"loc", "msg"} for item in detail))
        forecast.assert_not_called()
