# Phase 1 verification (guardrails + context pack)

**Plan:** Human-in-the-Loop AI-Accelerated QA — Phase 1  
**Repo:** auto_grand_premium_outlet  
**Date:** 2026-12-29

## 1.1 Repo rules — done

| Item | Location |
|------|----------|
| Cursor guardrails | `.cursor/rules/qa-ai-testing.mdc` |
| Copilot pointer | `copilot-instructions.md` |

## 1.2 Context bundle — done

| Item | Location |
|------|----------|
| Index + paste order | [README.md](./README.md) |
| Layout | [repo-tree.md](./repo-tree.md) |
| Exemplars | [exemplar-test.md](./exemplar-test.md) |
| Routes | [routes-summary.md](./routes-summary.md) |
| Naming | [naming-conventions.md](./naming-conventions.md) |
| Mocking | [how-we-mock.md](./how-we-mock.md) |
| API excerpt | [openapi-excerpt.yaml](./openapi-excerpt.yaml) |

## Acceptance test (tiny feature prompt)

**Prompt used (dry run):**

> Using `.cursor/rules/qa-ai-testing.mdc` + `docs/qa-ai-context/` (exemplar: `payment_controller_test.exs`), generate **only** one new test: `GET /api/payments/:payment_code` returns **404** with `"payment_not_found"` when the code is unknown. Reuse `ConnCase` and inline `PaymentRepoMock` in the same file. No new support modules.

**Pass criteria (Phase 1.2):**

| Check | Result |
|-------|--------|
| Uses `AutoGrandPremiumOutletWeb.ConnCase`, not raw `Plug.Test` | Pass — matches exemplar |
| Path `/api/payments/#{code}` and `json_response/2` | Pass — matches existing controller tests |
| Mock via `Application.put_env` + local `PaymentRepoMock` | Pass — [payment_controller_test.exs](../../test/auto_grand_premium_outlet_web/controllers/payment_controller_test.exs) |
| No invented `test/support/helpers.ex` or Mox | Pass |
| Naming per [naming-conventions.md](./naming-conventions.md) | Pass |
| Status/body aligned with [openapi-excerpt.yaml](./openapi-excerpt.yaml) | Pass |

**Outcome:** **Phase 1 verified** — AI drafts can be constrained to existing helpers and patterns. Next step is **Phase 2**: diff-first workflow on a real PR (see Project Library `workflow-diff-first-playbook.md`).

## Repeat this verify after pack changes

When fixtures, router, or `config/test.exs` mocks change, re-run the prompt above (or equivalent for the touched layer) and update the checklist.