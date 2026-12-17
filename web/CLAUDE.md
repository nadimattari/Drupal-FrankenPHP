# Drupal 12 Application Index (`web/`)

Applies when working on custom modules (`web/modules/custom/`), custom themes (`web/themes/custom/`), recipes (`recipes/`), `web/sites/default/settings.php`, or exported config (`config/sync/`).

## Rules & Conventions

1. **Never edit core or contrib:** Only modify files under `web/modules/custom/`, `web/themes/custom/`, `recipes/`, `config/sync/`, and `web/sites/default/settings.php`.
2. **Drupal 12 + PHP 8.5 + Symfony 8:**
   - Use PHP 8.5 features, strict types (`declare(strict_types=1);`), constructor property promotion, and PHP attributes (e.g. `#[Hook(...)]` for OOP hooks instead of legacy `.module` procedural hooks where applicable).
   - Remember Drupal 12 removed legacy core modules/themes (Claro, Olivero, Stable 9, Toolbar, Shortcut, Contact, etc.); verify availability in `web/core/` before referencing them.
3. **Drush 15 CLI:** The binary is `vendor/bin/dr` (invoked via `make dev-dr c='...'` or `make dev-cr`), not `drush`.
4. **Runtime inspection first:** Check installed modules, database state, and services via `make dev-dr c='...'` rather than assuming from code.
5. **Config sync & secrets:** Never hardcode production credentials or secrets in `settings.php` or `config/sync/`. Read environment variables via `getenv()`.

## Reference Skills

- Backend/modules: `.claude/skills/drupal-12-backend/SKILL.md`
- Theming/Twig/SDC: `.claude/skills/drupal-12-theming/SKILL.md`
