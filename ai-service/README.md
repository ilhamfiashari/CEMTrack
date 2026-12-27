# CEMTrack AI Inference Service

Service internal FastAPI untuk inference **LSTM** dan **N-BEATS** pada laporan prediksi emisi CEMTrack. Service berjalan di `127.0.0.1:8100`; Laravel adalah satu-satunya caller yang diizinkan dan mengakses endpoint prediksi menggunakan shared internal token.

Runtime produksi memakai bobot NumPy pada `models/cemtrack_models.npz` yang diekspor dari model TFLite. Pendekatan ini menghindari kebutuhan Flex delegate pada runtime LSTM dan menjaga ukuran dependency tetap sesuai kapasitas VPS.

## Struktur

```text
ai-service/
├── app/main.py                 FastAPI, schema request, dan autentikasi token
├── app/inference.py            Runtime model, scaler, dan recursive forecast
├── models/cemtrack_models.npz  Artifact bobot inference
├── scripts/export_tflite_weights.py
├── tests/                      Unit test inference dan keamanan
├── requirements.txt
└── cemtrack-ai.service         Unit systemd produksi
```

## Setup dan Menjalankan

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt

AI_INTERNAL_TOKEN=development-token \
  .venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8100
```

Jangan bind service ke `0.0.0.0` pada produksi. Port 8100 tidak dirancang sebagai API publik.

## Endpoint

| Method | Path | Autentikasi | Fungsi |
|---|---|---|---|
| GET | `/health` | Tidak | Status service dan daftar model |
| POST | `/predict` | Header `X-Internal-Token` | Prediksi bensin dan diesel memakai LSTM/N-BEATS |

Payload `/predict` membutuhkan:

- `model_type`: `LSTM` atau `N-BEATS`
- `data_bensin`: tepat 24 timestep × 23 fitur
- `data_diesel`: tepat 24 timestep × 23 fitur
- `scalers`: nilai min/max untuk CO2, CH4, dan N2O

Jika token server belum dikonfigurasi, service gagal tertutup dengan HTTP `503`. Token kosong/salah menghasilkan HTTP `401`.

## Integrasi dengan Laravel

Gunakan nilai token yang sama pada kedua service:

```dotenv
# AI service, misalnya /etc/cemtrack-ai.env
AI_INTERNAL_TOKEN=token-rahasia-yang-kuat

# backend/.env
AI_INFERENCE_URL=http://127.0.0.1:8100
AI_INFERENCE_TOKEN=token-rahasia-yang-kuat
```

Jangan commit nilai token asli ke repository.

## Ekspor Model

Generate ulang artifact model berikut hanya jika sumber TFLite berubah. TensorFlow dibutuhkan untuk tahap ekspor, tetapi tidak untuk runtime produksi:

```bash
python3 scripts/export_tflite_weights.py
```

## Testing

```bash
.venv/bin/python -m unittest discover -s tests -v
```

Hasil verifikasi terakhir (27 Des 2026): **30 test lulus** di empat berkas (fuzz test butuh `pip install -r requirements-dev.txt`, dilewati bila `hypothesis` tidak terpasang):

- `tests/test_inference.py` — bentuk output LSTM/N-BEATS (tiga nilai hingga), recursive forecast sesuai bentuk respons mobile, denormalisasi scaler independen per gas, dan `sigmoid` stabil pada nilai ekstrem.
- `tests/test_api_contract.py` — kontrak HTTP: `/health` tidak membuka dokumentasi/state, model tidak dikenal ditolak, tepat 24 timestep x 23 fitur, dan kedua jendela bahan bakar dijalankan dengan model dan scaler yang sama.
- `tests/test_fuzz.py` — fuzz testing (Hypothesis): JSON, byte mentah, token, dan path acak tidak boleh menghasilkan 5xx; angka ekstrem tidak boleh menghasilkan `null`/NaN pada respons 200. Jalankan dengan seed acak dan lebih banyak contoh: `FUZZ_RANDOM=1 FUZZ_EXAMPLES=500 python -m unittest tests.test_fuzz`.
- `tests/test_security.py` — fail-closed (503) saat token server kosong, 401 untuk token klien kosong/salah, dan token benar diterima.

Line coverage belum diukur.

Catatan hasil fuzz: semua angka input dibatasi `|x| <= 1e9` dan tidak boleh NaN/Infinity (422), hasil non-finite ditolak dengan 422, dan respons 422 tidak lagi menyalin input klien (penyalinan `Infinity` membuat serialisasi JSON gagal menjadi 500).

## Produksi

Template systemd tersedia di `cemtrack-ai.service`. Simpan environment produksi di `/etc/cemtrack-ai.env`, batasi permission file tersebut, lalu jalankan service menggunakan user non-root. Setelah perubahan model atau kode, restart service dan verifikasi:

```bash
curl http://127.0.0.1:8100/health
```
