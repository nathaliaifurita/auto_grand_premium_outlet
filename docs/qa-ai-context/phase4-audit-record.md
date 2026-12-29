# Assertion audit record (pilot)

Filled per Library recording template for Phase 2 merged tests ([PR #5](https://github.com/nathaliaifurita/auto_grand_premium_outlet/pull/5)).

---

### Assertion audit record

- **PR / ticket:** [#5 Phase 2 trial](https://github.com/nathaliaifurita/auto_grand_premium_outlet/pull/5) (retrospective audit for Phase 4 gate)
- **Repo / branch:** `nathaliaifurita/auto_grand_premium_outlet` · baseline `master` @ `5f0f714` (post Phase 3)
- **Auditor:** HITL pilot (agent run + Nathalia merge authority)
- **Date:** 2026-12-29 (America/Sao_Paulo)
- **AI-assisted tests in PR:** **Y**

| Test (file::test name) | SUT break applied | Test failed? | Failure message (one line) | Action if N |
|------------------------|-------------------|--------------|----------------------------|-------------|
| `get_payment_test.exs` — returns payment when repo finds by payment_code | `GetPayment.execute/2` ok-branch → `{:error, :payment_not_found}` | **Y** | `match (=) failed` … `right: {:error, :payment_not_found}` | — |
| `get_payment_test.exs` — returns :payment_not_found when repo returns :not_found | Ok-branch mapping skipped: `:not_found` clause returns `{:error, :not_found}` | **Y** | `match (=) failed` … `right: {:error, :not_found}` | — |
| `get_sale_test.exs` — returns sale when repo finds by id | `GetSale.execute/2` ok-branch → `{:error, :sale_not_found}` | **Y** | `match (=) failed` … `right: {:error, :sale_not_found}` | — |
| `get_sale_test.exs` — returns :sale_not_found when repo returns :not_found | `:not_found` clause returns `{:error, :not_found}` unmapped | **Y** | `match (=) failed` … `right: {:error, :not_found}` | — |
| `get_payment_test.exs` — returns :payment_not_found when repo already returns :payment_not_found | Passthrough clause returns `{:error, :not_found}` instead of `:payment_not_found` | **Y** | `match (=) failed` … `right: {:error, :not_found}` | — |
| `get_sale_test.exs` — returns :sale_not_found when repo already returns :sale_not_found | Passthrough clause returns `{:error, :not_found}` instead of `:sale_not_found` | **Y** | `match (=) failed` … `right: {:error, :not_found}` | — |

- **mutmut / Stryker run (optional):** **N** — Elixir pilot uses manual SUT breaks only
- **Notes / waivers:** All six Phase 2 use-case tests audited with distinct SUT breaks. Re-verified locally with Elixir 1.15.8: 6 tests, 0 failures after revert.

**Sign-off:** Assertions manually verified: **Y**

---

## Copy for your next test PR

Duplicate the table section into the PR description or add a row to this file under `docs/qa-ai-context/` (one record per PR if you prefer history in-repo).