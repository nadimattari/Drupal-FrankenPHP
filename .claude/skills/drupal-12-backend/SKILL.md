---
name: drupal-12-backend
description: Drupal 12 backend development guide for custom modules, OOP hooks, services, plugins, config management, PHP 8.5, and Drush 15 (dr) in this FrankenPHP starter.
---

# Drupal 12 Backend Guide

Use this skill when building or modifying custom modules (`web/modules/custom/`), recipes (`recipes/`), `settings.php`, or exported config (`config/sync/`).

## Core Principles

1. **Drupal 12 + PHP 8.5 + Symfony 8:**
   - Start every PHP file with `declare(strict_types=1);`.
   - Prefer OOP hooks with `#[Hook('...')]` attributes in `src/Hook/` classes over procedural `.module` functions.
   - Use PHP attributes for plugins (`#[Block(...)]`, `#[FieldFormatter(...)]`, etc.) instead of legacy Doctrine annotations.
   - Use dependency injection via constructor property promotion and autowiring in `*.services.yml` — avoid static `\Drupal::service()` calls inside classes.
2. **Verify against installed Drupal 12 core:**
   - Drupal 12 removed several deprecated modules/themes (Claro, Olivero, Stable 9, Toolbar, Shortcut, Contact, Ban, Search, etc.). Always inspect `web/core/` before referencing a core service, class, or module.
3. **Runtime diagnostics first (Drush 15):**
   - Binary is `vendor/bin/dr` (run via `make dev-dr c='...'`).
   - Rebuild caches after service, route, hook, or plugin changes: `make dev-cr`.
   - Enable modules: `make dev-dr c='ex:install my_module'`.
   - Inspect database: `make dev-dr c='sql:query "..."'`.
4. **Configuration & Security:**
   - Sanitize all render output (use Twig auto-escaping or `#plain_text` / `#markup` safely).
   - Protect routes with explicit `_permission` or `_custom_access` requirements and CSRF tokens where mutating state.
   - Keep `settings.php` environment-driven (`getenv('DB_*')`); never commit secrets.
