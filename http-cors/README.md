# docker-cors

Lightweight nginx-based HTTP server with CORS support, designed to serve local volumetric data to [Neuroglancer](https://github.com/google/neuroglancer).

nginx is configured to:
- Set `Access-Control-Allow-Origin: *` and the headers required for byte-range requests (`Accept-Ranges`, `Content-Range`).
- Handle HTTP `OPTIONS` pre-flight requests.
- Serve any directory mounted into the container at `/data`.

## Build

```bash
docker build -t docker-cors .
```

## Run

Mount a local data directory and choose a host port:

```bash
docker run --rm \
  -v /path/to/your/data:/data \
  -p <port>:80 \
  docker-cors
```

For example, to serve `/data/nilton/my_dataset` on port `9000`:

```bash
docker run --rm \
  -v /data/nilton/my_dataset:/data \
  -p 9000:80 \
  docker-cors
```

The data will then be reachable at `http://localhost:9000/`.

## Using with Neuroglancer

In Neuroglancer, add a data source using the URL corresponding to your dataset format, e.g.:

| Format | Source URL |
|--------|-----------|
| Precomputed | `precomputed://http://localhost:<port>/precomputed_dir` |
| N5 | `n5://http://localhost:<port>/n5_dir` |
| Zarr | `zarr://http://localhost:<port>/zarr_dir` |

## Notes

- nginx supports HTTP range requests natively, which is required for efficient chunked data access by Neuroglancer.
- The container always listens on port `80` internally; use `-p <host_port>:80` to avoid conflicts with other services.
- The `/data` volume is read-only by design; add `:ro` to the `-v` flag to enforce this: `-v /path/to/data:/data:ro`.
