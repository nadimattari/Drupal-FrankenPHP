# Docker & FrankenPHP Index (`docker/`)

Applies when editing `Dockerfile`, `.dockerignore`, `compose*.yaml`, `docker/frankenphp/Caddyfile`, or `docker/php/*.ini`.

## Rules & Conventions

1. **FrankenPHP classic mode only:** Keep `php_server` in `docker/frankenphp/Caddyfile`. Do **not** enable FrankenPHP Worker Mode for Drupal unless every enabled module has been audited for cross-request memory/state leaks.
2. **Drupal Caddyfile security:** Preserve all rules blocking hidden files (except `/.well-known*`), PHP execution in `/vendor/` and `/sites/*/files/`, access to `/sites/*/private/`, and direct downloads of `.module`, `.twig`, `.yml`, `.inc`, `.install`, `composer.json`, etc.
3. **PHP 8.5 specifics:** OPcache is built into PHP 8.5 core—do not pass `opcache` to `install-php-extensions`.
4. **Dev / UAT / Prod separation:**
   - `dev` target: bind-mounts `./:/app`, includes Composer 2, Xdebug 3 (`start_with_request = trigger`), and `msmtp` forwarding PHP `mail()` to `mailpit:1025`.
   - `prod` target (shared by `uat` and `prod`): bakes codebase + `composer install --no-dev`, sets `opcache.validate_timestamps = 0`, strips build tools (`git`, `unzip`, `composer`), and persists only `drupal_files` and `drupal_private` volumes.
5. **Always validate Compose changes:** Run `make dev-config && make uat-config && make prod-config` after modifying any `compose*.yaml` or `.env.example`.

## Reference Skill

Load `.claude/skills/frankenphp-docker-infra/SKILL.md` for full checklists and troubleshooting.
