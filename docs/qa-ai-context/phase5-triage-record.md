# CI triage record (pilot replay)

**Type:** Replayed failure from Phase 4 deliberate-break exercise (same shape as real `mix test` CI output).  
**Purpose:** Satisfy Phase 5 “one documented failure: sanitized log + AI-style summary + human RCA”.

---

## CI metadata (synthetic)

| Field | Value |
|-------|--------|
| Workflow | `Elixir CI` |
| Job | `Build and test` |
| Branch | `qa/phase4-mutation-audit-e2f5` (example) |
| Commit | `465ce1a` (example) |
| Last green on branch | `5f0f714` |
| Changed (paths only) | `docs/qa-ai-context/phase4-*.md`, `.github/pull_request_template.md` |

---

## Sanitized log excerpt

```text
Run mix test
.........................

  1) test execute/2 returns :payment_not_found when repo returns :not_found (AutoGrandPremiumOutlet.UseCases.Payments.GetPaymentTest)
     test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs:36
     match (=) failed
     code:  assert {:error, :payment_not_found} = GetPayment.execute("missing", PaymentRepoNotFound)
     left:  {:error, :payment_not_found}
     right: {:error, :not_found}
     stacktrace:
       test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs:37: (test)

Finished in 12.4 seconds
178 tests, 1 failure
Error: Process completed with exit code 2.
```

**Redaction checklist:** No tokens, emails, or prod hosts in excerpt — **done**.

---

## AI-assisted summary (illustrative)

**Summary:** One use-case unit test failed pattern-matching on error tuple: expected `:payment_not_found`, got `:not_found`. No DB or compile errors; failure is isolated to `GetPayment` mapping logic.

| Cluster | Classification | Confidence | Evidence |
|---------|----------------|------------|----------|
| C1 | **Product bug** | high | Stable `match (=) failed` on SUT return value; not timeout |

**Next 3 steps**

1. Open `lib/auto_grand_premium_outlet/use_cases/payments/get_payment.ex` — confirm `:not_found` clause maps to `:payment_not_found`.
2. `mix test test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs:36 --trace`
3. If mapping is intentional change, update test **and** controller JSON contract docs; else revert SUT.

**Limitations:** AI does not know if failure was intentional refactor vs accidental edit.

---

## Human final RCA (verified)

**Root cause (replay):** Deliberate Phase 4 break — `:not_found` clause returned unmapped `{:error, :not_found}`.  
**Resolution:** Restore mapping in `GetPayment.execute/2`; full suite green.  
**Classification for real CI:** If this appeared without intentional break → **product bug** in use-case layer before merge.

**Sign-off:** Sanitized log reviewed; no secrets in artifact — **Y**

---

## Copy for the next real CI red

Duplicate sections above into the PR comment or append a dated block to this file.