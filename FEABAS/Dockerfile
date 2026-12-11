# FEABAS - Finite-Element Assisted Brain Assembly System
# https://github.com/YuelongWu/feabas

FROM python:3.12-slim

# System dependencies:
#   build-essential - gcc/g++ needed to compile pyamg (C++11) and triangle (C)
#   git             - to clone the repository
#   libgl1          - required by opencv-python
#   libglib2.0-0    - required by opencv-python
#   libsm6 / libxrender1 / libxext6 - required by opencv-python on headless systems
#   libspatialindex-dev - required by rtree
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        git \
        libgl1 \
        libglib2.0-0 \
        libsm6 \
        libxrender1 \
        libxext6 \
        libspatialindex-dev \
    && rm -rf /var/lib/apt/lists/*

# Clone FEABAS into /opt/feabas and install in editable mode so that
# all scripts under /opt/feabas/scripts/ remain runnable.
# triangle from PyPI (20200424) uses longintrepr.h which was removed in
# Python 3.12, so install it from the upstream git repo first.
WORKDIR /opt/feabas
RUN git clone https://github.com/YuelongWu/feabas.git . \
    && pip install --no-cache-dir git+https://github.com/drufat/triangle.git \
    && pip install --no-cache-dir -e .

# Igneous (downsampling / meshing / skeletonization of precomputed volumes)
# for post-processing FEABAS rendered outputs.
RUN pip install --no-cache-dir igneous-pipeline

RUN useradd --no-create-home --uid 1000 feabas \
    && chown -R feabas:feabas /opt/feabas
USER feabas

# Mount point for the user's dataset working directory.
# Map your local project folder here at runtime, e.g.:
#   docker run -v /path/to/my_project:/my_project feabas <command>
VOLUME ["/my_project"]
WORKDIR /my_project

# Set MALLOC_ARENA_MAX to mitigate RAM fragmentation when using TensorStore
# (see https://github.com/YuelongWu/feabas#tensorstore-related-ram-issue)
ENV MALLOC_ARENA_MAX=2
# Allow running as arbitrary UID/GID (-u flag) without a writable home dir.
# Tools like matplotlib fall back to $HOME for config/cache.
ENV HOME=/tmp

# Usage with specific User ID and Group ID:
# ============================================
# To run the container as a specific user and group, use the -u flag:
#   docker run -u <uid>:<gid> -v /path/to/my_project:/my_project feabas <command>
#
# Example with UID 1001 and GID 1001:
#   docker run -u 1001:1001 -v /path/to/my_project:/my_project feabas \
#     python scripts/stitch_main.py --mode matching
#
# This is useful when you want the container to write files with specific
# ownership matching your host system user. The environment is configured
# to support arbitrary UID/GID via the HOME=/tmp setting.

# Default: confirm the install is healthy on bare invocation.
# Override with your actual command, e.g.:
#   docker run feabas python scripts/stitch_main.py --mode matching
CMD ["python", "-c", "import feabas; print('FEABAS ready.')"]
