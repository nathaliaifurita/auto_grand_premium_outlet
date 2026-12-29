# AI-assisted QA context pack

Human-in-the-Loop pilot for [auto_grand_premium_outlet](https://github.com/nathaliaifurita/auto_grand_premium_outlet): Elixir/Phoenix **JSON API**, Clean Architecture, ExUnit.

Use this folder with Cursor rule `.cursor/rules/qa-ai-testing.mdc` (or Copilot via repo-root `copilot-instructions.md`).

## Paste order (each AI session)

1. **Guardrails** — `.cursor/rules/qa-ai-testing.mdc` (or enable the rule in Cursor).
2. **This index** — files below that apply to the task.
3. **Layout** — [repo-tree.md](./repo-tree.md).
4. **Exemplar** — [exemplar-test.md](./exemplar-test.md) (path + pattern; paste file body only if needed).
5. **HTTP surface** — [routes-summary.md](./routes-summary.md) and/or [openapi-excerpt.yaml](./openapi-excerpt.yaml) (full spec: `priv/static/swagger/openapi.yaml`).
6. **Task** — user story, acceptance criteria, and **git diff** (prefer diff over ticket text).
7. **Output constraints** — e.g. “controller tests only; reuse `ConnCase`; no new `test/support` files; happy path batch only.”

## Files in this pack

| File | Purpose |
|------|---------|
| [repo-tree.md](./repo-tree.md) | `lib/` / `test/` map for QA-relevant folders |
| [exemplar-test.md](./exemplar-test.md) | Golden patterns for domain, use case, and controller tests |
| [routes-summary.md](./routes-summary.md) | API methods and paths from the router |
| [naming-conventions.md](./naming-conventions.md) | ExUnit file/module/`describe` naming |
| [how-we-mock.md](./how-we-mock.md) | `Application` env, inline fakes, `test/support` mocks |
| [openapi-excerpt.yaml](./openapi-excerpt.yaml) | Payments/webhook slice for paste sessions |
| [phase1-verification.md](./phase1-verification.md) | Phase 1 acceptance checklist (completed) |
| [docs-integrity-audit.md](./docs-integrity-audit.md) | Pack integrity audit (automated ExUnit + manual D/E) |

**Phase 1 status:** guardrails + bundle complete on `master`.  
**Phase 2 example:** [phase2-trial-record.md](./phase2-trial-record.md) (diff-first test plan + GetPayment/GetSale unit tests).  
**Phase 3 (daily):** [phase3-daily-workflow.md](./phase3-daily-workflow.md) — 4-step checklist + Elixir prompt templates; PR template in `.github/pull_request_template.md`.  
**Phase 4 (quality gate):** [phase4-mutation-audit.md](./phase4-mutation-audit.md) · [phase4-audit-record.md](./phase4-audit-record.md) (deliberate-break on GetPayment/GetSale).  
**Phase 5 (CI triage):** [phase5-ci-triage.md](./phase5-ci-triage.md) · [phase5-triage-record.md](./phase5-triage-record.md) (Elixir CI / `mix test` replay).

## Run tests locally

```bash
mix test
mix test test/auto_grand_premium_outlet_web/controllers/sale_controller_test.exs
```

CI: `.github/workflows/elixir.yml` runs `mix test` with Postgres 15 service (Sandbox).

## What not to paste into cloud LLMs

Secrets, real PII, production URLs, full `k8s/secret.yaml` contents, or live webhook credentials. Use synthetic fixtures consistent with existing tests.