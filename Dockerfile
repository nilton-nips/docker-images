# syntax=docker/dockerfile:1

# Igneous (https://github.com/seung-lab/igneous) image-processing pipeline
# for large-scale connectomics precomputed volumes: downsampling, meshing,
# skeletonization, etc.
#
# Installed into a UID-neutral layout so it runs under any `--user UID:GID`.
# The upstream seunglab/igneous image runs as root with no such provision;
# this one defaults to a non-root user and also works under an arbitrary
# bind-mount-friendly UID/GID (see README).
ARG PYTHON_VERSION=3.13
FROM python:${PYTHON_VERSION}-slim

# Git repository / ref to install igneous from.
ARG IGNEOUS_REPO=https://github.com/seung-lab/igneous.git
ARG IGNEOUS_REF=master

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1

# System dependencies: git to fetch the source, and a C/C++ toolchain for
# igneous's compiled extensions (zmesh, tinybrain, DracoPy,
# connected-components-3d, fastremap, kimimaro, crackle-codec, ...).
RUN apt-get update && apt-get install -y --no-install-recommends \
        git build-essential ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Default to a non-root user for safety. Nothing is tied to this user's
# home, so the image also runs cleanly under an arbitrary `--user UID:GID`
# (e.g. to make bind-mounted outputs editable on the host).
RUN useradd -ms /bin/bash igneous

# Install as root into a neutral, world-readable location so any UID can
# run it, and point HOME at a world-writable path for caches/config (pip,
# cloud-volume). A venv is required because python:3.13-slim marks the
# system Python as externally managed (PEP 668).
RUN python3 -m venv /opt/venv
ENV PATH=/opt/venv/bin:${PATH} \
    VIRTUAL_ENV=/opt/venv \
    HOME=/tmp

RUN pip install --upgrade pip setuptools wheel
RUN git clone --depth 1 --branch ${IGNEOUS_REF} ${IGNEOUS_REPO} /opt/igneous \
    && pip install --editable /opt/igneous

# World-writable mount points for the caller's own data. Igneous takes
# full paths/URLs as CLI arguments (file://, gs://, s3://, ...) rather than
# reading from a fixed project directory, so there's no single "workspace"
# to standardize on; /input and /output are provided as conventional,
# ready-to-bind-mount locations. See README for how to use them, including
# where to put the task queue for local (fq://) runs.
RUN mkdir -p /input /output && chmod 1777 /input /output
USER igneous
WORKDIR /output

CMD ["igneous", "--help"]
