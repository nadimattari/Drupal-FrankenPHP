---
description: Route modified files to drupal-auditor and infra-auditor in parallel and relay their reports verbatim.
---

Inspect the current diff (`git status --short` and `git diff` / `git diff --cached`).

1. Partition changed files into:
   - **Drupal files:** `web/**`, `config/**`, `recipes/**`, `composer.json`, `composer.lock`
   - **Infra files:** `Dockerfile`, `.dockerignore`, `compose*.yaml`, `docker/**`, `Makefile`, `.env.example`
2. Launch `drupal-auditor` for the Drupal files and `infra-auditor` for the Infra files **in parallel** (skip an auditor if it has zero files).
3. Relay each auditor's report **verbatim**, without summarizing, softening, or adding commentary.
