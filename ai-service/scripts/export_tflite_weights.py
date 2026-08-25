"""Export constant tensors from the CEMTrack TFLite models to NumPy.

This is a development-only helper. The production service only needs the
generated ``cemtrack_models.npz`` file and does not depend on TensorFlow.
"""

from pathlib import Path

import numpy as np
from tensorflow.lite.python import schema_py_generated as schema


ROOT = Path(__file__).resolve().parents[2]
MODEL_DIR = ROOT / "frontend" / "assets" / "models"
OUTPUT = ROOT / "ai-service" / "models" / "cemtrack_models.npz"


TENSOR_TYPES = {
    schema.TensorType.FLOAT32: np.float32,
    schema.TensorType.INT8: np.int8,
    schema.TensorType.INT32: np.int32,
}


def read_tensor(model, subgraph_index: int, tensor_index: int) -> np.ndarray:
    subgraph = model.Subgraphs(subgraph_index)
    tensor = subgraph.Tensors(tensor_index)
    buffer = model.Buffers(tensor.Buffer())
    dtype = TENSOR_TYPES[tensor.Type()]
    shape = tuple(int(value) for value in tensor.ShapeAsNumpy())
    value = np.frombuffer(buffer.DataAsNumpy().tobytes(), dtype=dtype).reshape(shape)

    quantization = tensor.Quantization()
    scales = quantization.ScaleAsNumpy()
    if dtype == np.int8 and scales.size:
        zero_points = quantization.ZeroPointAsNumpy()
        axis = quantization.QuantizedDimension()
        if scales.size == 1:
            value = (value.astype(np.float32) - float(zero_points[0])) * float(scales[0])
        else:
            broadcast_shape = [1] * value.ndim
            broadcast_shape[axis] = scales.size
            value = (value.astype(np.float32) - zero_points.reshape(broadcast_shape))
            value *= scales.reshape(broadcast_shape)

    return value.astype(np.float32)


def load_model(path: Path):
    content = path.read_bytes()
    return schema.Model.GetRootAsModel(content, 0)


def export_lstm() -> dict[str, np.ndarray]:
    model = load_model(MODEL_DIR / "model_lstm.tflite")
    return {
        "lstm1_kernel": read_tensor(model, 2, 8),
        "lstm1_recurrent": read_tensor(model, 2, 9),
        "lstm1_bias": read_tensor(model, 2, 7),
        "lstm2_kernel": read_tensor(model, 4, 9),
        "lstm2_recurrent": read_tensor(model, 4, 10),
        "lstm2_bias": read_tensor(model, 4, 8),
        "lstm_dense_kernel": read_tensor(model, 0, 18),
        "lstm_dense_bias": read_tensor(model, 0, 12),
        "lstm_output_kernel": read_tensor(model, 0, 17),
        "lstm_output_bias": read_tensor(model, 0, 13),
    }


def export_nbeats() -> dict[str, np.ndarray]:
    model = load_model(MODEL_DIR / "model_nbeats.tflite")
    tensor_map = {
        "nbeats_s1_fc1_w": 43, "nbeats_s1_fc1_b": 17,
        "nbeats_s1_fc2_w": 42, "nbeats_s1_fc2_b": 16,
        "nbeats_s1_fc3_w": 41, "nbeats_s1_fc3_b": 15,
        "nbeats_s1_fc4_w": 40, "nbeats_s1_fc4_b": 14,
        "nbeats_s1_theta_w": 39, "nbeats_s1_theta_b": 12,
        "nbeats_s1_backcast_w": 38, "nbeats_s1_backcast_b": 18,
        "nbeats_s1_forecast_w": 24, "nbeats_forecast_b": 13,
        "nbeats_s2_fc1_w": 37, "nbeats_s2_fc1_b": 10,
        "nbeats_s2_fc2_w": 36, "nbeats_s2_fc2_b": 9,
        "nbeats_s2_fc3_w": 35, "nbeats_s2_fc3_b": 8,
        "nbeats_s2_fc4_w": 34, "nbeats_s2_fc4_b": 7,
        "nbeats_s2_theta_w": 33, "nbeats_s2_theta_b": 6,
        "nbeats_s2_backcast_w": 32, "nbeats_s2_backcast_b": 11,
        "nbeats_s2_forecast_w": 25,
        "nbeats_s3_fc1_w": 31, "nbeats_s3_fc1_b": 5,
        "nbeats_s3_fc2_w": 30, "nbeats_s3_fc2_b": 4,
        "nbeats_s3_fc3_w": 29, "nbeats_s3_fc3_b": 3,
        "nbeats_s3_fc4_w": 28, "nbeats_s3_fc4_b": 2,
        "nbeats_s3_theta_w": 27, "nbeats_s3_theta_b": 1,
        "nbeats_s3_forecast_w": 26,
        "nbeats_output_w": 23, "nbeats_output_b": 19,
    }
    return {name: read_tensor(model, 0, index) for name, index in tensor_map.items()}


def main() -> None:
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    np.savez_compressed(OUTPUT, **export_lstm(), **export_nbeats())
    print(f"Wrote {OUTPUT} ({OUTPUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
