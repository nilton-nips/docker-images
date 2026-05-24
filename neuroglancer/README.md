# Neuroglancer Docker Image

Docker image that builds and serves [Neuroglancer](https://github.com/google/neuroglancer) — a WebGL-based viewer for volumetric data.

## Build

To tag the image with the current Neuroglancer commit hash:

```bash
HASH=$(git ls-remote https://github.com/google/neuroglancer.git HEAD | cut -c1-7) \
  && docker build --build-arg NEUROGLANCER_REF=$HASH -t neuroglancer:$HASH .
```

Or with a fixed tag:

```bash
docker build --build-arg NEUROGLANCER_REF=<commit-hash> -t neuroglancer:<commit-hash> .
```

## Run

```bash
docker run --rm -p 8080:80 neuroglancer:latest
```

Then open [http://localhost:8080](http://localhost:8080) in your browser.

## Notes

- Built from the official [google/neuroglancer](https://github.com/google/neuroglancer) repository.
- The build uses a multi-stage Docker build: Node.js for compiling the frontend, then nginx to serve the static files.
- Default branch: `master`.
