# CEMTrack AI inference service

FastAPI service for server-side LSTM and N-BEATS inference. It binds to
`127.0.0.1:8100`; Laravel is the only public caller.

The production runtime uses NumPy weights exported from the existing TFLite
models. This avoids the Flex delegate required by the LSTM model and keeps the
service small enough for the current VPS.

## Development

Generate the model artifact (requires TensorFlow only for this export step):

```bash
python3 scripts/export_tflite_weights.py
```

Run the API:

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
AI_INTERNAL_TOKEN=development-token .venv/bin/uvicorn app.main:app --port 8100
```

Production should place the same internal token in `/etc/cemtrack-ai.env` and
Laravel's `AI_INFERENCE_TOKEN` environment variable.
