# Repository tree (QA-relevant)

Concise map for test placement and navigation. Full narrative: root `README.md`.

## `lib/` (production code)

```text
lib/
├── auto_grand_premium_outlet/
│   ├── domain/                    # Entities + repository/service behaviours (ports)
│   │   ├── vehicle.ex, sale.ex, payment.ex
│   │   ├── repositories/          # VehicleRepository, SaleRepository, PaymentRepository
│   │   └── services/              # Clock, IdGenerator, CodeGenerator (behaviours)
│   ├── use_cases/
│   │   ├── vehicles/              # create, update, get, list_*, vehicle_filter
│   │   ├── sales/                 # create, get, complete, cancel
│   │   ├── payments/              # create, get, confirm, cancel
│   │   └── params_normalizer.ex
│   └── infra/
│       ├── repositories/          # Agent/in-memory implementations
│       └── services/              # Concrete clock, id/code generators
└── auto_grand_premium_outlet_web/
    ├── router.ex                  # All HTTP routes (API + dev dashboard)
    ├── controllers/               # Vehicle, Sale, Payment, PaymentWebhook, Base, Fallback
    ├── serializers/               # JSON shapes
    ├── endpoint.ex
    └── fallback_controller.ex     # Error JSON mapping
```

## `test/` (mirror layers)

```text
test/
├── test_helper.exs                # ExUnit + Ecto Sandbox manual mode
├── support/
│   ├── conn_case.ex               # Phoenix.ConnTest + sandbox
│   ├── data_case.ex               # Repo + errors_on/1
│   ├── clock_mock.ex
│   └── *_repo_mock.ex             # Default doubles (see config/test.exs)
├── auto_grand_premium_outlet/
│   ├── domain/                    # Entity unit tests
│   └── use_cases/                 # Per use-case tests (inline fakes)
└── auto_grand_premium_outlet_web/
    ├── controllers/               # API integration-style tests
    └── views/                     # ErrorView, etc.
```

## Config & CI

| Path | Role |
|------|------|
| `config/test.exs` | Test endpoint, Sandbox DB, default repo/clock mocks |
| `mix.exs` | `test` alias: `ecto.create`, `ecto.migrate`, `test` |
| `.github/workflows/elixir.yml` | Elixir 1.15 / OTP 26, Postgres 15, `mix test` |

## API docs (for contract tests)

- `priv/static/swagger/openapi.yaml`
- Swagger UI: `/docs` (see `router.ex`)

## Out of scope for default AI QA batches

- `k8s/` manifests (deploy only; no secrets in prompts)
- `Dockerfile` / `docker-compose.yml` unless testing container behavior explicitly