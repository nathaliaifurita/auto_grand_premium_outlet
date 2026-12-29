# API routes summary

Source: `lib/auto_grand_premium_outlet_web/router.ex`. Pipeline: `:api` accepts JSON.

Base prefix for REST resources: **`/api`**.

## Vehicles (`/api/vehicles`)

| Method | Path | Controller action | Purpose |
|--------|------|-------------------|---------|
| `POST` | `/api/vehicles` | `VehicleController.create` | Register a vehicle |
| `PUT` | `/api/vehicles/:id` | `VehicleController.update` | Update vehicle fields |
| `GET` | `/api/vehicles/available` | `VehicleController.index` | List available vehicles (by price) |
| `GET` | `/api/vehicles/sold` | `VehicleController.sold` | List sold vehicles |
| `GET` | `/api/vehicles/:id` | `VehicleController.show` | Get one vehicle by id |

## Sales (`/api/sales`)

| Method | Path | Controller action | Purpose |
|--------|------|-------------------|---------|
| `POST` | `/api/sales` | `SaleController.create` | Start a sale for a vehicle |
| `GET` | `/api/sales/:sale_id` | `SaleController.index` | Get sale status by id |

## Payments (`/api/payments`)

| Method | Path | Controller action | Purpose |
|--------|------|-------------------|---------|
| `POST` | `/api/payments` | `PaymentController.create` | Create payment for a sale |
| `GET` | `/api/payments/:payment_code` | `PaymentController.index` | Get payment by code |

## Webhooks (`/api/webhooks`)

| Method | Path | Controller action | Purpose |
|--------|------|-------------------|---------|
| `PUT` | `/api/webhooks/payments` | `PaymentWebhookController.handle` | Confirm or cancel payment (external integration) |

## Documentation & dev-only

| Method | Path | Notes |
|--------|------|--------|
| Forward | `/docs` | OpenAPI / Swagger UI (`openapi.yaml`) |
| `GET` | `/dashboard` | LiveDashboard (dev/test only) |
| Forward | `/dev/mailbox` | Swoosh preview (dev only) |

For request/response schemas, prefer excerpts from `priv/static/swagger/openapi.yaml` in AI sessions rather than pasting the full file.