# Core PHP + MySQL + phpMyAdmin (Docker)

A **core (plain) PHP** project that runs on **PHP's built-in development server** inside Docker, with MySQL and phpMyAdmin alongside it.

> **Intended use: local development only.** The PHP built-in server (`php -S`) is single-process and has no production hardening. Do not deploy this setup as-is to production. Use Nginx/Apache with PHP-FPM there instead.

No framework is required: drop your `.php` files in the project root and they are served directly at `http://localhost:8001`. Composer is available if you want to add packages.

## Stack

| Service      | Image / Build                           | Container name         | Host port → Container port |
|--------------|-----------------------------------------|------------------------|----------------------------|
| `php`        | Built from `Dockerfile` (`php:8.4-cli`) | `php_container`        | `8001` → `8000` |
| `mysql`      | `mysql:8.0`                             | `mysql_container`      | `3307` → `3306` |
| `phpmyadmin` | `phpmyadmin/phpmyadmin`                 | `phpmyadmin_container` | `8081` → `80`   |

All services share a bridge network called `app-network`, so they reach each other by service name (`mysql`, `php`, `phpmyadmin`).

**PHP image includes:** `pdo_mysql`, `mysqli`, `zip`, Git, unzip, and Composer.

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/install/) (bundled with Docker Desktop)

Check your install:

```bash
docker --version
docker compose version
```

## Environment settings

Docker Compose reads local settings from `.env`. Create it from the safe example:

```bash
# Windows PowerShell
Copy-Item .env.example .env

# Linux/macOS or Git Bash
cp .env.example .env
```

Then edit `.env` and choose your own database passwords and host ports. `.env` is ignored by Git, while `.env.example` is kept as a template. Do not commit real passwords.

Important variables:

| Variable | Used for |
|----------|----------|
| `PHP_HOST_PORT` | PHP application port on the host |
| `PHPMYADMIN_HOST_PORT` | phpMyAdmin port on the host |
| `MYSQL_HOST_PORT` | MySQL port on the host |
| `MYSQL_DATABASE` | Initial database name |
| `MYSQL_USER` | Initial application database user |
| `MYSQL_PASSWORD` | Application database user password |
| `MYSQL_ROOT_PASSWORD` | MySQL root password |

## Project structure

```
.
├── .env                 # local settings – create from .env.example; ignored by Git
├── .env.example         # safe template for local settings
├── .gitignore
├── docker-compose.yml
├── Dockerfile
├── index.php            # application code (served from the project root)
└── README.md
```

## Quick start

```bash
# 1. Create your local environment file (skip if it already exists)
Copy-Item .env.example .env  # Windows PowerShell
# cp .env.example .env       # Linux/macOS or Git Bash

# 2. Build images and start everything in the background
docker compose up -d --build

# 3. Open in your browser
#    PHP app     -> http://localhost:8001
#    phpMyAdmin  -> http://localhost:8081

# 4. Stop everything when done
docker compose down
```

## Docker commands

> On older installs, replace `docker compose` with `docker-compose`.

### Start / build

| Command | What it does |
|---------|--------------|
| `docker compose up` | Start all services in the foreground (logs shown in terminal, `Ctrl+C` stops them) |
| `docker compose up -d` | Start all services in the background (detached) |
| `docker compose up -d --build` | Rebuild images, then start in the background (use after changing the `Dockerfile`) |
| `docker compose up -d --force-recreate` | Recreate containers even if nothing changed |
| `docker compose up -d php` | Start only the `php` service (and its dependency `mysql`) |
| `docker compose build` | Build images without starting containers |
| `docker compose build --no-cache` | Rebuild images from scratch, ignoring the cache |

### Stop / remove

