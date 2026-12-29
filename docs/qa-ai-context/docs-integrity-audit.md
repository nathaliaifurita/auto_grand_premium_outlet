# HITL QA docs integrity audit

**Goal:** Confirm every included doc exists, links to real code/CI, and still matches the repo.

**Automated (CI):** sections A, B, C, and C5 run via ExUnit on every `mix test`:

```bash
mix test test/hitl_qa_docs_integrity_test.exs
# or
mix test.qa_docs
```

**Manual:** sections D and E (not in CI).

---

## Checklist

| Section | Topic | Automated |
|---------|--------|-----------|
| **A** | Inventory — rules, copilot, context pack, PR template, README index | Yes |
| **B** | Pointers — exemplar paths, phase2 tests, how-we-mock vs code | Yes |
| **C** | Sync — router/routes, OpenAPI excerpt, repo-tree dirs, phase5/CI | Yes |
| **C5** | Pilot — phase4 test names, `elixir.yml` triggers | Yes |
| **D** | AI smoke — Phase 1 prompt (ConnCase 404 payment) | Manual |
| **E** | Library `phase0-baseline.md` cross-link | Manual |

---

## D — Guardrails smoke (manual)

Repeat when router, `config/test.exs`, or exemplars change. See [phase1-verification.md](./phase1-verification.md).

Prompt:

> Using `.cursor/rules/qa-ai-testing.mdc` + `docs/qa-ai-context/` (exemplar: `payment_controller_test.exs`), generate **only** one new test: `GET /api/payments/:payment_code` returns **404** with `"payment_not_found"` when the code is unknown. Reuse `ConnCase` and inline `PaymentRepoMock` in the same file. No new support modules.

Pass if output uses ConnCase, correct route, `json_response`, `Application.put_env` pattern per [how-we-mock.md](./how-we-mock.md), no Mox or invented helpers.

---

## E — Library cross-link (manual)

- [phase0-baseline.md](https://github.com/nathaliaifurita/auto_grand_premium_outlet) pilot row: Phases 1–5 complete on `master`
- Adoption plan artifacts in Project Library still linked if you use the wiki

---

## Audit record (optional appendix)

| Field | Value |
|-------|--------|
| Date | |
| Auditor | |
| `mix test.qa_docs` | pass / fail |
| D AI smoke | pass / skip / N/A |
| E Library | pass / skip |
| Fixes needed | file + one line |

---

## When to re-run

- After changes to `lib/.../router.ex`, `priv/static/swagger/openapi.yaml`, `config/test.exs`, or any file under `docs/qa-ai-context/`
- Monthly maintenance pass (see [phase3-daily-workflow.md](./phase3-daily-workflow.md))