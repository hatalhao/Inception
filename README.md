*This project has been created as part of the 42 curriculum by hatalhao.*

# Inception

## Description
This project is a small infrastructure stack orchestrated with Docker Compose. The goal is to build and run multiple services as isolated containers, wired together through a private Docker network, with persistent data stored on the host.

At a high level, the stack provides:
- Nginx as the TLS reverse proxy/entrypoint (port 443)
- WordPress (PHP-FPM)
- MariaDB as the database
- Redis as a cache/session backend
- FTP access to the WordPress files
- Adminer for DB administration
- A static “website” container
- cAdvisor for container metrics

## Project Description (Docker, sources, and design choices)
### Docker usage
The project is built around Docker images defined in `srcs/requirements/*/Dockerfile` and orchestrated by `srcs/docker-compose.yml`. Each service is built locally (no prebuilt images) and runs as its own container.

### Sources included
- `srcs/docker-compose.yml`: service definitions, network, volumes, secrets
- `srcs/requirements/*`: per-service Dockerfiles and config/entrypoint scripts
- `secrets/`: secret files mounted via Docker secrets (and/or used to populate environment variables)
- `Makefile`: convenience targets to build/up/down/clean/logs

### Main design choices
- **One concern per container**: Nginx, DB, WordPress, cache, etc. are separated for clarity and failure isolation.
- **Private network**: services communicate over the `inception` bridge network; only the entrypoint is exposed.
- **Healthchecks + dependencies**: `depends_on` uses healthchecks to sequence startup (DB/Redis before WordPress; WordPress before Nginx/FTP).
- **Persistence**: WordPress and MariaDB data are stored under `/home/${USER}/data/*` using bind mounts configured as Compose “local” volumes.

### Comparisons
#### Virtual Machines vs Docker
- **VMs** virtualize hardware and run a full OS per machine (heavier, slower to start, more resource overhead).
- **Docker containers** share the host kernel and package only what the service needs (lighter, faster startup, easier to replicate environments).
- For this project, Docker is a good fit because the services are independent processes that benefit from repeatable builds and easy orchestration.

#### Secrets vs Environment Variables
- **Environment variables** are convenient for non-sensitive configuration, but can leak via process inspection, logs, and misconfiguration; they also tend to get copied around (shell history, CI logs).
- **Docker secrets** mount sensitive values as files under `/run/secrets/*`, avoiding embedding them in images and making it easier to control access per service.
- This repository uses Compose **secrets** (see `secrets:` in `srcs/docker-compose.yml`) and also uses **environment variables** for runtime configuration. A common approach is: keep *non-sensitive* config in `.env`, keep *sensitive* values in `secrets/`, and never commit real secrets.

#### Docker Network vs Host Network
- **Host network** removes network isolation (containers share the host network stack); it’s simpler but increases the blast radius and port-collision risk.
- **Docker bridge networks** provide isolation and service-name DNS, making inter-service traffic private by default.
- This project uses a dedicated **bridge** network (`inception`) so internal services are reachable by container name without exposing their ports publicly.

#### Docker Volumes vs Bind Mounts
- **Docker volumes** are managed by Docker (portable, easy backups/migrations via Docker tooling).
- **Bind mounts** map a specific host path into a container (transparent and easy to inspect, but more coupled to host paths/permissions).
- Here, volumes are declared as “local” volumes with `driver_opts` and `type: none` so they behave like **bind mounts** to `/home/${USER}/data/wordpress` and `/home/${USER}/data/mariadb`.

## Instructions
### Prerequisites
- Docker Engine + Docker Compose v2 (`docker compose`)
- `make`

### 1) Configure environment variables
`srcs/docker-compose.yml` references variables like `${DOMAIN_NAME}`, `${MYSQL_USER}`, `${WP_ADMIN_USER}`, etc. The simplest setup is to create a `.env` file at the repository root (Docker Compose reads it automatically when run from the root).

Example skeleton (adjust values to your needs):
```bash
cat > .env << 'EOF'
DOMAIN_NAME=hatalhao.42.fr

MYSQL_DATABASE=wordpress
MYSQL_USER=wp_user
MYSQL_PASSWORD=change_me
MYSQL_ROOT_PASSWORD=change_me_too

WP_ADMIN_USER=admin
WP_ADMIN_PASSWORD=change_me
WP_ADMIN_EMAIL=admin@example.com

WP_USER=user
WP_USER_PASSWORD=change_me
WP_USER_EMAIL=user@example.com

REDIS_PASSWORD=change_me
FTP_USER_PASSWORD=change_me
EOF
```

### 2) Prepare persistent data directories
The Compose volumes point to `/home/${USER}/data/...`.

```bash
mkdir -p "$HOME/data/wordpress" "$HOME/data/mariadb"
```

### 3) Provide required secret files
`srcs/docker-compose.yml` mounts several secrets (certificate, DB passwords, Redis/FTP secrets, etc.). Ensure the referenced files exist under `secrets/` with the expected names.

Tip: check what is required by looking at the `secrets:` section in `srcs/docker-compose.yml`.

### 4) Build and run
```bash
make
```

Useful commands:
```bash
make logs
make ps
make down
make clean
make fclean
```

### 5) Reset data (destructive)
```bash
make data
```

## Resources
### References
- Docker Docs: https://docs.docker.com/
- Docker Compose: https://docs.docker.com/compose/
- Docker Secrets (Compose): https://docs.docker.com/compose/how-tos/use-secrets/
- Docker networking overview: https://docs.docker.com/network/
- Docker volumes & bind mounts: https://docs.docker.com/storage/
- Nginx documentation: https://nginx.org/en/docs/
- WordPress documentation: https://wordpress.org/documentation/
- MariaDB documentation: https://mariadb.com/kb/en/documentation/
- Redis documentation: https://redis.io/docs/
- Adminer: https://www.adminer.org/
- cAdvisor: https://github.com/google/cadvisor
- vsftpd (manual): https://security.appspot.com/vsftpd.html

### AI usage
AI assistance (GitHub Copilot Chat) was used to:
- Draft and structure this `README.md` according to the assignment requirements.
- Cross-check the documented commands and service list against `Makefile` and `srcs/docker-compose.yml`.

No application/runtime code was generated or modified by AI as part of this README update.
