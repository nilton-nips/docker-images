# docker-images

A collection of Docker images for scientific computing and data processing pipelines.

## Images

| Directory | Description |
|-----------|-------------|
| [FEABAS](FEABAS/) | [FEABAS](https://github.com/YuelongWu/feabas) — Finite-Element Assisted Brain Assembly System for stitching & alignment of serial-sectioning electron microscopy connectomic datasets |
| [neuroglancer](neuroglancer/) | [Neuroglancer](https://github.com/google/neuroglancer) — WebGL-based viewer for volumetric data, served via nginx |
| [http-cors](http-cors/) | Lightweight nginx-based HTTP server with CORS support for serving local volumetric data to Neuroglancer |
| [tensorboard](tensorboard/) | [TensorBoard](https://www.tensorflow.org/tensorboard) — visualization toolkit for machine learning experiments |
| [pytc](pytc/) | [PyTorch Connectomics](https://github.com/PytorchConnectomics/pytorch_connectomics) — GPU deep-learning toolbox for semantic & instance segmentation of EM connectomics data |

## Usage

Each subdirectory contains its own `Dockerfile` and `README.md` with build and run instructions.

```
docker-images/
├── FEABAS/         ← feabas image
├── neuroglancer/   ← neuroglancer viewer
├── http-cors/      ← CORS-enabled nginx data server
├── tensorboard/    ← TensorBoard visualization server
└── pytc/           ← PyTorch Connectomics GPU image
```
