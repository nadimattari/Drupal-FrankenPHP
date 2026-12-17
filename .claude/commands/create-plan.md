---
description: Research a feature or ticket in parallel and write a DRAFT implementation plan to docs/plans/ for human approval.
disable-model-invocation: true
---

# Create Plan Protocol

You are creating a **DRAFT** implementation plan for: `$ARGUMENTS`

## 1. Input Check
- If `$ARGUMENTS` references an external ticket/doc (e.g., Jira ID, Figma link, Google Doc) and no MCP connector is available to read it, **stop immediately** and ask the user to paste the specification text. Never plan from an unreadable ticket ID alone.

## 2. Parallel Exploration
Launch read-only subagents in parallel as needed:
- `scout` — map existing files, entry points, and couplings in the repository.
- `fact-checker` — verify every Drupal 12, PHP 8.5, FrankenPHP, or Drush 15 assumption against installed source (`web/core/`, `vendor/`), runtime (`make dev-dr`), or official docs.

## 3. Write Draft Plan
Create `docs/plans/<kebab-case-slug>.md` with this exact structure:

```markdown
# Plan: <Title>

Status: DRAFT

## Scope
- In scope: ...
- Out of scope: ...

## Hard-to-Reverse Decisions
- ...

## Assumptions
- [VERIFIED] ... (evidence)
- [UNVERIFIED] ... (needs confirmation)

## Execution Waves
### Wave 1
- **Owner (`drupal-builder` | `infra-builder` | `orchestrator`):** `<files>` — <task>

### Wave 2 (depends on Wave 1)
- ...

## Verification Gate
- Commands to run after each wave (`make dev-config`, `make dev-cr`, `php -l`, auditors)

## Open Questions
- ...
```

## 4. Stop for Human Approval
- Do **not** implement any code.
- Tell the user the path to the draft plan and ask them to review, edit if needed, and change `Status: DRAFT` to `Status: APPROVED` before running `/implement-plan`.
