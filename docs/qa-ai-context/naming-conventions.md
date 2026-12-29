# Naming conventions (ExUnit / this repo)

Override only via team PR. AI-generated tests must match these patterns.

## Files and modules

| Layer | Path pattern | Module pattern |
|-------|--------------|----------------|
| Domain | `test/auto_grand_premium_outlet/domain/<entity>_test.exs` | `AutoGrandPremiumOutlet.Domain.<Entity>Test` |
| Use case | `test/auto_grand_premium_outlet/use_cases/<area>/<action>_test.exs` | `AutoGrandPremiumOutlet.UseCases.<Area>.<Action>Test` |
| Controller | `test/auto_grand_premium_outlet_web/controllers/<name>_controller_test.exs` | `AutoGrandPremiumOutletWeb.<Name>ControllerTest` |
| Shared mocks | `test/support/<name>_mock.ex` | `AutoGrandPremiumOutlet.Test.Support.<...>` |

Mirror `lib/` folder names (`sales`, `payments`, `vehicles`).

## `describe` / `test` names

- **`describe`:** HTTP tests → `"VERB /api/..."` (e.g. `"GET /api/payments/:payment_code"`). Use cases → function or scenario (`"execute/…"` or short behavior label).
- **`test`:** outcome first — `"returns 404 when payment is not found"`, `"creates a sale when vehicle is available"`.
- Avoid: `test_1`, `works`, `regression`.

## Test doubles in files

| Style | Naming | When |
|-------|--------|------|
| Inline fake repo | `FakeVehicleRepo`, `FakeSaleRepo` | Use-case tests; pass as args to `execute/...` |
| Inline controller mock | `VehicleRepoMock`, `PaymentRepoMock` in same `.exs` | Controller tests overriding env in `setup` |
| Shared mock | `test/support/*_repo_mock.ex` | Default `config/test.exs` wiring |

Do not introduce `Mox`, `Bypass`, or new top-level `test/helpers/` without PR approval.

## JSON / API contract keys

- Assert on **string** error keys from controllers (`"payment_not_found"`, `"vehicle_not_found"`) unless testing domain atoms directly.
- Request bodies use **snake_case** JSON keys matching OpenAPI (`vehicle_id`, `buyer_cpf`, `payment_code`).

## Synthetic data

| Field | Convention |
|-------|------------|
| CPF | 11-digit fakes already in tests (`12345678901`) — not real persons |
| IDs | `sale-123`, `vehicle-1`, or UUID-shaped strings from mocks — no prod IDs |
| Payment code | `PAY123`-style literals in mocks |

## What AI must not invent

- New `AutoGrandPremiumOutlet.Test.Utils` or similar
- Wrong app name prefix (`MyApp.*`)
- `async: true` on controller tests that set `Application.put_env` without restore pattern