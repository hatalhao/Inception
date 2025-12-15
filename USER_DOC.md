# Inception — User Documentation

This document explains what the stack provides and how to operate it as an end user.

---

## 1) What services are provided

This project runs a small web stack using Docker (via Docker Compose). Typical services include:

- **NGINX**: Front web server / reverse proxy (TLS/HTTPS termination).
- **WordPress (PHP-FPM)**: The website application.
- **MariaDB**: Database for WordPress.

Depending on the project configuration, you may also have optional services such as:

- **Redis**: Cache backend for WordPress.
- **Adminer**: Database administration UI.
- **FTP**: File transfer access to the WordPress files.

To see the exact list for your setup, check:
- `srcs/docker-compose.yml`

---

## 2) Start and stop the project

### Prerequisites
- Docker Engine installed
- Docker Compose v2 (`docker compose ...`) available
- Sufficient permissions to run Docker (typically membership in the `docker` group)

### Start (recommended)
From the project root (where `Makefile` is located):

```bash
docker compose -f 'srcs/docker-compose.yml' up -d --build
```

### Stop (keep data/volumes)
```bash
docker compose -f 'srcs/docker-compose.yml' stop
```

### Stop + remove containers (keep volumes)
```bash
docker compose -f 'srcs/docker-compose.yml' down
```

### Stop + remove containers and volumes (deletes database/files)
Use this only if you want to reset everything:

```bash
docker compose -f 'srcs/docker-compose.yml' down -v
```

### Restart
```bash
docker compose -f 'srcs/docker-compose.yml' restart
```

---

## 3) Access the website and the administration panel

### Website
- Open a browser and go to the configured host/domain.
- Common defaults:
    - `https://localhost/`
    - `https://<your-domain>/`

If your stack uses a custom domain, ensure it resolves to your machine:
- Add an entry to `/etc/hosts` (if required by your setup), e.g.:
    ```text
    127.0.0.1  <your-domain>
    ```

### WordPress administration panel
- Go to:
    - `https://<host>/wp-admin`
- Log in with the WordPress admin credentials (see **Credentials** below).

### Database administration panel
Adminer is part of the compose file, access will usually be documented in `docker-compose.yml` via the subdomain admin or  configured location in nginx configuration which redirect to the aforementioned subdomain:
- `http://localhost/adminer` or `https://<host>/adminer` or `https://admin.<your-domain>`

Check running ports with:
```bash
docker compose -f 'srcs/docker-compose.yml' ps
```

---

## 4) Locate and manage credentials

Credentials are typically stored in one of these places (depending on the project layout):

- **Environment file**: `.env`
- **Docker secrets** (recommended): files under a `secrets/` directory
- **Compose configuration**: `docker-compose.yml` (references to env/secrets)
- **Service configs**:
    - NGINX config (server name, TLS paths)
    - WordPress config (database host/user/password)
    - MariaDB init scripts (initial database/user creation)

### What to look for
Common variables/secret names:
- WordPress:
    - `WORDPRESS_ADMIN_USER`
    - `WORDPRESS_ADMIN_EMAIL`
    - wordpress_admin_password (`secret file`)
    - wordpress_user_password (`secret file`)
- Database:
    - `MYSQL_DATABASE`
    - `MYSQL_USER`
    - db_root_password (`secret file`)
    - db_user_password (`secret file`)

### Changing credentials
1. Update the `.env` and/or secret files used by the project.
2. Recreate containers so changes are applied:
     ```bash
     docker compose -f 'srcs/docker-compose.yml' up -d --build
     ```
3. If you changed database initialization credentials after the database already exists, you may need to:
     - update users inside the DB manually, or
     - reset volumes (`docker compose -f 'srcs/docker-compose.yml' down -v`) **(destructive)**
---

## 5) Check services are running correctly

### Check container status
```bash
make ps
```
You want all services to show as **running**.

### View logs
- All services:
    ```bash
    make logs
    ```
- A single service:
    ```bash
    docker compose -f 'srcs/docker-compose.yml' logs -f nginx
    docker compose -f 'srcs/docker-compose.yml' logs -f wordpress
    docker compose -f 'srcs/docker-compose.yml' logs -f mariadb
    ```

### Basic HTTPS check
From the host machine:
```bash
curl -I https://localhost
```
(Replace `localhost` with your configured host/domain.)

### Exec into a container (advanced)
```bash
docker compose -f 'srcs/docker-compose.yml' exec nginx sh
docker compose -f 'srcs/docker-compose.yml' exec wordpress sh
docker compose -f 'srcs/docker-compose.yml' exec mariadb sh
```

### Typical indicators of a healthy stack
- NGINX responds on port 443
- WordPress homepage loads without 502/504 errors
- Database container has no repeated restart loops
- Logs do not show connection failures between WordPress and MariaDB

---

## 6) Common operational tasks

### Update / rebuild images after changes
```bash
docker compose -f 'srcs/docker-compose.yml' up -d --build
```
or using `make`:
```bash
make up
```

### Clean unused Docker resources (optional)
```bash
docker system prune
```
(Add `-a` and/or `--volumes` only if you understand the impact.)

---

## 7) Where to find configuration files

Project layouts vary, but common locations are:

- `srcs/docker-compose.yml` — service definitions
- `srcs/requirements/nginx/` — NGINX config and TLS setup
- `srcs/requirements/wordpress/` — WordPress/PHP-FPM image and config
- `srcs/requirements/mariadb/` — MariaDB image/init scripts
- `volumes/` — bind mounts (if used) for persistent data

---

## 8) Troubleshooting checklist

- **502/504 from NGINX**: WordPress/PHP-FPM may be down or misconfigured.
    - Check: `docker compose -f 'srcs/docker-compose.yml' logs -f wordpress`
- **WordPress can’t connect to DB**:
    - Verify DB variables and network hostnames in `.env` and secrets.
    - Check: `docker compose -f 'srcs/docker-compose.yml' logs -f mariadb`
- **Changes not applied**:
    - Rebuild: `docker compose -f 'srcs/docker-compose.yml' up -d --build` or `make up`
    - If data-related: confirm whether volumes need a reset (destructive).

---

If you need exact hostnames, ports, and credential filenames, refer to your `srcs/docker-compose.yml` and `.env` (or `secrets/`) used by the project.