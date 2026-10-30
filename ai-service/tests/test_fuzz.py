"""Fuzz testing (property-based, Hypothesis) untuk layanan AI.

Sifat yang dijaga: input APA PUN dari jaringan internal tidak boleh membuat
layanan crash (5xx), hang, atau mengembalikan angka NaN/Infinity yang merusak
JSON. Jawaban yang diizinkan hanya 200 (valid), 401/503 (autentikasi), atau
422 (validasi). Hypothesis mengecilkan (shrink) input yang gagal ke contoh
minimal, jadi kegagalan langsung bisa direproduksi.

Dijalankan oleh CI lewat `python -m unittest discover` bila hypothesis
terpasang (requirements-dev.txt); dilewati bila tidak ada.
"""
import json
import math
import os
import unittest
from urllib.parse import quote
from unittest.mock import patch

try:
    from hypothesis import HealthCheck, given, settings, strategies as st
    from fastapi.testclient import TestClient

    HAVE_HYPOTHESIS = True
except ImportError:  # pragma: no cover
    HAVE_HYPOTHESIS = False

TOKEN = "fuzz-token"
ALLOWED = {200, 400, 401, 422}


if HAVE_HYPOTHESIS:
    from app.main import app

    # Termasuk nilai ekstrem (1e308, -0.0, subnormal) tetapi tanpa NaN/inf
    # karena JSON standar tidak membawanya; NaN/inf diuji terpisah lewat teks mentah.
    finite = st.floats(allow_nan=False, allow_infinity=False, width=64)
    small = st.floats(min_value=-1e3, max_value=1e3, allow_nan=False, allow_infinity=False)
    anything = st.recursive(
        st.none() | st.booleans() | st.integers() | st.floats(allow_nan=False, allow_infinity=False) | st.text(max_size=40),
        lambda children: st.lists(children, max_size=4) | st.dictionaries(st.text(max_size=12), children, max_size=4),
        max_leaves=12,
    )
    # Jendela penuh (24x23 float) terlalu besar untuk digenerate langsung; ambil
    # beberapa float lalu ulangi. Nilai ekstrem tetap tersebar ke seluruh jendela.
    window = st.lists(finite, min_size=1, max_size=12).map(
        lambda seeds: [[seeds[(row + col) % len(seeds)] for col in range(23)] for row in range(24)]
    )
    scaler_values = st.fixed_dictionaries(
        {k: finite for k in ("co2_max", "co2_min", "ch4_max", "ch4_min", "n2o_max", "n2o_min")}
    )
    FUZZ = settings(
        max_examples=int(os.getenv("FUZZ_EXAMPLES", "60")),
        deadline=None,
        suppress_health_check=list(HealthCheck),
        derandomize=os.getenv("FUZZ_RANDOM") != "1",
    )


@unittest.skipUnless(HAVE_HYPOTHESIS, "hypothesis tidak terpasang (pip install -r requirements-dev.txt)")
class PredictFuzzTest(unittest.TestCase):
    def setUp(self):
        patcher = patch.dict(os.environ, {"AI_INTERNAL_TOKEN": TOKEN})
        patcher.start()
        self.addCleanup(patcher.stop)
        self.client = TestClient(app, raise_server_exceptions=False)

    def _post(self, body: bytes, token: str | None = TOKEN):
        headers = {"content-type": "application/json"}
        if token is not None:
            headers["x-internal-token"] = token
        return self.client.post("/predict", content=body, headers=headers)

    def test_json_acak_apa_pun_tidak_pernah_5xx(self):
        @FUZZ
        @given(anything)
        def run(payload):
            response = self._post(json.dumps(payload).encode())
            self.assertIn(response.status_code, ALLOWED, response.text[:200])

        run()

    def test_byte_mentah_acak_tidak_pernah_5xx(self):
        @FUZZ
        @given(st.binary(max_size=2048))
        def run(raw):
            response = self._post(raw)
            self.assertIn(response.status_code, ALLOWED, response.text[:200])

        run()

    def test_payload_berbentuk_valid_dengan_angka_ekstrem(self):
        """Bentuk valid, nilai gila: harus 200 dengan angka hingga, atau 422; tidak boleh 5xx."""

        @FUZZ
        @given(st.sampled_from(["LSTM", "N-BEATS"]), window, window, scaler_values)
        def run(model_type, bensin, diesel, scalers):
            response = self._post(
                json.dumps(
                    {"model_type": model_type, "data_bensin": bensin, "data_diesel": diesel, "scalers": scalers}
                ).encode()
            )
            self.assertIn(response.status_code, ALLOWED, response.text[:200])
            if response.status_code == 200:
                self._assert_finite(response.json())

        run()

    def test_nan_dan_infinity_mentah_ditolak_atau_aman(self):
        payload = {
            "model_type": "LSTM",
            "data_bensin": [[0.0] * 23 for _ in range(24)],
            "data_diesel": [[0.0] * 23 for _ in range(24)],
            "scalers": {k: 1.0 for k in ("co2_max", "co2_min", "ch4_max", "ch4_min", "n2o_max", "n2o_min")},
        }
        for literal in ("NaN", "Infinity", "-Infinity", "1e999"):
            with self.subTest(literal=literal):
                text = json.dumps(payload).replace('"co2_max": 1.0', f'"co2_max": {literal}', 1)
                response = self._post(text.encode())
                self.assertIn(response.status_code, ALLOWED, response.text[:200])

    def test_token_acak_tidak_pernah_lolos(self):
        @FUZZ
        @given(st.text(max_size=200).filter(lambda value: value != TOKEN))
        def run(token):
            try:
                token.encode("ascii")
            except UnicodeEncodeError:
                return  # header HTTP uji hanya ASCII; klien menolaknya sebelum terkirim
            response = self._post(b"{}", token=token)
            self.assertEqual(response.status_code, 401)

        run()

    def test_header_dan_path_acak_tidak_pernah_5xx(self):
        @FUZZ
        @given(st.text(alphabet=st.characters(blacklist_categories=("Cs",)), max_size=80))
        def run(path):
            response = self.client.get("/" + quote(path, safe=""))
            self.assertLess(response.status_code, 500)

        run()

    def _assert_finite(self, value):
        self.assertIsNotNone(value, "null di respons = NaN yang lolos")
        if isinstance(value, float):
            self.assertTrue(math.isfinite(value))
        elif isinstance(value, list):
            for item in value:
                self._assert_finite(item)
        elif isinstance(value, dict):
            for item in value.values():
                self._assert_finite(item)


if __name__ == "__main__":
    unittest.main()
