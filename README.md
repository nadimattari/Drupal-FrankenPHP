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

## AI Coding Agent Setup

This starter includes a complete AI agent workflow combining **[addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)** and the multi-agent architecture from **[Les-Tilleuls.coop](https://les-tilleuls.coop/blog/claude-code-symfony-sous-agents-mcp-commandes)**, adapted for Drupal 12 + FrankenPHP:

- **Contextual `CLAUDE.md` indexes:** Root [CLAUDE.md](CLAUDE.md) (commands, coupling table, universal rules) + scoped [docker/CLAUDE.md](docker/CLAUDE.md) and [web/CLAUDE.md](web/CLAUDE.md) (+ [AGENTS.md](AGENTS.md) for non-Claude agents).
- **Skills (`.claude/skills/`):** All 26 SDLC skills from `addyosmani/agent-skills` (tracked in `skills-lock.json`, updatable via `npx skills update`) plus 3 stack-specific skills (`drupal-12-backend`, `drupal-12-theming`, `frankenphp-docker-infra`).
- **Subagents (`.claude/agents/`):** `scout` (read-only evidence), `fact-checker` (verifies against installed Drupal 12 / PHP 8.5 / Drush 15), `drupal-builder`, `infra-builder`, `drupal-auditor`, and `infra-auditor`.
- **Commands (`.claude/commands/`):**
  - `/review` — runs `drupal-auditor` and `infra-auditor` in parallel and relays reports verbatim.
  - `/create-plan <feature>` — researches in parallel and writes a `Status: DRAFT` plan to `docs/plans/` for human approval.
  - `/implement-plan docs/plans/<plan>.md` — executes an `Status: APPROVED` plan in parallel waves with end-of-wave verification and audit gates (never auto-commits).
- **Permissions (`.claude/settings.json`):** Auto-allows read-only and verification commands (`make *-config`, `make dev-cr`, `git status/diff/log`, `composer validate`); prompts for Git publish or destructive commands. Personal overrides go in `.claude/settings.local.json` (gitignored).
- **MCP (`.mcp.json.example`):** Copy to `.mcp.json` (gitignored) to enable Context7 or add personal connectors (Jira, Figma, Google Drive). Version validated external specs in `docs/specs/`.

### Maintaining the Agent Setup

Agent instructions drift over time and consume context on every session—treat them like production code:

1. **Keep `addyosmani/agent-skills` up to date:**
   ```bash
   npx skills update                    # Update installed skills from skills-lock.json
   npx skills update --discover --prune # Pull newly added upstream skills & remove deleted ones
   npx skills list                      # List currently installed project skills
   ```
   Review `git diff .claude/skills/ skills-lock.json` before committing updates.

2. **Prevent drift in `CLAUDE.md`, stack skills, and subagents:**
   - **Update in the same commit:** Whenever you bump Drupal, PHP, Drush, or FrankenPHP versions, rename commands, or change paths, update `CLAUDE.md`, `docker/CLAUDE.md`, `web/CLAUDE.md`, and the 3 stack skills (`drupal-12-backend`, `drupal-12-theming`, `frankenphp-docker-infra`) together.
   - **Tune auditors via their lookup table:** Keep rules in `CLAUDE.md` and stack skills rather than duplicating them inside `.claude/agents/*-auditor.md`; update the auditor's Rule Lookup Table when adding new docs.
   - **Audit the config itself:** Periodically run `/doctor prompt-audit` in Claude Code to prune obsolete, bloated, or contradictory instructions across `CLAUDE.md` and `.claude/`.

3. **Day-to-day operational tips:**
   - **New subagent?** Restart your Claude Code session to load it (new `/commands` are picked up immediately).
   - **Fresh Git worktrees:** Copy gitignored local files (`.env`, `.claude/settings.local.json`, `.mcp.json`) into new worktrees so Docker/Drush commands don't fail silently.
   - **External specs:** Snapshot validated requirements from Jira, Google Drive, or Figma into `docs/specs/` so they stay versioned and accessible without personal MCP connectors.
