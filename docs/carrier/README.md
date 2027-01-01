# users_client HITL patch (temporary carrier)

Download for local apply:

```bash
curl -fsSLO https://raw.githubusercontent.com/nathaliaifurita/auto_grand_premium_outlet/chore/users-client-hitl-patch-carrier/docs/carrier/users-client-hitl-ai-accelerated-pilot.patch
cd users_client && git checkout qa/hitl-ai-accelerated-pilot && git am # then 0002 patch: git am docs/carrier/0002-... # first: git am ~/users-client-hitl-ai-accelerated-pilot.patch
```

Phase 1 sign-off (users_client @ 9b9b75f): `0003-phase1-guardrails-signoff.patch` (same bytes as `0001-docs-qa-complete-Phase-1-verification-with-guardrail.patch`).

README Phase 0 + pack table (users_client `main` @ 27f2f52): `0004-fix-qa-ai-readme-phase0-table.patch`

```bash
curl -fsSLO https://raw.githubusercontent.com/nathaliaifurita/auto_grand_premium_outlet/chore/users-client-hitl-patch-carrier/docs/carrier/0004-fix-qa-ai-readme-phase0-table.patch
cd users_client && git checkout main && git pull && git am 0004-fix-qa-ai-readme-phase0-table.patch
```

Rebase onto main after PR #20: `0004-phase1-guardrails-signoff-rebased-after-pr20.patch` (resolves README.md conflict).

Allure CI: `0005-allure-github-action-users-client.patch`
