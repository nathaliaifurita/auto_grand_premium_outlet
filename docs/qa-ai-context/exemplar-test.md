# Exemplar tests (patterns to copy)

Do not dump entire proprietary files into prompts unless needed; prefer opening the path in the IDE. Below: **which file models which layer** and what to mimic.

## 1. Use case — inline fakes + execute args

**Path:** `test/auto_grand_premium_outlet/use_cases/sales/create_sale_test.exs`

**Module:** `AutoGrandPremiumOutlet.UseCases.Sales.CreateSaleTest`

**Pattern:**

- `use ExUnit.Case, async: true`
- Nested `defmodule FakeVehicleRepo` / `FakeSaleRepo` / `IdGeneratorMock` / `ClockMock` implementing only callbacks the use case calls
- Call `CreateSale.execute(vehicle_id, cpf, FakeVehicleRepo, FakeSaleRepo, IdGeneratorMock, ClockMock)`
- Assert `{:ok, %Sale{}}` or `{:error, reason}` — no HTTP, no `Application` env

**When to use:** new or changed code under `lib/auto_grand_premium_outlet/use_cases/`.

## 2. Domain entity — describe + pure asserts

**Path:** `test/auto_grand_premium_outlet/domain/sale_test.exs`

**Module:** `AutoGrandPremiumOutlet.Domain.SaleTest`

**Pattern:**

- `use ExUnit.Case, async: true`
- `describe "new/1"` (or function under test)
- Build attrs maps; assert on structs and error atoms (`:invalid_cpf`, `:invalid_state`)

**When to use:** invariants on `Domain.Vehicle`, `Domain.Sale`, `Domain.Payment`.

## 3. Controller — ConnCase + JSON contract

**Path:** `test/auto_grand_premium_outlet_web/controllers/sale_controller_test.exs`

**Module:** `AutoGrandPremiumOutletWeb.SaleControllerTest`

**Pattern:**

- `use AutoGrandPremiumOutletWeb.ConnCase, async: false`
- `setup` with `Application.put_env(:auto_grand_premium_outlet, :sale_repo, SaleRepoMock)` (local modules defined in the same file)
- `describe "POST /api/sales"` / `GET /api/sales/:sale_id"`
- `post(conn, "/api/sales", %{...})` then `json_response(conn, 201)` and field asserts
- Error bodies: `json_response(conn, 404)["error"] == "vehicle_not_found"`

**When to use:** new or changed routes in `lib/auto_grand_premium_outlet_web/router.ex`.

## 4. Shared behaviour mocks (optional)

**Paths:** `test/support/vehicle_repo_mock.ex`, `sale_repo_mock.ex`, `payment_repo_mock.ex`, `clock_mock.ex`

**Modules:** `AutoGrandPremiumOutlet.Test.Support.Repositories.*`

Wired in `config/test.exs` as default `:vehicle_repo`, `:sale_repo`, `:payment_repo`, `:clock`. Extend these when many controller tests need the same data; otherwise local mocks in the test file are fine (sale controller exemplar).

## Helpers

| Module | Use |
|--------|-----|
| `AutoGrandPremiumOutlet.DataCase` | DB sandbox + `errors_on/1` |
| `AutoGrandPremiumOutletWeb.ConnCase` | `build_conn`, sandbox, `Phoenix.ConnTest` imports |