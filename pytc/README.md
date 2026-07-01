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

Bind-mount your working directory (data, configs, outputs) at `/workspace` and expose port 6006:

```bash
docker run --rm -it --gpus all \
  -p 6006:6006 \
  -v "$PWD:/workspace" \
  pytc:latest
```

### Editing outputs on the host

By default the container runs as the non-root user `pytc`. To make files it writes to the mounted `/workspace` owned by you on the host (so you can edit them directly), run it as your own UID/GID:

```bash
docker run --rm -it --gpus all \
  --user "$(id -u):$(id -g)" \
  -v "$PWD:/workspace" \
  pytc:latest
```

The image is installed in a UID-neutral way (see Notes), so it runs cleanly under any `--user`.

### Verify the GPU

```bash
docker run --rm --gpus all pytc:latest \
  python -c "import torch; print(torch.__version__, torch.cuda.is_available(), torch.cuda.get_device_name(0))"
```

## Notes

- The toolbox is installed in editable mode under `/opt/pytorch_connectomics`, and Python lives in a virtualenv at `/opt/venv` — both world-readable so the image runs under any UID. (A venv is required because Ubuntu 24.04 marks the system Python as externally managed under PEP 668.)
- `HOME` is set to `/tmp` so caches and config (torch hub, matplotlib, pip) are writable regardless of the runtime UID.
- The default working directory is `/workspace` (world-writable), intended to be bind-mounted; files written there are owned by the runtime UID/GID and thus editable on the host.
- Defaults to the non-root user `pytc`; override with `--user UID:GID` as shown above. Installed source under `/opt` is read-only at runtime — mount your own configs/data into `/workspace` rather than editing it.
- Port `6006` is exposed for TensorBoard; run `tensorboard --logdir=/workspace/logs --host=0.0.0.0` inside the container to monitor training from the host.
