# 🚘 Auto Grand Premium Outlet API

REST API for managing vehicles, sales, and payments, built in Elixir/Phoenix following the principles of **Clean Architecture** and **SOLID**.

## 📋 Table of Contents

- [About the Project](#-about-the-project)
- [Technologies](#-technologies)
- [Architecture and Project Structure](#-architecture-and-project-structure)
- [Principles and Patterns](#-principles-and-patterns)
- [Installation](#-installation)
- [Running the Project](#-running-the-project)
- [Tests](#-tests)
- [API Endpoints](#-api-endpoints)
- [Usage Examples](#-usage-examples)
- [Docker](#-docker)
- [Kubernetes](#-kubernetes)
- [Documentation](#-documentation)
- [Configuration](#-configuration)
- [Storage](#-storage)
- [Project Status](#-project-status)
- [Contributing](#-contributing)
- [License](#-license)
- [Author](#-author)

## 🚀 About the Project

Management system for a premium vehicle dealership that allows:
- Vehicle registration and management
- Sales creation and tracking
- Payment processing
- Webhooks for integration with external systems

The project was developed by rigorously following the principles of **Clean Architecture** and **SOLID**, ensuring clean, testable, and maintainable code.

## 🛠 Technologies

- **Elixir** ~> 1.12
- **Phoenix** ~> 1.6.16
- **Ecto** ~> 3.6
- **PostgreSQL** (optional, using in-memory storage by default)
- **Phoenix Swagger** for API documentation
- **OpenAPI 3.0** for the API specification

## 🏗 Architecture and Project Structure

The project follows **Clean Architecture** with a clear separation of responsibilities between layers, and the code is organized to reflect those layers in the directory structure.

```text
Domain (Core)
  ├── Entities
  │     - Payment, Sale, Vehicle
  │     - Business rules and invariants
  ├── Repositories (Ports/Behaviours)
  │     - Data access contracts (e.g. VehicleRepository)
  └── Services (Ports)
        - Clock, IdGenerator, CodeGenerator

Use Cases (Application)
  ├── Payments
  ├── Sales
  ├── Vehicles
  ├── ParamsNormalizer        (input parameter normalization)
  └── VehicleFilter           (vehicle filtering/sorting)

Infrastructure (Adapters)
  ├── Repositories (Implementations)
  │     - Concrete repository implementations (e.g. in-memory Agents)
  └── Services (Implementations)
        - Real implementations of Clock, IdGenerator, CodeGenerator

Web (Interface)
  ├── Controllers             (HTTP exposure of the API)
  ├── Serializers             (Domain → JSON conversion)
  └── BaseController          (dependency injection for the use cases)
```

This architecture is reflected directly in the folder structure:

```text
lib/
├── auto_grand_premium_outlet/
│   ├── domain/                     # Domain layer (Core)
│   │   ├── entities/               # Entities: Payment, Sale, Vehicle
│   │   ├── repositories/           # Repositories (Ports/Behaviours)
│   │   └── services/               # Services (Ports: Clock, IdGenerator, CodeGenerator)
│   ├── use_cases/                  # Application layer
│   │   ├── payments/               # Payment use cases
│   │   ├── sales/                  # Sales use cases
│   │   ├── vehicles/               # Vehicle use cases
│   │   ├── params_normalizer.ex    # Input parameter normalization
│   │   └── vehicle_filter.ex       # Vehicle filtering/sorting
│   └── infra/                      # Infrastructure layer (Adapters)
│       ├── repositories/           # Concrete repository implementations
│       └── services/               # Concrete service implementations
└── auto_grand_premium_outlet_web/  # Web layer (Interface)
    ├── controllers/                # HTTP controllers
    ├── serializers/                # Domain → JSON serializers
    └── base_controller.ex          # BaseController (dependency injection)

test/
├── auto_grand_premium_outlet/
│   ├── domain/                     # Entity tests (Domain)
│   └── use_cases/                  # Use case tests (Application)
└── auto_grand_premium_outlet_web/
    └── controllers/                # Controller tests (Web)
```

## 🎯 Principles and Patterns

### Applied Principles

- ✅ **Dependency Rule**: Dependencies always point inward (the Domain does not depend on outer layers)
- ✅ **Framework Independence**: The domain core does not know about Phoenix, Ecto, HTTP, or JSON
- ✅ **UI Independence**: Use cases can be reused by an HTTP API, CLI, jobs, etc.
- ✅ **Database Independence**: Repositories are abstractions (behaviours); the implementation can switch from in-memory Agents to Postgres without impacting the domain

### Clean Architecture

- ✅ **Clear layer separation**: Domain, Use Cases, Infrastructure, and Web
- ✅ **100% independent domain**: Business rules isolated from infrastructure details
- ✅ **Ports & Adapters**: Repositories and Services defined as behaviours (ports), with concrete implementations in the infrastructure layer
- ✅ **Dependency Injection**: `BaseController` centralizes how use cases receive concrete repositories and services

### SOLID

- ✅ **SRP (Single Responsibility Principle)**  
  Each module has a clear responsibility (e.g. `ParamsNormalizer` only normalizes parameters; `VehicleFilter` only filters/sorts vehicles).
- ✅ **OCP (Open/Closed Principle)**  
  Behaviours and use cases are open for extension (new repo/service implementations) without needing to modify the domain.
- ✅ **LSP (Liskov Substitution Principle)**  
  Concrete implementations can replace the behaviours (`VehicleRepository`, `SaleRepository`, `PaymentRepository`) without breaking consumers.
- ✅ **ISP (Interface Segregation Principle)**  
  Focused and minimal interfaces, separating responsibilities into specific behaviours.
- ✅ **DIP (Dependency Inversion Principle)**  
  Use cases depend on **abstractions** (repository and service behaviours), never on concrete implementations.

### DRY (Don't Repeat Yourself)

- ✅ **BaseController**: Centralizes dependency helpers (repos/services), avoiding repetition in each controller.
- ✅ **VehicleFilter**: Centralizes vehicle filtering and sorting logic.
- ✅ **ParamsNormalizer**: Centralizes input parameter normalization (types, keys, conversions).
- ✅ **Serializers**: Reuse of Domain → JSON transformation logic across endpoints.

## ▶️ Running the Project

### Docker Compose (Recommended)

The simplest way to run the project locally:

```bash
# Copy the example environment variables file
cp .env.example .env

# Edit .env and configure SECRET_KEY_BASE (generate with: mix phx.gen.secret)

# Start all services
docker compose up
```

The server will be available at `http://localhost:4000`

To run in the background:
```bash
docker compose up -d
```

To stop:
```bash
docker compose down
```

## 🧪 Tests

Run all tests:

```bash
mix test
```

Run tests for a specific module:

```bash
mix test test/auto_grand_premium_outlet/domain/payment_test.exs
```

## 📡 API Endpoints

### Vehicles

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/vehicles/available` | Lists available vehicles ordered by price |
| `GET` | `/api/vehicles/sold` | Lists sold vehicles ordered by price |
| `GET` | `/api/vehicles/:id` | Fetches a vehicle by ID |
| `POST` | `/api/vehicles` | Creates a new vehicle |
| `PUT` | `/api/vehicles/:id` | Updates a vehicle |

### Sales

| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/api/sales` | Creates a new sale |
| `GET` | `/api/sales/:sale_id` | Retrieves a sale |

### Payments

| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/api/payments` | Creates a new payment |
| `GET` | `/api/payments/:payment_code` | Retrieves a payment |

### Webhooks

| Method | Endpoint | Description |
|--------|----------|-------------|
| `PUT` | `/api/webhooks/payments` | Webhook to confirm/cancel a payment |

## 💡 Usage Examples

### Full Flow: Create Vehicle → Sell → Pay

```bash
# 1. Create a vehicle
VEHICLE_ID=$(curl -s -X POST http://localhost:4000/api/vehicles \
  -H 'Content-Type: application/json' \
  -d '{
    "brand": "Toyota",
    "model": "Corolla",
    "year": 2022,
    "color": "Preto",
    "price": 120000,
    "license_plate": "ABC1D23"
  }' | jq -r '.id')

echo "Vehicle ID: $VEHICLE_ID"

# 2. Create a sale
SALE_ID=$(curl -s -X POST http://localhost:4000/api/sales \
  -H 'Content-Type: application/json' \
  -d "{
    \"vehicle_id\": \"$VEHICLE_ID\",
    \"buyer_cpf\": \"12345678901\"
  }" | jq -r '.id')

echo "Sale ID: $SALE_ID"

# 3. Create a payment
PAYMENT_RESPONSE=$(curl -s -X POST http://localhost:4000/api/payments \
  -H 'Content-Type: application/json' \
  -d "{
    \"sale_id\": \"$SALE_ID\",
    \"amount\": 120000
  }")

PAYMENT_CODE=$(echo $PAYMENT_RESPONSE | jq -r '.payment_code')
echo "Payment Code: $PAYMENT_CODE"

# 4. Confirm the payment via webhook
curl -X PUT "http://localhost:4000/api/webhooks/payments" \
  -H "Content-Type: application/json" \
  -d "{
    \"payment_code\": \"$PAYMENT_CODE\",
    \"status\": \"paid\"
  }" | jq .

# 5. Check the updated payment
curl -s "http://localhost:4000/api/payments/$PAYMENT_CODE" | jq '.status'

# 6. Check the updated sale
curl -s "http://localhost:4000/api/sales/$SALE_ID" | jq '.status'

# 7. Check that the vehicle was marked as sold
curl -s "http://localhost:4000/api/vehicles/$VEHICLE_ID" | jq '.status'
# Result: "sold"
```

### List Available Vehicles

```bash
curl -X GET http://localhost:4000/api/vehicles/available \
  -H 'accept: application/json' | jq .
```

### List Sold Vehicles

```bash
curl -X GET http://localhost:4000/api/vehicles/sold \
  -H 'accept: application/json' | jq .
```

### Update Vehicle

```bash
curl -X PUT "http://localhost:4000/api/vehicles/$VEHICLE_ID" \
  -H 'Content-Type: application/json' \
  -d '{
    "price": 130000
  }' | jq .
```

### Payment Confirmation Webhook

```bash
curl -X PUT "http://localhost:4000/api/webhooks/payments" \
  -H "Content-Type: application/json" \
  -d "{
    \"payment_code\": \"$PAYMENT_CODE\",
    \"status\": \"paid\"
  }" | jq .
```

### Payment Cancellation Webhook

```bash
curl -X PUT "http://localhost:4000/api/webhooks/payments" \
  -H "Content-Type: application/json" \
  -d "{
    \"payment_code\": \"$PAYMENT_CODE\",
    \"status\": \"cancelled\"
  }" | jq .
```

## ☸️ Kubernetes

The project includes complete Kubernetes manifests for cluster deployment.

### Prerequisites

- Kubernetes cluster configured
- `kubectl` installed and configured

### Deploy

1. **Update the secrets** in `k8s/secret.yaml`:
```bash
# Generate a secret key base
mix phx.gen.secret

Edit k8s/secret.yaml and update:
- POSTGRES_PASSWORD
- SECRET_KEY_BASE
- DATABASE_URL
```

2. **Apply the manifests**:
```bash
kubectl apply -f k8s/
```

3. **Check the status**:
```bash
kubectl get pods -n auto-grand-premium-outlet
kubectl get services -n auto-grand-premium-outlet
```

For more details, see [k8s/README.md](./k8s/README.md)

## 📚 Documentation

### API

- **Swagger UI**: `http://localhost:4000/swagger/index.html`
- **OpenAPI Spec**: `priv/static/swagger/openapi.yaml`

## 🔧 Configuration

### Development Environment

The configurations are in `config/dev.exs`. By default, the project uses in-memory repositories (Agents) to make development easier.

### Test Environment

The configurations are in `config/test.exs`. Mocks are used for isolated tests.

### Production Environment

The configurations are in `config/prod.exs`. Configure the environment variables as needed.

## 🧩 Storage

By default, the project uses **in-memory storage** (Elixir Agents) to make development easier. The repositories are:

- `AutoGrandPremiumOutlet.Infra.Repositories.VehicleRepo`
- `AutoGrandPremiumOutlet.Infra.Repositories.SaleRepo`
- `AutoGrandPremiumOutlet.Infra.Repositories.PaymentRepo`

To use PostgreSQL, configure Ecto and update the repositories as needed.

## 👥 Author

| [<img loading="lazy" src="https://avatars.githubusercontent.com/u/8690168?v=4" width=115><br><sub>Nathalia Freire - RM359533</sub>](https://github.com/nathaliaifurita) |
| :---: |

- Developed following Clean Architecture and SOLID principles

---
