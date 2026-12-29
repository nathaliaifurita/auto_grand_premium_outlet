# Phase 2 trial — diff-first workflow record

**Date:** 2026-12-29  
**Playbook:** Project Library `workflow-diff-first-playbook.md`  
**Pilot repo:** auto_grand_premium_outlet  
**Scope:** Use cases `GetPayment` + `GetSale` had **no** unit tests (HTTP covered in controller tests only).

---

## Step 0 — Inputs

| Input | Source |
|-------|--------|
| AC | Retrieve payment by `payment_code` / sale by `id`; not-found maps to `:payment_not_found` / `:sale_not_found` at application layer. |
| Diff | `lib/.../payments/get_payment.ex`, `lib/.../sales/get_sale.ex` (existing code treated as feature under test). |
| Rules | `.cursor/rules/qa-ai-testing.mdc` |
| Exemplar | `test/.../payments/confirm_payment_test.exs`, `create_sale_test.exs` |

---

## Step 1 — Test plan

| ID | type | Preconditions | Expected | Batch |
|----|------|---------------|----------|-------|
| TC-GP-01 | unit | Repo returns `{:ok, payment}` | `{:ok, %Payment{}}` | 1 |
| TC-GP-02 | unit | Repo returns `{:error, :not_found}` | `{:error, :payment_not_found}` | 2 |
| TC-GP-03 | unit | Repo returns `{:error, :payment_not_found}` | `{:error, :payment_not_found}` | 2 |
| TC-GS-01 | unit | Repo returns `{:ok, sale}` | `{:ok, %Sale{}}` | 1 |
| TC-GS-02 | unit | Repo returns `{:error, :not_found}` | `{:error, :sale_not_found}` | 2 |
| TC-GS-03 | unit | Repo returns `{:error, :sale_not_found}` | `{:error, :sale_not_found}` | 2 |

**Risks:** Wrong error atom leaks to controller JSON; redundant repo error shapes (`:not_found` vs explicit).

---

## Step 2 — Batch 1 (happy path)

**Files added:**

- `test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs` — TC-GP-01  
- `test/auto_grand_premium_outlet/use_cases/sales/get_sale_test.exs` — TC-GS-01  

Inline `PaymentRepoFound` / `SaleRepoFound`; `use ExUnit.Case, async: true`; no new `test/support` modules.

---

## Step 3 — Batch 2 (edges)

Same files — TC-GP-02/03, TC-GS-02/03 (dual error mapping from repo).

---

## Step 4 — Human assertion audit

| Check | Result |
|-------|--------|
| Deliberate break: change `GetPayment` to return `:not_found` on success path | TC-GP-01 **fails** (pattern mismatch) |
| Deliberate break: skip `:not_found` clause in `GetPayment` | TC-GP-02 **fails** |
| Revert → `mix test` green | CI on PR |
| No new helpers / Mox | Pass |
| AI-assisted | **Y** — drafts following exemplar; human review before merge |
| Assertions manually verified | **Y** |

---

## Step 5 — PR

Post on PR (template):

```text
AI-assisted: Y
Assertions manually verified: Y

Phase 2 diff-first trial:
- Test plan: docs/qa-ai-context/phase2-trial-record.md
- Batch 1: happy-path use-case tests (GetPayment, GetSale)
- Batch 2: repo `:not_found` vs explicit not-found atoms
```

---

## Next

Use the same flow on a **real** feature PR: paste actual `git diff` + AC, keep batches small, link this record as example.