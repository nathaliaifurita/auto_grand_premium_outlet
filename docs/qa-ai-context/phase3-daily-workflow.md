# Phase 3 — Daily 4-step workflow (every story / PR)

**Ongoing habit** after Phase 1 (rules + context) and Phase 2 (diff-first).  
**Library:** maintenance ritual for monthly step-4 batch work (selectors N/A for this JSON API repo—focus doc sync + flake inventory).

---

## Checklist (pin or print)

| Step | You | AI |
|------|-----|-----|
| **1. Diff + ticket** | Paste AC + **git diff**; cut scope | Test plan: risks + case table |
| **2. Modular drafts** | Edit names, fakes, asserts; run `mix test` | Batch 1 happy → Batch 2 edges only |
| **3. Assertion audit** | Deliberate-break each new theme; revert | No LLM pass/fail in CI |
| **4. Maintenance** | Review diffs before merge | Doc sync, rename migrations, brittle test refactors |

**Never:** ticket-only prompts, mega-prompts, new `test/support` utils without approval, secrets in chat.

---

## Session paste order (≤2 min)

1. `.cursor/rules/qa-ai-testing.mdc`
2. `docs/qa-ai-context/README.md` (pick files for the layer: use case vs controller)
3. Exemplar path from [exemplar-test.md](./exemplar-test.md)
4. [openapi-excerpt.yaml](./openapi-excerpt.yaml) or [routes-summary.md](./routes-summary.md) if HTTP changed
5. **Unified diff** + acceptance criteria
6. One constraint line: e.g. “use-case layer only; IDs TC-x from plan”

---

## Prompt templates (Elixir / this repo)

### Step 1 — Test plan from diff

```text
You are a senior SDET. Stack: Elixir ~>1.12, ExUnit, Phoenix JSON API, Clean Architecture.

Rules: @.cursor/rules/qa-ai-testing.mdc
Exemplar style: test/auto_grand_premium_outlet/use_cases/sales/create_sale_test.exs

Tasks:
1. Summarize what the diff changes (API JSON, use case, domain).
2. Risks High/Medium/Low with evidence from diff.
3. Table: ID | type (unit/api) | preconditions | steps | expected | data notes
4. Flag human-only items.
5. Batch 1 vs Batch 2 case IDs.

Diff:
---
[paste]
---

Acceptance criteria:
---
[paste]
---
```

### Step 2a — Happy path (batch 1)

```text
Generate ONLY Batch 1 case IDs: [e.g. TC-01, TC-02].

Constraints:
- Reuse patterns from docs/qa-ai-context/how-we-mock.md
- Use case: inline Fake* modules, pass repos as execute/ args
- Controller: AutoGrandPremiumOutletWeb.ConnCase, async: false, Application.put_env if needed
- Paths under test/auto_grand_premium_outlet/... mirroring lib/
- No Mox/Bypass; no new test/support files unless listed for approval
- One outcome assertion theme per test

Exemplar: [path]
Cases:
[paste table rows]
```

### Step 2b — Edges (batch 2)

```text
Add Batch 2 only for IDs: [e.g. TC-03–TC-06].

Same constraints as Batch 1. No duplicate happy-path coverage.
One assertion theme per test.

Existing files from Batch 1:
[list paths]
```

### Step 3 — Assertion audit (human; record in PR)

Use deliberate-break on each **new** assertion theme before merge:

1. Break SUT (wrong return, skip error clause, bad mock data).
2. Test must **fail** with a clear message.
3. Revert → green.
4. PR lines: `AI-assisted: Y/N` · `Assertions manually verified: Y/N`

See Project Library `mutation-audit-checklist.md` for full procedure.

### Step 4 — Maintenance (as needed / monthly)

**This API repo:**

| Touch | Action |
|-------|--------|
| Router/OpenAPI changed | Update `routes-summary.md`, `openapi-excerpt.yaml`; run `mix test.qa_docs` |
| Mock layout changed | Update `how-we-mock.md`, `config/test.exs` notes |
| New layer pattern | Add row to `exemplar-test.md` |
| Flaky test | Fix root cause; no `Process.sleep`; document in PR |

**Monthly:** follow Library `maintenance-ritual.md` — doc sync pass on `docs/qa-ai-context/`.

---

## Example flow (completed in-repo)

| Phase | Artifact |
|-------|----------|
| 2 trial | [phase2-trial-record.md](./phase2-trial-record.md) — diff-first on GetPayment/GetSale |

Reuse that document as the template for the next **real** feature PR.

---

## Definition of done (Phase 3 habit)

- [ ] Every test PR used diff + AC, not ticket alone
- [ ] ≤2 AI batches per feature (happy → edges)
- [ ] Deliberate-break noted or mutation checklist linked
- [ ] `.github/pull_request_template.md` merge-gate lines filled