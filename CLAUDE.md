# Drupal 12 + FrankenPHP Starter — Agent Index

This file is the root index for AI coding agents working in this repository. Keep it short; detailed guides live in scoped `CLAUDE.md` files, `.claude/skills/`, and `docs/`.

## Stack

- **CMS:** Drupal 12 (`drupal/recommended-project:^12`), Symfony 8
- **Runtime:** FrankenPHP (`dunglas/frankenphp:1-php8.5`) in classic mode (`php_server`), PHP 8.5
- **Database:** MariaDB 11.4 (`mariadb:11.4`)
- **CLI:** Drush 15 (`vendor/bin/dr`) + Composer 2
- **Dev Tools:** Xdebug 3 (`:9003`, trigger mode) + Mailpit (`:8025`, via `msmtp`)

## Project Commands

Run `make` (or `make help`) for the full list. Key commands:

| Task | Command |
| :--- | :--- |
| Validate compose stacks | `make dev-config`, `make uat-config`, `make prod-config` |
| Build & start dev stack | `make dev-build && make dev-up` |
| Rebuild Drupal caches | `make dev-cr` |
| Run Drush 15 | `make dev-dr c='<command>'` (note: binary is `vendor/bin/dr`, not `drush`) |
| Run Composer | `make dev-composer c='<args>'` |
| View FrankenPHP logs | `make dev-logs` |
| Shell into container | `make dev-sh` |

## Scoped Indexes

- [docker/CLAUDE.md](docker/CLAUDE.md) — FrankenPHP `Caddyfile`, multi-stage `Dockerfile`, PHP/OPcache/Xdebug, Mailpit, dev/uat/prod Compose
- [web/CLAUDE.md](web/CLAUDE.md) — Drupal 12 custom modules, themes, `settings.php`, config management, and Drush 15 diagnostics
- [README.md](README.md) — Human quick-start, ports, and environment overview

## Universal Agent Rules

1. **Verify, don't guess:** Any technical claim guiding a design or implementation choice must be verified in installed source code (`web/core/`, `vendor/`), via runtime inspection (`make dev-dr`, `php -i`), or in official docs. Otherwise, explicitly mark it `[UNVERIFIED]`.
2. **Runtime diagnostics first:** Never guess service wiring, installed modules, database state, or PHP config by reading code alone—inspect the running container with `make dev-dr` or `docker compose exec app php`.
3. **Missing items first:** Whenever a request is only partially completed, start your final report with a bulleted list of what is missing or unverified.
4. **Never edit generated/vendor paths:** Do not modify `web/core/`, `web/modules/contrib/`, `web/themes/contrib/`, or `vendor/`.
5. **Human-in-the-loop Git:** Never commit, push, or open/merge PRs without explicit user approval.

## Coupling Table ("If you edit X, also check Y")

| If you modify... | Also review / update... |
| :--- | :--- |
| `docker/frankenphp/Caddyfile` | `Dockerfile` (`prod` stage `COPY`), `compose.dev.yaml` (bind mount) |
| `Dockerfile` | `.dockerignore`, `compose.dev.yaml`, `compose.uat.yaml`, `compose.prod.yaml` |
| `docker/php/php*.ini` or `xdebug.ini` | `Dockerfile` (`COPY` paths) and `compose.dev.yaml` (`XDEBUG_MODE`) |
| `composer.json` / `composer.lock` | Run `make dev-cr`; verify `prod` stage `composer install --no-dev` still works |
| `.env.example` | Keep local `.env`, `compose*.yaml`, and `README.md` in sync |
| `web/sites/default/settings.php` | Keep DB/env vars in sync with `compose.yaml` |
| Drupal site config (content types, views, fields) | Export configuration to `config/sync/` and verify diff |
| Stack versions, paths, or commands | Update `CLAUDE.md`, scoped `CLAUDE.md` files, and `.claude/skills/` |

## Workflow & Organization

- **Engineering skills:** 26 SDLC skills from `addyosmani/agent-skills` + project skills (`drupal-12-backend`, `drupal-12-theming`, `frankenphp-docker-infra`) live in `.claude/skills/`.
- **Subagents:** `.claude/agents/` (`scout`, `fact-checker`, `drupal-builder`, `infra-builder`, `drupal-auditor`, `infra-auditor`).
- **Commands:** `.claude/commands/` (`/review`, `/create-plan`, `/implement-plan`).
- **Plans & specs:** Draft/approved plans live in `docs/plans/`; versioned external specs live in `docs/specs/`.
- **Maintenance:** Update upstream skills with `npx skills update`, keep `CLAUDE.md` and stack skills in sync with stack changes, and periodically run `/doctor prompt-audit` (see [README.md](README.md#maintaining-the-agent-setup)).
