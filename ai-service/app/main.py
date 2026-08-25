from __future__ import annotations

import hmac
import os
from pathlib import Path
from typing import Literal, Optional

from fastapi import Depends, FastAPI, Header, HTTPException
from pydantic import BaseModel, Field, field_validator

from .inference import ModelRuntime, Scalers


MODEL_PATH = Path(os.getenv("AI_MODEL_WEIGHTS", Path(__file__).parents[1] / "models" / "cemtrack_models.npz"))
runtime = ModelRuntime(MODEL_PATH)
app = FastAPI(title="CEMTrack AI Inference", docs_url=None, redoc_url=None)


class ScalerPayload(BaseModel):
    co2_max: float
    co2_min: float
    ch4_max: float
    ch4_min: float
    n2o_max: float
    n2o_min: float


class PredictionRequest(BaseModel):
    model_type: Literal["LSTM", "N-BEATS"]
    data_bensin: list[list[float]] = Field(min_length=24, max_length=24)
    data_diesel: list[list[float]] = Field(min_length=24, max_length=24)
    scalers: ScalerPayload

    @field_validator("data_bensin", "data_diesel")
    @classmethod
    def validate_features(cls, value: list[list[float]]) -> list[list[float]]:
        if any(len(timestep) != 23 for timestep in value):
            raise ValueError("each timestep must contain exactly 23 features")
        return value


def verify_internal_token(x_internal_token: Optional[str] = Header(default=None)) -> None:
    expected = os.getenv("AI_INTERNAL_TOKEN", "")
    if not expected:
        # Fail closed: salah konfigurasi tidak boleh membuat endpoint prediksi
        # berubah menjadi endpoint tanpa autentikasi.
        raise HTTPException(status_code=503, detail="service authentication is not configured")
    if not x_internal_token or not hmac.compare_digest(x_internal_token, expected):
        raise HTTPException(status_code=401, detail="invalid internal token")


@app.get("/health")
def health() -> dict:
    return {"status": "ok", "models": ["LSTM", "N-BEATS"]}


@app.post("/predict", dependencies=[Depends(verify_internal_token)])
def predict(payload: PredictionRequest) -> dict:
    scalers = Scalers(**payload.scalers.model_dump())
    return {
        "model_type": payload.model_type,
        "bensin": runtime.recursive_forecast(payload.model_type, payload.data_bensin, scalers),
        "diesel": runtime.recursive_forecast(payload.model_type, payload.data_diesel, scalers),
    }
