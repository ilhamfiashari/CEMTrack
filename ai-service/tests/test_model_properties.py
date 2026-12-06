import os
import unittest

import numpy as np
from hypothesis import given, seed, settings, strategies as st
from pydantic import ValidationError

from app.inference import Scalers
from app.main import PredictionRequest, runtime
from tests.test_api_contract import valid_payload

FUZZ_SEED = int(os.environ.get("FUZZ_SEED", "20261205"))
MODEL_SETTINGS = settings(
    max_examples=int(os.environ.get("MODEL_FUZZ_EXAMPLES", "48")),
    deadline=None,
)
GASES = ("co2", "ch4", "n2o")
FUELS = st.sampled_from(("data_bensin", "data_diesel"))


class ModelPropertiesTest(unittest.TestCase):
    @seed(FUZZ_SEED)
    @MODEL_SETTINGS
    @given(
        st.tuples(*(st.integers(-128, 128) for _ in GASES)),
        st.tuples(*(st.integers(0, 128) for _ in GASES)),
        st.lists(st.tuples(*(st.integers(-8, 16) for _ in GASES)), min_size=1, max_size=12),
    )
    def test_denormalization_preserves_each_gas_scale(self, minimum, span, rows):
        maxima = [low + width for low, width in zip(minimum, span)]
        scalers = Scalers(*(endpoint for pair in zip(minimum, maxima) for endpoint in pair))
        values = np.asarray(rows, dtype=np.float32) / 8
        expected = [
            [low + width * value / 8 for low, width, value in zip(minimum, span, row)]
            for row in rows
        ]

        np.testing.assert_array_equal(scalers.denormalize(values), expected)

    @seed(FUZZ_SEED + 1)
    @MODEL_SETTINGS
    @given(
        st.sampled_from(("LSTM", "N-BEATS")),
        st.lists(st.integers(-16, 32), min_size=1, max_size=16),
        st.integers(1, 8),
    )
    def test_real_model_forecast_preserves_shape_and_additive_totals(self, model, values, steps):
        window = np.resize(np.asarray(values, dtype=np.float32) / 16, (24, 23))
        timesteps = window.tolist()
        scalers = Scalers(0, 16, 2, 10, -1, 3)

        output = runtime.recursive_forecast(model, timesteps, scalers, steps=steps)

        predicted = np.asarray([output[gas + "_daily"] for gas in GASES])
        actual = np.asarray([output["actual_" + gas + "_daily"] for gas in GASES])
        self.assertEqual(predicted.shape, (3, steps))
        self.assertEqual(actual.shape, (3, 24))
        self.assertTrue(np.isfinite(predicted).all())
        np.testing.assert_allclose(predicted.sum(axis=0), output["daily_totals"], rtol=1e-5)
        np.testing.assert_allclose(predicted.sum(axis=1), [output[gas] for gas in GASES], rtol=1e-5)
        np.testing.assert_array_equal(actual, (window[:, 7:10] * [16, 8, 4] + [0, 2, -1]).T)
        np.testing.assert_array_equal(timesteps, window)

    @seed(FUZZ_SEED + 2)
    @MODEL_SETTINGS
    @given(FUELS, st.integers(0, 23), st.sampled_from((0, 1, 22, 24, 31)))
    def test_prediction_contract_rejects_a_single_malformed_feature_row(self, fuel, index, columns):
        payload = valid_payload()
        payload[fuel][index] = [0.0] * columns

        with self.assertRaises(ValidationError) as error:
            PredictionRequest(**payload)

        self.assertEqual([item["loc"] for item in error.exception.errors()], [(fuel,)])
