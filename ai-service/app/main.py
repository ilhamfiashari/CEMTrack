from __future__ import annotations

import hmac
import os
from pathlib import Path
import math
from typing import Annotated, Literal, Optional

from fastapi import Depends, FastAPI, Header, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field, field_validator

from .inference import ModelRuntime, Scalers


MODEL_PATH = Path(os.getenv("AI_MODEL_WEIGHTS", Path(__file__).parents[1] / "models" / "cemtrack_models.npz"))
runtime = ModelRuntime(MODEL_PATH)
app = FastAPI(title="CEMTrack AI Inference", docs_url=None, redoc_url=None)


# Fuzz testing menemukan: angka mendekati batas float (mis. 1e300) lolos validasi,
# meluap di float32 dan membuat hasil NaN yang dikirim sebagai `null` dengan status
# 200. Fitur sudah ternormalisasi dan skala berupa emisi harian, jadi batas ini
# jauh di atas nilai nyata dan menolak sisanya dengan 422.
BoundedFloat = Annotated[float, Field(allow_inf_nan=False, ge=-1e9, le=1e9)]


@app.exception_handler(RequestValidationError)
async def validation_error(_request: Request, exc: RequestValidationError) -> JSONResponse:
    # Bawaan FastAPI menyalin nilai input ke respons; NaN/Infinity di dalamnya
    # membuat serialisasi JSON gagal dan berubah menjadi 500 (ditemukan fuzzing).
    # Cukup lokasi dan pesan, tanpa mengembalikan data yang dikirim klien.
    errors = [{"loc": list(err.get("loc", ())), "msg": str(err.get("msg", "invalid"))} for err in exc.errors()]
    return JSONResponse(status_code=422, content={"detail": errors})


class ScalerPayload(BaseModel):
    co2_max: BoundedFloat
    co2_min: BoundedFloat
    ch4_max: BoundedFloat
    ch4_min: BoundedFloat
    n2o_max: BoundedFloat
    n2o_min: BoundedFloat


class PredictionRequest(BaseModel):
    model_type: Literal["LSTM", "N-BEATS"]
    data_bensin: list[list[BoundedFloat]] = Field(min_length=24, max_length=24)
    data_diesel: list[list[BoundedFloat]] = Field(min_length=24, max_length=24)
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
    result = {
        "model_type": payload.model_type,
        "bensin": runtime.recursive_forecast(payload.model_type, payload.data_bensin, scalers),
        "diesel": runtime.recursive_forecast(payload.model_type, payload.data_diesel, scalers),
    }
    # Jaring pengaman kedua: hasil NaN/Infinity tidak boleh keluar sebagai 200.
    if not _all_finite(result):
        raise HTTPException(status_code=422, detail="input produces a non-finite forecast")
    return result


def _all_finite(value) -> bool:
    if isinstance(value, float):
        return math.isfinite(value)
    if isinstance(value, dict):
        return all(_all_finite(item) for item in value.values())
    if isinstance(value, list):
        return all(_all_finite(item) for item in value)
    return True
