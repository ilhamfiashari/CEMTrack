from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import numpy as np


def _sigmoid(value: np.ndarray) -> np.ndarray:
    positive = value >= 0
    result = np.empty_like(value, dtype=np.float32)
    result[positive] = 1.0 / (1.0 + np.exp(-value[positive]))
    exp_value = np.exp(value[~positive])
    result[~positive] = exp_value / (1.0 + exp_value)
    return result


@dataclass(frozen=True)
class Scalers:
    co2_min: float
    co2_max: float
    ch4_min: float
    ch4_max: float
    n2o_min: float
    n2o_max: float

    def denormalize(self, values: np.ndarray) -> np.ndarray:
        minimum = np.array([self.co2_min, self.ch4_min, self.n2o_min], dtype=np.float32)
        maximum = np.array([self.co2_max, self.ch4_max, self.n2o_max], dtype=np.float32)
        return values * (maximum - minimum) + minimum


class ModelRuntime:
    def __init__(self, weights_path: Path):
        with np.load(weights_path) as archive:
            self.weights = {name: archive[name].astype(np.float32) for name in archive.files}

    @staticmethod
    def _dense(value: np.ndarray, kernel: np.ndarray, bias: np.ndarray, relu: bool = False) -> np.ndarray:
        result = value @ kernel.T + bias
        return np.maximum(result, 0.0) if relu else result

    def _lstm_layer(self, sequence: np.ndarray, prefix: str) -> np.ndarray:
        kernel = self.weights[f"{prefix}_kernel"]
        recurrent = self.weights[f"{prefix}_recurrent"]
        bias = self.weights[f"{prefix}_bias"]
        units = recurrent.shape[1]
        hidden = np.zeros(units, dtype=np.float32)
        cell = np.zeros(units, dtype=np.float32)
        outputs = []

        for timestep in sequence:
            gates = kernel @ timestep + recurrent @ hidden + bias
            input_gate, forget_gate, candidate, output_gate = np.split(gates, 4)
            input_gate = _sigmoid(input_gate)
            forget_gate = _sigmoid(forget_gate)
            output_gate = _sigmoid(output_gate)
            candidate = np.tanh(candidate)
            cell = forget_gate * cell + input_gate * candidate
            hidden = output_gate * np.tanh(cell)
            outputs.append(hidden)

        return np.asarray(outputs, dtype=np.float32)

    def predict_lstm(self, window: np.ndarray) -> np.ndarray:
        layer1 = self._lstm_layer(window, "lstm1")
        layer2 = self._lstm_layer(layer1, "lstm2")
        hidden = self._dense(
            layer2[-1], self.weights["lstm_dense_kernel"], self.weights["lstm_dense_bias"], relu=True
        )
        return self._dense(
            hidden, self.weights["lstm_output_kernel"], self.weights["lstm_output_bias"]
        ).astype(np.float32)

    def _nbeats_stack(self, value: np.ndarray, stack: int) -> np.ndarray:
        hidden = value
        for layer in range(1, 5):
            hidden = self._dense(
                hidden,
                self.weights[f"nbeats_s{stack}_fc{layer}_w"],
                self.weights[f"nbeats_s{stack}_fc{layer}_b"],
                relu=True,
            )
        return self._dense(
            hidden,
            self.weights[f"nbeats_s{stack}_theta_w"],
            self.weights[f"nbeats_s{stack}_theta_b"],
        )

    def predict_nbeats(self, window: np.ndarray) -> np.ndarray:
        residual = window.reshape(-1)
        forecasts = []

        theta1 = self._nbeats_stack(residual, 1)
        backcast1 = self._dense(theta1[:64], self.weights["nbeats_s1_backcast_w"], self.weights["nbeats_s1_backcast_b"])
        forecasts.append(self._dense(theta1[64:], self.weights["nbeats_s1_forecast_w"], self.weights["nbeats_forecast_b"]))
        residual = residual - backcast1

        theta2 = self._nbeats_stack(residual, 2)
        backcast2 = self._dense(theta2[:64], self.weights["nbeats_s2_backcast_w"], self.weights["nbeats_s2_backcast_b"])
        forecasts.append(self._dense(theta2[64:], self.weights["nbeats_s2_forecast_w"], self.weights["nbeats_forecast_b"]))
        residual = residual - backcast2

        theta3 = self._nbeats_stack(residual, 3)
        forecasts.append(self._dense(theta3[64:], self.weights["nbeats_s3_forecast_w"], self.weights["nbeats_forecast_b"]))
        combined = forecasts[0] + forecasts[1] + forecasts[2]
        return self._dense(combined, self.weights["nbeats_output_w"], self.weights["nbeats_output_b"]).astype(np.float32)

    def predict(self, model_type: str, window: np.ndarray) -> np.ndarray:
        if model_type == "LSTM":
            return self.predict_lstm(window)
        return self.predict_nbeats(window)

    def recursive_forecast(
        self, model_type: str, timesteps: list[list[float]], scalers: Scalers, steps: int = 48
    ) -> dict:
        window = np.asarray(timesteps, dtype=np.float32)
        actual = scalers.denormalize(window[:, 7:10])
        normalized_predictions = []

        for _ in range(steps):
            prediction = self.predict(model_type, window)
            normalized_predictions.append(prediction)
            next_step = window[-1].copy()
            next_step[7:10] = prediction
            window = np.concatenate((window[1:], next_step[None, :]), axis=0)

        predictions = scalers.denormalize(np.asarray(normalized_predictions, dtype=np.float32))
        totals = predictions.sum(axis=0)
        return {
            "co2": float(totals[0]),
            "ch4": float(totals[1]),
            "n2o": float(totals[2]),
            "daily_totals": predictions.sum(axis=1).astype(float).tolist(),
            "co2_daily": predictions[:, 0].astype(float).tolist(),
            "ch4_daily": predictions[:, 1].astype(float).tolist(),
            "n2o_daily": predictions[:, 2].astype(float).tolist(),
            "actual_co2_daily": actual[:, 0].astype(float).tolist(),
            "actual_ch4_daily": actual[:, 1].astype(float).tolist(),
            "actual_n2o_daily": actual[:, 2].astype(float).tolist(),
        }
