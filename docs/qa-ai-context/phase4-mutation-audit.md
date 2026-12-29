# Phase 4 — Assertion audit & deliberate-break (ExUnit)

**Library:** Project `mutation-audit-checklist.md`  
**Pilot tests:** Phase 2 `GetPayment` / `GetSale` use-case specs (pattern match on `{:ok, _}` / `{:error, atom}`).

---

## When to run

| Trigger | Minimum |
|---------|---------|
| New or changed `test/**/*.exs` | Deliberate-break per **assertion theme** |
| AI-assisted tests | Same + fill [phase4-audit-record.md](./phase4-audit-record.md) |
| Refactor-only | Spot-check if behavior under test moved |

---

## SUT (system under test) for this repo

| Layer | SUT | Typical break surface |
|-------|-----|------------------------|
| Use case | `lib/auto_grand_premium_outlet/use_cases/**/*.ex` `execute/…` | Wrong tuple (`:ok` vs `:error`), skip `case` clause |
| Controller | `*_controller.ex` + Fallback | Change status or `error` JSON key |
| Domain | `domain/*.ex` | Invert validation branch |

**Do not** break tests only (weaken assert)—break **production code under test**, then revert.

---

## Deliberate-break procedure (ExUnit)

1. **Baseline** — `mix test path/to/test.exs` → green; note commit SHA.
2. **Break SUT** in `lib/` (one theme per break):
   - **Happy path:** on `{:ok, struct}` branch, return `{:error, …}` instead.
   - **Error mapping:** on `{:error, :not_found}` clause, pass through `:not_found` without mapping to `:payment_not_found` / `:sale_not_found`.
   - **Controller:** change `json_response` status or error string in controller/fallback (not shown here—same idea).
3. **Run targeted test** — `mix test path:LINE` → must **fail** with `match (=) failed` or `Assertion with == failed`, showing wrong left/right tuple or field.
4. **Still green?** Strengthen assert (outcome tuple, JSON keys)—do not merge.
5. **Revert SUT** → full file green again.
6. **Record** in [phase4-audit-record.md](./phase4-audit-record.md); link from PR.

### Commands

```bash
mix test test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs
mix test test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs:36
```

---

## Worked example — `GetPayment.execute/2`

**SUT:** `lib/auto_grand_premium_outlet/use_cases/payments/get_payment.ex`

### Break A (error mapping)

Change the `:not_found` clause to return `{:error, :not_found}` (skip rename to `:payment_not_found`).

**Test:** `get_payment_test.exs:36` — `returns :payment_not_found when repo returns :not_found`

**Expected failure (observed):**

```text
match (=) failed
left:  {:error, :payment_not_found}
right: {:error, :not_found}
```

### Break B (happy path)

On `{:ok, %Payment{}}` branch, return `{:error, :payment_not_found}`.

**Test:** `get_payment_test.exs:31` — `returns payment when repo finds by payment_code`

**Expected failure (observed):**

```text
match (=) failed
left:  {:ok, %Payment{payment_code: "PAY-OK"}}
right: {:error, :payment_not_found}
```

Same pattern applies to `GetSale.execute/2` and `get_sale_test.exs` (`:sale_not_found` / `{:ok, %Sale{}}`).

### Break C (explicit error passthrough)

Change the `{:error, :payment_not_found}` clause to return `{:error, :not_found}`.

**Test:** `get_payment_test.exs:41` — repo already returns `:payment_not_found`

**Expected failure:** `match (=) failed` with `right: {:error, :not_found}` (distinct from Break A’s `:not_found` mapping).

---

## Anti-pattern (green lie)

```elixir
test "get payment works" do
  assert {:ok, _} = GetPayment.execute("PAY-OK", PaymentRepoFound)
end
```

Breaking discount-style logic in the use case can still leave `{:ok, _}`—**replace** with field-level or exact atom asserts.

---

## Merge gate

- [ ] Recording table: every new test theme → **Test failed? = Y**
- [ ] SUT breaks reverted; CI `mix test` green
- [ ] PR template: `AI-assisted` + `Assertions manually verified` + link to audit record
- [ ] No mutmut required for this Elixir API pilot (manual break default)

---

## Quick reference

```
1. mix test (green)
2. Break lib/ SUT
3. mix test path:line (red, match failed)
4. Revert lib/ (green)
5. Update phase4-audit-record.md
```