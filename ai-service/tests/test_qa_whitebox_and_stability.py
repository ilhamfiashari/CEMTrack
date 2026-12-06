import concurrent.futures
import os
import unittest

import numpy as np
from fastapi.testclient import TestClient
from hypothesis import given, seed, settings, strategies as st

from app.inference import Scalers
from app.main import app, runtime
from tests.test_api_contract import valid_payload

FUZZ_SEED = int(os.environ.get("FUZZ_SEED", "20261205"))
STABILITY_SETTINGS = settings(
    max_examples=int(os.environ.get("MODEL_FUZZ_EXAMPLES", "48")),
    deadline=None,
)


class QaWhiteboxAndStabilityTest(unittest.TestCase):
    def setUp(self):
        self.client = TestClient(app)
        self._prev_token = os.environ.get("AI_INTERNAL_TOKEN")
        os.environ["AI_INTERNAL_TOKEN"] = "qa-v2-internal-secret"

    def tearDown(self):
        if self._prev_token is None:
            os.environ.pop("AI_INTERNAL_TOKEN", None)
        else:
            os.environ["AI_INTERNAL_TOKEN"] = self._prev_token

    @seed(FUZZ_SEED + 10)
    @STABILITY_SETTINGS
    @given(
        st.sampled_from(("LSTM", "N-BEATS")),
        st.floats(min_value=-50.0, max_value=50.0, allow_nan=False, allow_infinity=False),
        st.floats(min_value=0.0, max_value=1e5, allow_nan=False, allow_infinity=False),
        st.integers(min_value=1, max_value=12),
    )
    def test_fz14_extreme_bounded_inputs_preserve_finiteness_and_additive_invariants(
        self, model_type, base_val, span, horizon
    ):
        window = np.full((24, 23), base_val, dtype=np.float32).tolist()
        scalers = Scalers(
            co2_min=0.0,
            co2_max=span,
            ch4_min=0.0,
            ch4_max=span * 0.1,
            n2o_min=0.0,
            n2o_max=span * 0.05,
        )
        out = runtime.recursive_forecast(model_type, window, scalers, steps=horizon)
        co2 = np.asarray(out["co2_daily"], dtype=np.float64)
        ch4 = np.asarray(out["ch4_daily"], dtype=np.float64)
        n2o = np.asarray(out["n2o_daily"], dtype=np.float64)
        daily = np.asarray(out["daily_totals"], dtype=np.float64)

        self.assertEqual(len(daily), horizon)
        self.assertTrue(np.isfinite(co2).all())
        self.assertTrue(np.isfinite(ch4).all())
        self.assertTrue(np.isfinite(n2o).all())
        self.assertTrue(np.isfinite(daily).all())
        np.testing.assert_allclose(co2 + ch4 + n2o, daily, rtol=1e-4, atol=1e-4)
        np.testing.assert_allclose(co2.sum(), out["co2"], rtol=1e-4, atol=1e-4)
        np.testing.assert_allclose(ch4.sum(), out["ch4"], rtol=1e-4, atol=1e-4)
        np.testing.assert_allclose(n2o.sum(), out["n2o"], rtol=1e-4, atol=1e-4)

    def test_rg14_concurrent_predictions_are_deterministic_and_isolated(self):
        headers = {"x-internal-token": "qa-v2-internal-secret"}

        def make_req(model_type: str, bias: float) -> dict:
            p = valid_payload()
            p["model_type"] = model_type
            p["data_bensin"] = [[bias + (i * 0.01) for _ in range(23)] for i in range(24)]
            p["data_diesel"] = [[bias + 0.5 + (i * 0.01) for _ in range(23)] for i in range(24)]
            return p

        p_lstm = make_req("LSTM", 0.15)
        p_nbeats = make_req("N-BEATS", 0.25)

        ref_lstm = self.client.post("/predict", json=p_lstm, headers=headers)
        ref_nbeats = self.client.post("/predict", json=p_nbeats, headers=headers)
        self.assertEqual(ref_lstm.status_code, 200)
        self.assertEqual(ref_nbeats.status_code, 200)
        ref_lstm_json = ref_lstm.json()
        ref_nbeats_json = ref_nbeats.json()

        def call_api(idx: int):
            payload = p_lstm if idx % 2 == 0 else p_nbeats
            resp = self.client.post("/predict", json=payload, headers=headers)
            return idx, resp.status_code, resp.json()

        with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
            results = list(pool.map(call_api, range(12)))

        for idx, status, body in results:
            self.assertEqual(status, 200)
            expected = ref_lstm_json if idx % 2 == 0 else ref_nbeats_json
            self.assertEqual(body, expected)

    def test_rg15_http_boundaries_methods_bounds_and_zero_span_scalers(self):
        headers = {"x-internal-token": "qa-v2-internal-secret"}

        # Wrong HTTP methods
        self.assertEqual(self.client.get("/predict", headers=headers).status_code, 405)
        self.assertEqual(self.client.post("/health").status_code, 405)

        # Case-sensitive model_type rejected
        bad_model = valid_payload()
        bad_model["model_type"] = "lstm"
        self.assertEqual(self.client.post("/predict", json=bad_model, headers=headers).status_code, 422)

        # Exact +-1e9 scaler boundary accepted vs out-of-bounds rejected
        edge_ok = valid_payload()
        edge_ok["scalers"]["co2_max"] = 1e9
        edge_ok["scalers"]["co2_min"] = -1e9
        resp_edge = self.client.post("/predict", json=edge_ok, headers=headers)
        self.assertIn(resp_edge.status_code, (200, 422))
        self.assertNotEqual(resp_edge.status_code, 500)

        edge_over = valid_payload()
        edge_over["scalers"]["co2_max"] = 1.0001e9
        resp_over = self.client.post("/predict", json=edge_over, headers=headers)
        self.assertEqual(resp_over.status_code, 422)
        self.assertIn("detail", resp_over.json())

        # Zero-span scaler (min == max) yields exact constant min for all 48 forecast days
        zero_span = valid_payload()
        zero_span["scalers"] = {
            "co2_min": 12.5,
            "co2_max": 12.5,
            "ch4_min": 1.25,
            "ch4_max": 1.25,
            "n2o_min": 0.5,
            "n2o_max": 0.5,
        }
        resp_zero = self.client.post("/predict", json=zero_span, headers=headers)
        self.assertEqual(resp_zero.status_code, 200)
        body = resp_zero.json()
        self.assertEqual(len(body["bensin"]["co2_daily"]), 48)
        self.assertTrue(all(abs(v - 12.5) < 1e-5 for v in body["bensin"]["co2_daily"]))
        self.assertAlmostEqual(body["bensin"]["co2"], 12.5 * 48, places=3)
        self.assertAlmostEqual(body["bensin"]["ch4"], 1.25 * 48, places=3)
        self.assertAlmostEqual(body["bensin"]["n2o"], 0.5 * 48, places=3)


if __name__ == "__main__":
    unittest.main()
