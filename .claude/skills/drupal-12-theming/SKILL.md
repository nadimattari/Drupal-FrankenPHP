---
name: drupal-12-theming
description: Drupal 12 theming guide for custom themes, Twig templates, Single Directory Components (SDC), libraries, and accessibility in this starter.
---

# Drupal 12 Theming Guide

Use this skill when creating or editing custom themes (`web/themes/custom/`), Twig templates, Single Directory Components (SDC), or CSS/JS asset libraries.

## Core Principles

1. **Base themes in Drupal 12:**
   - Legacy themes (`olivero`, `claro`, `stable9`) were removed from Drupal 12 core. Verify available base themes in `web/core/themes/` or generate a starter theme with `make dev-dr c='generate-theme my_theme'`.
2. **Single Directory Components (SDC):**
   - Prefer SDC (`components/<name>/<name>.component.yml`, `<name>.twig`, `<name>.css`, `<name>.js`) for reusable UI components.
   - Define explicit `props` and `slots` schemas in `*.component.yml`.
3. **Twig & Libraries:**
   - Never use `|raw` on untrusted user input.
   - Declare CSS/JS assets in `<theme>.libraries.yml` and attach via `{{ attach_library('my_theme/lib') }}` or `#attached`.
   - Rebuild caches (`make dev-cr`) after adding new templates, components, or libraries.
4. **Accessibility:**
   - Pair with `.claude/skills/accessibility-engineering/SKILL.md` for WCAG 2.2 AA compliance (semantic HTML, keyboard navigation, contrast, ARIA only when needed).
