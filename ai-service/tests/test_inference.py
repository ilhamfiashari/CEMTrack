import unittest
from pathlib import Path

import numpy as np

from app.inference import ModelRuntime, Scalers


class InferenceTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.runtime = ModelRuntime(
            Path(__file__).parents[1] / "models" / "cemtrack_models.npz"
        )

    def test_both_models_produce_three_finite_values(self):
        window = np.random.default_rng(42).random((24, 23), dtype=np.float32)
        for model_type in ("LSTM", "N-BEATS"):
            prediction = self.runtime.predict(model_type, window)
            self.assertEqual(prediction.shape, (3,))
            self.assertTrue(np.isfinite(prediction).all())

    def test_recursive_forecast_matches_mobile_response_shape(self):
        window = np.zeros((24, 23), dtype=np.float32).tolist()
        scalers = Scalers(0, 100, 0, 10, 0, 1)
        result = self.runtime.recursive_forecast("LSTM", window, scalers)

        self.assertEqual(len(result["daily_totals"]), 48)
        self.assertEqual(len(result["co2_daily"]), 48)
        self.assertEqual(len(result["actual_co2_daily"]), 24)


if __name__ == "__main__":
    unittest.main()
