# Igneous Docker Image

Docker image for [Igneous](https://github.com/seung-lab/igneous) — a pipeline for large-scale processing of connectomics "precomputed" volumes: downsampling, meshing, skeletonization, transfers, and more.

The image builds Igneous from source on top of a slim official Python base. Unlike the upstream `seunglab/igneous` image (which runs as root), this one is installed in a UID-neutral layout and defaults to a non-root user, so it also runs cleanly under an arbitrary `--user UID:GID` — useful on a shared host where you want files written to bind-mounted volumes to come out owned by you.

## Build

```bash
docker build -t igneous:latest .
```

### Build arguments

| Arg | Default | Purpose |
|-----|---------|---------|
| `PYTHON_VERSION` | `3.13` | Base Python image version |
| `IGNEOUS_REPO` | `https://github.com/seung-lab/igneous.git` | Source repository |
| `IGNEOUS_REF` | `master` | Branch or tag to install |

To install a specific tag:

```bash
docker build --build-arg IGNEOUS_REF=v4.20.0 -t igneous:v4.20.0 .
```

## Mounting your data

Igneous commands take full paths or URLs as arguments (`file://`, `gs://`, `s3://`, ...) rather than reading from a fixed project directory, so there's no single project folder to mount like some other images in this repo. The image provides two conventional, world-writable mount points instead:

- `/input` — your source volume(s)
- `/output` — where Igneous writes results (and, for local runs, a good place to keep the task queue too)

Mount your own host directories onto them:

```bash
docker run --rm \
  -v /path/to/source/volume:/input \
  -v /path/to/destination:/output \
  igneous:latest \
  igneous image downsample file:///output/volume --mip 0 --queue fq:///output/queue
```

Igneous jobs are two steps — populate a queue, then execute it:

```bash
# 1. Enqueue a task (downsampling shown; see `igneous --help` for others)
docker run --rm -v /path/to/volume:/output igneous:latest \
  igneous image downsample file:///output/volume --mip 0 --queue fq:///output/queue

# 2. Run the queued tasks
docker run --rm -v /path/to/volume:/output igneous:latest \
  igneous execute fq:///output/queue
```

A transfer between two mounted volumes:

```bash
docker run --rm \
  -v /path/to/source:/input \
  -v /path/to/destination:/output \
  igneous:latest \
  igneous image xfer file:///input/volume file:///output/volume --queue fq:///output/queue
```

### Running with specific UID and GID

By default the container runs as the non-root user `igneous`. To make files it writes to `/input`/`/output` owned by you on the host (so you can edit or delete them directly), run it as your own UID/GID:

```bash
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v /path/to/source:/input \
  -v /path/to/destination:/output \
  igneous:latest \
  igneous image downsample file:///output/volume --mip 0 --queue fq:///output/queue
```

**Example with UID 1001 and GID 1001:**

```bash
docker run --rm -u 1001:1001 \
  -v /path/to/source:/input \
  -v /path/to/destination:/output \
  igneous:latest \
  igneous execute fq:///output/queue
```

The image is installed in a UID-neutral way (see Notes), so it runs cleanly under any `--user`.

### Interactive shell

```bash
docker run --rm -it \
  -v /path/to/source:/input \
  -v /path/to/destination:/output \
  igneous:latest bash
```

## Notes

- Igneous is installed in editable mode under `/opt/igneous`, and Python lives in a virtualenv at `/opt/venv` — both world-readable so the image runs under any UID. (A venv is required because `python:3.13-slim` marks the system Python as externally managed under PEP 668.)
- `HOME` is set to `/tmp` so caches/config (pip, cloud-volume) are writable regardless of the runtime UID.
- `/input` and `/output` are world-writable (`chmod 1777`), intended to be bind-mounted; files written there are owned by the runtime UID/GID and thus editable on the host. Neither is required by name — mount whatever host paths you like at whatever container paths you like, and pass the matching `file://` paths to `igneous` commands.
- Defaults to the non-root user `igneous`; override with `--user UID:GID` as shown above. The installed source under `/opt` is read-only at runtime.
- Queues: local/single-machine runs typically use a filesystem queue (`fq://<path>`), which needs a writable directory — e.g. a subdirectory under your `/output` mount, as in the examples above. Distributed runs can instead use an SQS queue (`sqs://...`) with appropriate AWS credentials passed into the container.
