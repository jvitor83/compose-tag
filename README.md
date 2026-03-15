# compose-tag

Docker image that cross-references a `docker-compose.yml` with the metadata JSON from `docker buildx bake --metadata-file` to produce a `.env` file mapping each image variable to its resolved `image.name@containerimage.digest`.

## Build

```bash
docker build -t compose-tag .
```

## Usage

```bash
docker run --rm -v "$PWD":/workspace compose-tag [compose-file] [metadata-file] [output-file]
```

| Argument        | Default              | Description                              |
|-----------------|----------------------|------------------------------------------|
| `compose-file`  | `docker-compose.yml` | Compose file with `${VAR}` image refs    |
| `metadata-file` | `meta.json`          | Metadata JSON from `docker buildx bake`  |
| `output-file`   | `tags.env`           | Output `.env` file                       |

### Example

Given a `docker-compose.yml`:

```yaml
services:
  api:
    image: ${API_IMAGE}
  web:
    image: ${WEB_IMAGE}
  db:
    image: postgres:16
```

And a `meta.json` (from `docker buildx bake --metadata-file meta.json`):

```json
{
  "api": {
    "image.name": "registry.example.com/api",
    "containerimage.digest": "sha256:abc123..."
  },
  "web": {
    "image.name": "registry.example.com/web",
    "containerimage.digest": "sha256:def456..."
  }
}
```

Run:

```bash
docker run --rm -v "$PWD":/workspace compose-tag docker-compose.yml meta.json tags.env
```

Output `tags.env`:

```env
API_IMAGE=registry.example.com/api@sha256:abc123...
WEB_IMAGE=registry.example.com/web@sha256:def456...
```

The `db` service is ignored because its image doesn't use a `${VAR}` reference.