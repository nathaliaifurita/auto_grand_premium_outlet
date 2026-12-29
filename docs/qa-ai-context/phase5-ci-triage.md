# Phase 5 — CI failure triage (AI-assisted, human decides)

**Library:** Project `ci-triage-runbook.md` (full redaction regex + decision tree).  
**This repo:** single job **Elixir CI / Build and test** → `mix test` with Postgres 15 service (`.github/workflows/elixir.yml`).

AI may **summarize sanitized logs** and suggest next steps. AI does **not** change CI pass/fail or merge.

---

## When to use

- `Elixir CI` failed on a PR or `master`
- You need faster grouping and **3 concrete next commands** before opening a ticket

**Never paste:** `SECRET_KEY_BASE`, real CPF/PII, production URLs, raw `config/test.exs` secrets into public LLMs (use placeholders).

---

## 5-step workflow

1. **Context** — job `Build and test`, branch, commit SHA, last green SHA, changed paths in PR.
2. **Sanitize** — Library redaction checklist; for this repo also redact buyer CPF in assertion output if echoed.
3. **Prompt** — rules + paste template below (max ~150 lines of log).
4. **Classify** — flake | product bug | infra | test-at-fault (decision tree in Library).
5. **You verify** — `mix test path:line` locally (Elixir 1.15+, Postgres); write **final RCA** in PR/ticket.

---

## Repo-specific signals

| Symptom | Often | Check |
|---------|-------|--------|
| `match (=) failed` left/right tuples | **Product bug** or bad merge | SUT in `lib/.../use_cases/` vs test expectation |
| `(DBConnection) connection not available` | **Infra** / Postgres service | GH Actions service health; `ecto.create` in mix alias |
| `could not compile dependency` | **Infra** / version drift | CI uses Elixir **1.15.2** / OTP **26** |
| Single test, passes on re-run | **Flake** (rare here) | `async: true` + shared Agent state (prefer `async: false` on ConnCase) |
| Wrong mock in test only | **Test-at-fault** | `how-we-mock.md`, inline fake vs `test/support` |

**Local repro:**

```bash
mix test
mix test test/path/to_test.exs:LINE --trace
```

---

## LLM prompt template (fill in)

```markdown
You assist a senior QA triaging CI. You do not decide merge.

## Context
- Repo: auto_grand_premium_outlet (Elixir ~>1.12, ExUnit, Phoenix JSON API)
- Job: Elixir CI / Build and test (`mix test`)
- Branch/commit: {{branch}} @ {{sha}}
- Last green: {{sha}}
- Changed paths: {{paths}}

## Sanitized log
\`\`\`text
{{excerpt}}
\`\`\`

## Tasks
1. Failure clusters
2. Classify each: flake | product bug | infra | test-at-fault (confidence + evidence)
3. Layer (app / test / DB / CI)
4. Exactly 3 next steps (prefer `mix test …`)
5. What you cannot know from the log

## Output
Summary · table · next 3 steps · limitations
```

---

## Redaction quick pass (this repo)

| Remove/replace | With |
|----------------|------|
| `buyer_cpf` values in logs | `12345678901` style is OK in **code**; redact if copied from prod logs |
| `password=postgres` in CI logs | `[REDACTED]` if sharing outside repo |
| Connection strings with host/user/pass | `[REDACTED_DSN]` |

---

## Merge / process

- Triage does **not** waive Phase 4 audit on new tests.
- Link triage RCA in PR comment when CI was red then fixed.

**Example record:** [phase5-triage-record.md](./phase5-triage-record.md) (pilot replay).