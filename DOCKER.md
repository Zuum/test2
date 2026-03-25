# Run the job API with Docker (Ubuntu)

This image builds the NestJS app in `backend/` and runs `node dist/main.js`. The HTTP server listens on **port 44444** inside the container.

## Prerequisites (Ubuntu)

Install Docker Engine (official docs: https://docs.docker.com/engine/install/ubuntu/).

Quick check:

```bash
docker --version
```

## 1. Build the image

The build context must be the directory that contains **`Dockerfile`** (this repo: `backend/`).

From the **repository root** (parent of the `backend` folder):

```bash
docker build -t job-orchestrator-api ./backend
```

Or from inside `backend/`:

```bash
cd backend
docker build -t job-orchestrator-api .
```

**If you see** `lstat .../backend/Dockerfile: no such file or directory`: that path does not exist on the machine. Copy or clone the project so `Dockerfile` is present, then build from the correct directory:

```bash
# from repo root (you must see ./backend/Dockerfile)
ls -la backend/Dockerfile

# or after cd backend/
ls -la Dockerfile
```

If you uploaded only part of the tree, ensure the folder you pass to `docker build` actually contains `Dockerfile`.

**Legacy builder / BuildKit:** install Buildx so Docker uses BuildKit (Ubuntu, Docker’s official repo):

```bash
sudo apt-get update && sudo apt-get install -y docker-buildx-plugin
```

Then build again (optionally: `export DOCKER_BUILDKIT=1`).

## 2. Run the container

Publish container port **44444** to the host so you can reach the API by **host IP**:

```bash
docker run -d \
  --name job-api \
  -p 44444:44444 \
  -e MAX_CONCURRENCY=20 \
  job-orchestrator-api
```

- `-p 44444:44444` — host port 44444 → container port 44444 (reachable as `http://<host-ip>:44444`).
- `-e MAX_CONCURRENCY=20` — optional; tune concurrent worker slots.

Other useful env vars (optional):

- `PORT` — default `44444` inside the container; change both the app and the publish mapping if you use another port, e.g. `-p 8080:8080` and `-e PORT=8080`.
- `TIMEOUT_BUFFER_MS` — watchdog buffer (see app code).

## 3. Reach it by IP address

On the **Docker host**, find the LAN IP, for example:

```bash
hostname -I
```

From another machine on the same network, open:

- API base: `http://<ubuntu-lan-ip>:44444`
- Swagger UI: `http://<ubuntu-lan-ip>:44444/api`
- OpenAPI JSON: `http://<ubuntu-lan-ip>:44444/api-json`

Example health check:

```bash
curl -s "http://<ubuntu-lan-ip>:44444/jobs"
```

## 4. Firewall (UFW)

If UFW is enabled, allow the published port:

```bash
sudo ufw allow 44444/tcp
sudo ufw reload
```

## 5. Logs and lifecycle

```bash
docker logs -f job-api
docker stop job-api
docker rm job-api
```

## Notes

- Job state is **in-memory**; restarting the container clears all jobs.
- For production hardening, put **nginx** or another reverse proxy in front (TLS, rate limits) and consider a process manager or orchestrator (Docker Compose, systemd, Kubernetes) as needed.
