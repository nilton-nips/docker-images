# FEABAS Docker Image

Docker image for [FEABAS](https://github.com/YuelongWu/feabas) (Finite-Element Assisted Brain Assembly System) — a Python library for stitching & alignment of serial-sectioning electron microscopy connectomic datasets.

## Build

To tag the image with the current FEABAS commit hash:

```bash
HASH=$(git ls-remote https://github.com/YuelongWu/feabas.git HEAD | cut -c1-7) \
  && docker build -t feabas:$HASH .
```

Or with a fixed tag:

```bash
docker build -t feabas:90a42c4 .
```

## Requirements

Before running any pipeline step, your project directory must contain:

```
my_project/                        ← mounted to /my_project in the container
 ├── configs/
 │   └── general_configs.yaml      # working_directory: ./work_dir
 └── work_dir/
     ├── stitch/
     │   └── stitch_coord/
     │       ├── s0001.txt
     │       └── ...
     └── configs/                  # job-specific config overrides
         ├── stitching_configs.yaml
         ├── alignment_configs.yaml
         ├── thumbnail_configs.yaml
         └── material_table.yaml
```

### Stitch Coordinate File Format

Stitch coordinate files (`.txt`) are tab-separated value (TSV) files that define the tile arrangement for each section. They specify image metadata and tile positions.

**File format example:**

```
{ROOT_DIR}      /images/s0001
{RESOLUTION}    4.0
{TILE_SIZE}     3000    4000
Tile_0001.tif   0       0
Tile_0002.tif   3600    0
Tile_0003.tif   7200    0
```

**Key points:**

- `{ROOT_DIR}` — Absolute path or mounted path to the image directory containing the tiles. When mounting image data in Docker, set this to the container's mount point (e.g., `/images` if using `-v /path/to/images:/images`)
- `{RESOLUTION}` — Pixel resolution in nanometers
- `{TILE_SIZE}` — Image tile dimensions: height (first) and width (second) in pixels
- **Tile table** — Each row lists: relative path, x coordinate, y coordinate (all tab-separated)

**Docker volume mounting example:**

If your image data is stored at `/home/user/raw_data/s0001/` on the host, mount it as read-only in the container:

```bash
docker run --rm -v /path/to/my_project:/my_project -v /home/user/raw_data:/images:ro feabas:90a42c4 \
    python /opt/feabas/scripts/stitch_main.py --mode matching
```

Then in `stitch_coord/s0001.txt`, set `{ROOT_DIR}` to `/images` (the container path, not the host path).

**Config resolution:** FEABAS detects `configs/general_configs.yaml` in the current directory (`/my_project`) and uses `working_directory: ./work_dir` to locate job configs at `work_dir/configs/<job>_configs.yaml`. These override the package defaults. Any key not present in your config files falls back to the package defaults at `/opt/feabas/configs/default_<job>_configs.yaml`.

Set `working_directory` in `configs/general_configs.yaml` to `./work_dir`:

```yaml
working_directory: ./work_dir
```

## Usage

Mount your project directory to `/my_project` and invoke scripts from `/opt/feabas/scripts/`:

```bash
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/<script>_main.py --mode <mode>
```

### Running with Specific User ID and Group ID

To run the container as a specific user and group (useful for matching host system file ownership), use the `-u` flag:

```bash
docker run --rm -u <uid>:<gid> -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/<script>_main.py --mode <mode>
```

**Example with UID 1001 and GID 1001:**

```bash
docker run --rm -u 1001:1001 -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/stitch_main.py --mode matching
```

The container is configured with `HOME=/tmp` to support running as arbitrary UID/GID without requiring a writable home directory. This allows tools like matplotlib to function correctly.

### Stitching

**Important:** Mount the image data as read-only for safety. Update `/path/to/images` to point to your raw image directory, and set the `{ROOT_DIR}` in your stitch coordinate files to the container mount point (e.g., `/images`).

```bash
# 1. Match overlapping tiles
docker run --rm -v /path/to/my_project:/my_project -v /path/to/images:/images:ro feabas:90a42c4 \
    python /opt/feabas/scripts/stitch_main.py --mode matching

# 2. Optimize tile transformations
docker run --rm -v /path/to/my_project:/my_project -v /path/to/images:/images:ro feabas:90a42c4 \
    python /opt/feabas/scripts/stitch_main.py --mode optimization

# 3. Render stitched sections
docker run --rm -v /path/to/my_project:/my_project -v /path/to/images:/images:ro feabas:90a42c4 \
    python /opt/feabas/scripts/stitch_main.py --mode rendering
```

### Thumbnail Alignment

Works with stitched images from the working directory (no raw image mount needed).

```bash
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/thumbnail_main.py --mode downsample

docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/thumbnail_main.py --mode match

docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/thumbnail_main.py --mode optimization

docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/thumbnail_main.py --mode render
```

### Fine Alignment

Works with stitched images from the working directory (no raw image mount needed).

```bash
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/align_main.py --mode meshing

docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/align_main.py --mode matching

# Optional QC: visualize match coverage before optimization.
# Outputs overlays to work_dir/align/matches/match_cover/ — yellow = good coverage, missing yellow = gaps.
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/tools/visualize_align_match_coverage.py

docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/align_main.py --mode optimization

# Render as PNG tiles (for VAST visualization)
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/align_main.py --mode rendering

# Or render as TensorStore format (Neuroglancer precomputed) for large datasets
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/align_main.py --mode tsr

# Generate mipmaps for TensorStore rendering
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/align_main.py --mode tsd
```

### Tensorstore Rendering

Alternative to the PNG tile rendering above: renders the aligned stack directly into a
sharded `neuroglancer_precomputed` TensorStore volume at `work_dir/aligned_tensorstore/`,
instead of individual PNG tiles under `work_dir/aligned_stack/`. Both consume the same
`work_dir/align/tform/*.h5` output from the `optimization` step above, so either or both
can be run.

```bash
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/align_main.py --mode tensorstore_rendering

# Generate a mip pyramid (mip1-mip7 by default) for the rendered volume.
docker run --rm -v /path/to/my_project:/my_project feabas:90a42c4 \
    python /opt/feabas/scripts/align_main.py --mode tensorstore_downsample
```

Rendering is checkpointed per z-block (`work_dir/align/render_flags/`), so a `tensorstore_rendering`
run can be safely interrupted and re-run — already-completed blocks are skipped. To force a
section range to be re-rendered (e.g. after fixing a bug or re-aligning), delete its flag file(s)
under `work_dir/align/render_flags/` first; otherwise that range will be reported as already done.

### Distributed Processing

Most steps support `--start`, `--stop`, and `--step` to process a subset of sections, useful for distributing work across multiple containers or machines:

```bash
docker run --rm -v /path/to/my_project:/my_project -v /path/to/images:/images:ro feabas:90a42c4 \
    python /opt/feabas/scripts/stitch_main.py --mode rendering --start 0 --stop 50 --step 1
```

For `tensorstore_rendering`, `--start`/`--stop`/`--step` index z-blocks (each covering up to
`chunk_shape`'s Z extent, 64 sections by default) rather than individual sections.

## Notes

- **FEABAS commit:** `90a42c4`
- **Python:** 3.12
- The image is built on `python:3.12-slim`. The `triangle` package is installed from the [upstream git repo](https://github.com/drufat/triangle) to fix a Python 3.12 incompatibility in the PyPI release.
- Set `MALLOC_ARENA_MAX=2` is pre-configured in the image to reduce TensorStore-related RAM fragmentation on Linux.

## References

- [FEABAS GitHub](https://github.com/YuelongWu/feabas)
- [FEABAS PyPI](https://pypi.org/project/feabas/)
