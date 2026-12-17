---
description: Execute an APPROVED plan from docs/plans/ in dependency waves with parallel builders, end-of-wave verification, and auditor gates.
disable-model-invocation: true
---

# Implement Plan Protocol

Plan file: `$ARGUMENTS`

## 1. Approval Gate (Mandatory)
- Read the plan file at `$ARGUMENTS`.
- Verify it explicitly contains `Status: APPROVED`.
- If it is `Status: DRAFT` or missing `Status: APPROVED`, **stop immediately** and ask the user to review and approve the plan first.

## 2. Wave Execution
Execute waves strictly in dependency order:
- Launch **at most 4 builder subagents in parallel** per wave (`drupal-builder` / `infra-builder`).
- Every builder receives an **explicit, disjoint list of files** it owns.
- Shared files (`composer.json`, `compose*.yaml`, `config/sync/`, `CLAUDE.md`) remain owned by you (the orchestrator).
- Wait for all builders in the wave to finish and fulfill any valid **Out-of-Scope Requests** on shared files.

## 3. End-of-Wave Verification & Audit Gate
Once the working tree is quiet at the end of a wave:
1. Run the verification commands from the plan (e.g., `make dev-config`, `make uat-config`, `make prod-config`, `make dev-cr`, `php -l`).
2. Run `drupal-auditor` and/or `infra-auditor` on the wave's diff.
3. Route any verification failures or `BLOCKER`/`MAJOR` audit findings back to the file's owning builder.
4. **Max 2 fix loops per wave:** if issues persist after 2 correction loops, stop and ask the user how to proceed.

## 4. Final Handoff (No Auto-Commit)
- Never run `git commit` or `git push`.
- Report any missing/incomplete items **first**, followed by files changed, verification results, and audit status so the user can review `git diff` before committing.
