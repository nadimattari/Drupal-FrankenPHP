---
name: frankenphp-docker-infra
description: Infrastructure guide for FrankenPHP (Caddy + PHP 8.5), multi-stage Dockerfile, dev/uat/prod Docker Compose stacks, Xdebug 3, and Mailpit in this starter.
---

# FrankenPHP & Docker Infrastructure Guide

Use this skill when modifying `Dockerfile`, `.dockerignore`, `compose*.yaml`, `docker/frankenphp/Caddyfile`, `docker/php/*.ini`, `Makefile`, or `.env.example`.

## Architecture

- **Multi-stage `Dockerfile`:**
  - `base`: `dunglas/frankenphp:1-php8.5` + `mariadb-client` + Drupal 12 PHP extensions (`apcu`, `bcmath`, `exif`, `gd`, `intl`, `pdo_mysql`, `zip`) + shared `php.ini`. (OPcache is built into PHP 8.5 core.)
  - `dev`: adds `git`, `unzip`, `msmtp`, `composer:2`, `xdebug`, `php.dev.ini`, `xdebug.ini`.
  - `prod` (used by both `uat` and `prod`): copies `Caddyfile` + `php.prod.ini`, runs `composer install --no-dev --optimize-autoloader`, strips build tools, bakes `config/` and `web/` into the image.
- **Compose stacks:**
  - `compose.yaml`: shared `app` + `db` (`mariadb:11.4`) + healthcheck + `db_data`/`caddy_data`/`caddy_config` volumes.
  - `compose.dev.yaml`: bind-mounts `./:/app`, `Caddyfile`, exposes `:8080`, DB `:3306`, Mailpit `:8025`, `host.docker.internal` for Xdebug `:9003`.
  - `compose.uat.yaml`: `prod` target on `:8081` with persistent `drupal_files` and `drupal_private` volumes.
  - `compose.prod.yaml`: `prod` target on `:80`/`:443` (HTTP/3) with Caddy auto-HTTPS via `PROD_SERVER_NAME`.

## Verification Checklist

After any infra edit:
1. Validate all three compose stacks: `make dev-config && make uat-config && make prod-config`.
2. Verify HTTP & Caddy security rules (`/composer.json` and `/.htaccess` must return `403`).
3. Keep FrankenPHP in **classic mode** (`php_server`), not Worker Mode, unless all modules are audited for state persistence.
4. Keep `.env.example`, `compose*.yaml`, `Makefile`, and `README.md` synchronized.