| Command | What it does |
|---------|--------------|
| `docker compose stop` | Stop containers but keep them (and data) |
| `docker compose start` | Start containers that were previously stopped |
| `docker compose restart` | Restart all services |
| `docker compose restart php` | Restart a single service |
| `docker compose down` | Stop and remove containers and the network. **Database data is kept.** |
| `docker compose down -v` | Same as above **and delete volumes**, which wipes all MySQL data |
| `docker compose down --rmi all` | Also remove the images used by the services |
| `docker compose down --remove-orphans` | Also remove containers for services no longer in the compose file |

### Status / logs

| Command | What it does |
|---------|--------------|
| `docker compose ps` | List this project's containers and their status |
| `docker compose ps -a` | Include stopped containers |
| `docker compose logs` | Show logs for all services |
| `docker compose logs -f` | Follow logs live |
| `docker compose logs -f php` | Follow logs for one service |
| `docker compose logs --tail=50 mysql` | Show only the last 50 lines |
| `docker compose top` | Show running processes in each container |
| `docker compose config` | Validate and print the resolved compose file |

### Run commands inside containers

| Command | What it does |
|---------|--------------|
| `docker compose exec php bash` | Open a shell in the running PHP container |
| `docker compose exec php php -v` | Check the PHP version |
| `docker compose exec php php -m` | List installed PHP extensions |
| `docker compose exec php composer install` | Install Composer dependencies |
| `docker compose exec php composer require vendor/package` | Add a package |
| `docker compose exec php composer update` | Update dependencies |
| `docker compose exec mysql mysql -u root -p` | Open a MySQL shell as root (enter `MYSQL_ROOT_PASSWORD`) |
| `docker compose exec mysql mysql -u sandesh_mysql -p test_db` | Open a MySQL shell as the app user (use `MYSQL_PASSWORD`) |
| `docker compose run --rm php php script.php` | Run a one-off PHP script in a temporary container |

### Database backup / restore

```bash
# Backup (enter the configured root password when prompted)
docker compose exec mysql mysqldump -u root -p test_db > backup.sql

# Restore (enter the configured root password when prompted)
docker compose exec -T mysql mysql -u root -p test_db < backup.sql
```

## Data persistence

MySQL data is stored in the named Docker volume **`mysql_data`**, so it survives container restarts and removal.

- Stop containers but **keep** data: `docker compose down`
- Stop containers and **delete** all database data: `docker compose down -v`

The `MYSQL_*` environment variables (database, user, passwords) are only applied the **first time** the volume is initialised. If you change them later, run `docker compose down -v`, then start again.

The `.env` and `.dockerignore` files keep local settings and large or unnecessary files out of the project image.

## How it works

- **Live code reload:** the project folder is mounted into the container at `/app` (`.:/app`), so edits on your machine show up immediately with no rebuild.
- **Built-in server:** PHP runs `php -S 0.0.0.0:8000 -t .` inside the container. The host address is `http://localhost:8001` from this project's `.env` settings.
- **Startup order:** `depends_on` starts `mysql` before `php` and `phpmyadmin`, but does not wait for MySQL to be *ready*. If your app fails on the very first boot, wait a few seconds and retry (or add a `healthcheck`).

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `SQLSTATE[HY000] [2002] Connection refused` | MySQL is still starting. Wait a few seconds, and confirm the host is `mysql`, not `localhost`. |
| `Port is already allocated` | Change `PHP_HOST_PORT`, `MYSQL_HOST_PORT`, or `PHPMYADMIN_HOST_PORT` in `.env`, then run `docker compose up -d`. |
| `Access denied for user` | Credentials changed after the volume was created. Run `docker compose down -v` and start again. |
| `vendor/` folder missing | The bind mount hides the `vendor/` created during the image build. Run `docker compose exec php composer install`. |
| `Dockerfile` changes not applied | Rebuild with `docker compose up -d --build`. |
| Container exits immediately | Check `docker compose logs php` for the error. |

## Notes

- Composer is pinned to major version 2 in the Dockerfile for reproducible builds.
- `.dockerignore` excludes `.env`, Git files, Composer dependencies, and local MySQL data from the Docker build context.
