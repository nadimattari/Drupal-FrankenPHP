# Drupal 12 + FrankenPHP Starter (Docker)

A modern, reusable Docker starter for **Drupal 12** running on **FrankenPHP** (Caddy + embedded PHP 8.5) instead of traditional Apache/Nginx or DDEV/Lando, split into **Dev**, **UAT**, and **Prod** environments.

## Stack

- **Web Server & PHP:** FrankenPHP (`dunglas/frankenphp:1-php8.5`) — multi-stage `base`, `dev`, and `prod` targets
- **CMS:** Drupal 12 (`drupal/recommended-project:^12`)
- **Database:** MariaDB 11.4 LTS (`mariadb:11.4`)
- **CLI:** Drush 15 (`vendor/bin/dr`) + Composer 2 (dev stage)
- **Dev Tools:** **Xdebug 3** (port `9003`, trigger mode) & **Mailpit** (Web UI on `:8025`, PHP `mail()` pre-routed via `msmtp`)

## Quick Start (Dev)

1. Copy `.env.example` to `.env` if starting fresh, then build and start the dev stack:
   ```bash
   make dev-build
   make dev-up
   ```
2. Open:
   - **Drupal:** http://localhost:8080
   - **Mailpit (captured emails):** http://localhost:8025
   - **MariaDB:** `127.0.0.1:3306` (`drupal` / `drupal`)

3. Run `make` (or `make help`) to see all available commands across `dev`, `uat`, and `prod`.

## Environments

| File | Target | Highlights |
| :--- | :--- | :--- |
| `compose.yaml` | — | Shared `app` + `db` definitions, healthchecks, and Caddy/DB volumes |
| `compose.dev.yaml` | `dev` | Bind-mounted source (`./:/app`), Xdebug 3, Mailpit, exposed DB port, `opcache.revalidate_freq=0` |
| `compose.uat.yaml` | `prod` | Baked codebase image (no source bind-mount), persistent file volumes, port `8081` |
| `compose.prod.yaml` | `prod` | Baked codebase image, `opcache.validate_timestamps=0`, ports `80`/`443` (HTTP/3) with Caddy auto-HTTPS (`PROD_SERVER_NAME`) |

## Xdebug Usage (Dev)

- Configured with `xdebug.start_with_request = trigger` so normal page loads stay fast.
- Listen on port `9003` in VS Code or PhpStorm (map `/app` to your project root), and trigger a session via a browser Xdebug helper extension or `?XDEBUG_TRIGGER=1`.
- Set `XDEBUG_MODE=off` in `.env` to disable Xdebug completely.

## Mailpit Usage (Dev)

- PHP's `sendmail_path` is pre-configured in `docker/php/php.dev.ini` to forward all outgoing Drupal emails directly to `mailpit:1025` via `msmtp`.
- View captured emails at **http://localhost:8025**.

## Common Commands

```bash
make dev-up                                # Start dev stack
make dev-cr                                # Rebuild Drupal caches
make dev-dr c='sql:cli'                    # Open MariaDB CLI via Drush 15
make dev-dr c='ex:install <module>'        # Enable a Drupal module
make dev-composer c='require drupal/devel' # Install a contrib module
make uat-up                                # Start UAT stack (prod image on :8081)
make prod-up                               # Start Prod stack (ports 80/443)
```

## Note on FrankenPHP Worker Mode

This starter runs FrankenPHP in **classic mode** (`php_server`), which is recommended for Drupal because Drupal core and many contributed modules rely on per-request PHP lifecycle state.
