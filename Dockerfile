# syntax=docker/dockerfile:1

# PyTorch Connectomics (PyTC) GPU image.
# Builds the segmentation toolbox from source on top of an official CUDA
# runtime image so it runs on any host with the NVIDIA container toolkit.
#
# The PyTorch pip wheels are self-contained (they bundle their own CUDA
# runtime + cuDNN), so a single image is portable across GPU generations:
# the cu128 wheels are compiled for a broad SM range (Turing through
# Blackwell sm_120). It runs on newer host drivers (e.g. CUDA 13) via
# backward compatibility.
#
# To test a different CUDA build, override both args, e.g. CUDA 13:
#   docker build --build-arg CUDA_VERSION=13.0.1 --build-arg TORCH_CUDA=cu130 .
ARG CUDA_VERSION=12.8.1
ARG UBUNTU_VERSION=24.04
FROM nvidia/cuda:${CUDA_VERSION}-cudnn-runtime-ubuntu${UBUNTU_VERSION}

# Git repository / ref to install PyTC from, and the PyTorch CUDA wheel
# channel (must be Blackwell-capable, i.e. cu128+, for RTX PRO 6000 / sm_120).
ARG PYTC_REPO=https://github.com/PytorchConnectomics/pytorch_connectomics.git
ARG PYTC_REF=master
ARG TORCH_CUDA=cu128

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1

# System dependencies: Python, git, a C/C++ toolchain for the Cython
# extensions, and the shared libraries OpenCV needs at runtime.
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 python3-dev python3-venv \
        git build-essential ca-certificates \
        libgl1 libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

# Default to a non-root user for safety. Nothing is tied to this user's
# home, so the image also runs cleanly under an arbitrary `--user UID:GID`
# (e.g. to make bind-mounted outputs editable on the host).
RUN useradd -ms /bin/bash pytc

# Install as root into a neutral, world-readable location so any UID can
# run it, and point HOME at a world-writable path for caches/config
# (torch hub, matplotlib, pip). A venv is required because Ubuntu 24.04
# marks the system Python as externally managed (PEP 668).
RUN python3 -m venv /opt/venv
ENV PATH=/opt/venv/bin:${PATH} \
    VIRTUAL_ENV=/opt/venv \
    HOME=/tmp

# Install PyTorch from the CUDA wheel index, then PyTC from source. The
# editable install builds the Cython extensions in place.
RUN pip install --upgrade pip setuptools wheel
RUN pip install --index-url https://download.pytorch.org/whl/${TORCH_CUDA} \
        torch torchvision
RUN git clone --depth 1 --branch ${PYTC_REF} ${PYTC_REPO} /opt/pytorch_connectomics \
    && pip install --editable /opt/pytorch_connectomics

# World-writable working dir intended to be bind-mounted; outputs written
# here land owned by the runtime UID/GID, so they are editable on the host.
RUN mkdir -p /workspace && chmod 1777 /workspace
WORKDIR /workspace
USER pytc

# TensorBoard, for monitoring training from the host.
EXPOSE 6006

CMD ["bash"]
