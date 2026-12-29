# How we mock boundaries (test doubles)

Clean Architecture: use cases depend on **repo/service modules** (behaviours or plain modules), not on HTTP or Agents directly in tests.

## Default in test environment

`config/test.exs` wires:

| Config key | Default module |
|------------|----------------|
| `:vehicle_repo` | `AutoGrandPremiumOutlet.Test.Support.Repositories.VehicleRepoMock` |
| `:sale_repo` | `AutoGrandPremiumOutlet.Test.Support.Repositories.SaleRepoMock` |
| `:payment_repo` | `AutoGrandPremiumOutlet.Test.Support.Repositories.PaymentRepoMock` |
| `:clock` | `AutoGrandPremiumOutlet.Test.Support.Services.ClockMock` |
| `:id_generator` / `:code_generator` | Infra implementations (stable enough for most tests) |

`BaseController` and controllers read these via `Application.get_env(:auto_grand_premium_outlet, :sale_repo)` etc.

## Controller tests (HTTP)

1. `use AutoGrandPremiumOutletWeb.ConnCase, async: false`
2. In `setup/1`, override env when defaults are not enough:

```elixir
Application.put_env(:auto_grand_premium_outlet, :payment_repo, PaymentRepoMock)
```

3. Define `PaymentRepoMock` **in the test file** (see `payment_controller_test.exs`) with only functions the use case path calls (`get`, `save`, `get_by_payment_code`, `update`, …).

**Do not** call production infra repos from controller tests.

## Use-case tests (application layer)

No `Application` env. Pass modules as **arguments**:

```elixir
CreateSale.execute(vehicle_id, cpf, FakeVehicleRepo, FakeSaleRepo, IdGeneratorMock, ClockMock)
```

Fakes are nested `defmodule` in the same `.exs`, implementing only stubs the use case invokes.

## Ecto Sandbox

`ConnCase` and `DataCase` call `setup_sandbox/1`. DB is available for migrations in CI; **domain data** for this project is mostly in-memory repos—controller tests often rely on mocks, not DB fixtures.

## Not used

- **Mox / Bypass** — not in `mix.exs`; do not add for AI drafts without approval.
- **VCR / HTTPoison mocks** — no external HTTP in core flows under test here.

## When extending shared mocks

Prefer editing `test/support/*_repo_mock.ex` when **multiple** controller specs need the same scenario. Prefer **inline** mocks when one test file needs a narrow override (sale controller exemplar).