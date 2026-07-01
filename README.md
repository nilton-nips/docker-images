# PyTorch Connectomics (PyTC) Docker Image

GPU Docker image for [PyTorch Connectomics](https://github.com/PytorchConnectomics/pytorch_connectomics) — a deep-learning toolbox for semantic and instance segmentation of electron-microscopy connectomics data.

The image builds PyTC from source on top of an official NVIDIA CUDA runtime. PyTorch is installed from its CUDA wheel index, which bundles its own CUDA runtime and cuDNN, so the image is portable across GPU generations and host CUDA versions.

## Requirements

- [Docker](https://docs.docker.com/engine/install/) with the [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
- An NVIDIA GPU and a host driver at least as new as the image's CUDA build (a CUDA 13 host driver runs the default CUDA 12.8 image via backward compatibility)

## Build

```bash
docker build -t pytc:latest .
```

### Build arguments

| Arg | Default | Purpose |
|-----|---------|---------|
| `CUDA_VERSION` | `12.8.1` | Base NVIDIA CUDA image version |
| `UBUNTU_VERSION` | `24.04` | Base Ubuntu version |
| `TORCH_CUDA` | `cu128` | PyTorch CUDA wheel channel |
| `PYTC_REPO` | `https://github.com/PytorchConnectomics/pytorch_connectomics.git` | Source repository |
| `PYTC_REF` | `master` | Branch or tag to install |

The default `cu128` wheels support a broad range of GPU architectures, from Turing through **Blackwell (`sm_120`, e.g. RTX PRO 6000)**, in a single image.

To build against CUDA 13 instead (override both the base image and the wheel channel):

```bash
docker build \
  --build-arg CUDA_VERSION=13.0.1 \
  --build-arg TORCH_CUDA=cu130 \
  -t pytc:cu130 .
```

To install a specific PyTC branch or tag:

```bash
docker build --build-arg PYTC_REF=v2.0.0 -t pytc:v2.0.0 .
```

## Run

Start an interactive GPU session:

```bash
docker run --rm -it --gpus all pytc:latest
```

Mount your data and TensorBoard log directory, and expose port 6006:

```bash
docker run --rm -it --gpus all \
  -p 6006:6006 \
  -v /path/to/data:/data \
  -v /path/to/logs:/logs \
  pytc:latest
```

Verify the GPU is visible to PyTorch inside the container:

```bash
docker run --rm --gpus all pytc:latest \
  python -c "import torch; print(torch.__version__, torch.cuda.is_available(), torch.cuda.get_device_name(0))"
```

## Notes

- The toolbox is installed in editable mode under `/home/pytc/pytorch_connectomics`, which is also the working directory.
- Runs as the unprivileged user `pytc`; Python lives in a virtualenv at `/home/pytc/venv` (Ubuntu 24.04 marks the system Python as externally managed under PEP 668).
- Port `6006` is exposed for TensorBoard; run `tensorboard --logdir=/logs --host=0.0.0.0` inside the container to monitor training from the host.
