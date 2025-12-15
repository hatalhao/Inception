# Developer Documentation (Inception)

## Overview

This project uses **Docker Compose** to orchestrate multiple services (**NGINX**, **WordPress/PHP-FPM**, **MariaDB**, **FTP**, **Redis**, **Static Website**, **Adminer**, **cAdvisor**) and **Docker volumes** to persist data across container rebuilds.

---

## 1) Environment setup from scratch

### Prerequisites

- Linux host with:
    - `docker`
    - `docker compose` (v2)
    - `make`
- User allowed to run Docker (either `root` or in the `docker` group).

Verify:

```bash
docker --version
docker compose version
make --version
```

### Required configuration files

Common required files (names may vary by project structure):

- `.env` and secrets files (environment variables used by `docker-compose.yml`)
- `docker-compose.yml`
- Service Dockerfiles and config templates (e.g., `nginx.conf`, `wp-config.php` template, init scripts)

#### `.env` (secrets & configuration)

Create a `.env` file at the location expected by your `docker-compose.yml`.

Typical variables include:

- MariaDB:
    - `MYSQL_DATABASE`
    - `MYSQL_USER`
    - db_user_password (`secret file`)
    - db_root_password (`secret file`)
- WordPress:
    - `DOMAIN_NAME`
    - `WP_ADMIN_USER`
    - wordpress_admin_password (`secret file`)
    - `WP_ADMIN_EMAIL`
    - `WP_USER`
    - wordpress_user_password (`secret file`)
    - `WP_USER_EMAIL`

Example (do **not** commit real secrets):

```env
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
MYSQL_PASSWORD=change_me
MYSQL_ROOT_PASSWORD=change_me_too

DOMAIN_NAME=https://localhost
WP_ADMIN_USER=admin
WP_ADMIN_EMAIL=admin@example.com
WP_USER=user
WP_USER_EMAIL=user@example.com
```

Notes:
- Keep `.env` out of version control (use `.gitignore`).
- If your services reference TLS certs/keys, place them in the path expected by the NGINX container build/config.

---

## 2) Build and launch (Makefile + Docker Compose)

### Standard workflow

From the project root:

```bash
make build
make up
```

If your Makefile uses different targets, list them:

```bash
make        # show available targets (if implemented)
```

### Manual Compose usage (if needed)

```bash
docker compose -f 'srcs/docker-compose.yml' build
docker compose -f 'srcs/docker-compose.yml' up -d
```

To stream logs:

```bash
docker compose -f 'srcs/docker-compose.yml' logs -f
```

To stop services:

```bash
docker compose -f 'srcs/docker-compose.yml' down
```

---

## 3) Managing containers, images, networks, and volumes

### Container lifecycle

```bash
docker compose -f 'srcs/docker-compose.yml' ps
docker compose -f 'srcs/docker-compose.yml' start
docker compose -f 'srcs/docker-compose.yml' stop
docker compose -f 'srcs/docker-compose.yml' restart
docker compose -f 'srcs/docker-compose.yml' down
```

Recreate after changes:

```bash
docker compose -f 'srcs/docker-compose.yml' up -d --build
```

### Inspect and debug

Open a shell inside a container:

```bash
docker compose -f 'srcs/docker-compose.yml' exec -it <container_name> sh
# or
docker compose -f 'srcs/docker-compose.yml' exec -it <container_name> bash
```

Check container logs:

```bash
docker compose -f 'srcs/docker-compose.yml' logs -f <container_name>
```

### Cleaning unused resources

Stop and remove containers + networks (keep volumes):

```bash
docker compose -f 'srcs/docker-compose.yml' down
```

Remove volumes too (destroys persisted DB/WP data):

```bash
docker compose -f 'srcs/docker-compose.yml' down -v
```

Prune dangling/unused Docker resources (use carefully):

```bash
docker system prune
docker volume prune
docker image prune
```

---

## 4) Data storage and persistence

### Where data lives

Persistent data is stored in **Docker volumes** (or host bind mounts) defined in `docker-compose.yml`.

Typical persisted paths:

- **MariaDB data**: `/var/lib/mysql` (inside the DB container)
- **WordPress files**: `/var/www/html` (inside the WP container)

On the host, this is usually mapped to something like:

- `~/data/mariadb` or `/home/<user>/data/mariadb`
- `~/data/wordpress` or `/home/<user>/data/wordpress`

Check the actual mapping in your `docker-compose.yml` under `volumes:` and each service’s `volumes:` section.

### How persistence works

- Rebuilding/restarting containers does **not** erase data stored in volumes.
- Data is lost only if you:
    - remove volumes (`docker compose -f 'srcs/docker-compose.yml' down -v`), or
    - delete the host directories used for bind mounts.

### Verify volumes and mountpoints

List volumes:

```bash
docker volume ls
```

Inspect a volume:

```bash
docker volume inspect <volume_name>
```

---

## Quick reference

```bash
make build
make up
make down        
make re          

docker compose -f 'srcs/docker-compose.yml' up -d --build
docker compose -f 'srcs/docker-compose.yml' logs -f
docker compose -f 'srcs/docker-compose.yml' down
docker compose -f 'srcs/docker-compose.yml' down -v   # removes volumes (destructive)
```