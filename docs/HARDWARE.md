# Hardware Requirements

This project can run on CPU, but the intended production use is GPU-backed YOLO inference.

## Minimum For Development

| Component | Minimum |
| --- | --- |
| CPU | 4 cores |
| RAM | 16 GB |
| Storage | 20 GB free excluding model/video data |
| GPU | Optional |
| Python | 3.10+; Python 3.12 tested |

CPU-only mode is acceptable for UI development, API work, and small image tests. Video jobs and larger YOLO models will be slow.

## Recommended For Production

| Component | Recommended |
| --- | --- |
| CPU | 8+ cores |
| RAM | 32 GB or more |
| GPU | NVIDIA GPU with CUDA support |
| VRAM | 16 GB recommended |
| Storage | SSD/NVMe with 100 GB+ free for WSL, models, uploads, and results |
| Network | Stable public/VPN path to the reverse proxy host |

## Current Known Production GPU

The latest observed `/api/health` output reported:

```json
{
  "cuda_available": true,
  "cuda_device": "NVIDIA GeForce RTX 5080",
  "gpu_memory_total_gb": 15.92,
  "default_yolo_model": "yolov8x.pt"
}
```

Treat this as observed state, not a hard-coded requirement.

## Model Size Notes

- `yolov8x.pt` is heavier and benefits from more VRAM.
- Smaller models such as nano/small variants are better for low-VRAM hosts.
- Video inference uses more CPU, disk I/O, and wall time than single-image inference.
- Browser webcam detection sends frames to the backend and depends on network latency.

## WSL Storage Notes

WSL distributions are backed by VHDX files. Keep enough free space for:

- the WSL root filesystem
- Python virtual environments
- PyTorch/CUDA wheels
- model files
- uploaded videos/images
- generated annotated results

Runtime output is written under:

```text
runtime/uploads
runtime/downloads
runtime/results
```

These paths are gitignored and should be cleaned or archived operationally as needed.

## Validation Commands

Check CUDA:

```bash
python - <<'PY'
import torch
print("cuda_available:", torch.cuda.is_available())
if torch.cuda.is_available():
    print("device:", torch.cuda.get_device_name(0))
    print("vram_gb:", round(torch.cuda.get_device_properties(0).total_memory / 1024**3, 2))
PY
```

Check app health:

```bash
curl -sS http://127.0.0.1:8010/api/health
```
