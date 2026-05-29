# TensorBoard Docker Image

Minimal Docker image for [TensorBoard](https://www.tensorflow.org/tensorboard) — a visualization toolkit for machine learning experiments.

## Build

```bash
docker build -t tensorboard:latest .
```

To pin a specific version:

```bash
docker build --build-arg TENSORBOARD_VERSION=2.19.0 -t tensorboard:2.19.0 .
```

## Run

Mount your log directory and expose port 6006:

```bash
docker run --rm -p 6006:6006 -v /path/to/logs:/logs tensorboard:latest
```

Then open [http://localhost:6006](http://localhost:6006) in your browser.

To pass additional TensorBoard flags:

```bash
docker run --rm -p 6006:6006 -v /path/to/logs:/logs tensorboard:latest \
  --logdir=/logs --reload_interval=5
```

## Notes

- Built on `python:3.12-slim`.
- Listens on `0.0.0.0:6006` by default so it is reachable from the host when port-forwarded.
- The `/logs` directory inside the container is the default log directory; mount your training output there.
