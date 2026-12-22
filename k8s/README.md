# Kubernetes Manifests

This directory contains all the Kubernetes manifests needed to deploy the Auto Grand Premium Outlet application on a Kubernetes cluster.

## 📋 Files

- `namespace.yaml` - Namespace to isolate the resources
- `configmap.yaml` - Non-sensitive application configuration
- `secret.yaml` - Secrets (passwords, tokens, etc.) - **WARNING: Update before use!**
- `postgres-service.yaml` - PostgreSQL Deployment and Service
- `app-deployment.yaml` - Phoenix application Deployment
- `app-service.yaml` - Services (ClusterIP and NodePort)
- `ingress.yaml` - Ingress for external routing (optional)

## 🚀 Deploy

### Prerequisites

2. `kubectl` configured

### Steps

1. **Update the Secrets** (IMPORTANT!):
```bash
# Generate a secret key base
mix phx.gen.secret

Edit the secret.yaml file and update:
- POSTGRES_PASSWORD
- SECRET_KEY_BASE
- DATABASE_URL (with the correct password)
```

2. **Create the namespace**:
```bash
kubectl apply -f k8s/namespace.yaml
```

3. **Apply the resources in order**:
```bash
# ConfigMap
kubectl apply -f k8s/configmap.yaml

# Secrets
kubectl apply -f k8s/secret.yaml

# PostgreSQL
kubectl apply -f k8s/postgres-service.yaml

# Wait until PostgreSQL is ready
kubectl wait --for=condition=ready pod -l app=postgres -n auto-grand-premium-outlet --timeout=300s

# Application
kubectl apply -f k8s/app-deployment.yaml

# Services
kubectl apply -f k8s/app-service.yaml

# Ingress (optional)
kubectl apply -f k8s/ingress.yaml
```

### Full Deploy (All resources)

```bash
kubectl apply -f k8s/
```

## 🔍 Verification

### Check Pods

```bash
kubectl get pods -n auto-grand-premium-outlet
```

### Check Services

```bash
kubectl get services -n auto-grand-premium-outlet
```

### Check Logs

```bash
# Application logs
kubectl logs -f deployment/auto-grand-premium-outlet -n auto-grand-premium-outlet

# PostgreSQL logs
kubectl logs -f deployment/postgres -n auto-grand-premium-outlet
```

### Access the Application

**Via NodePort:**
```bash
# Discover the node IP
kubectl get nodes -o wide

# Access via NodePort (port 30080)
curl http://<NODE_IP>:30080/api/vehicles/available
```

**Via Port Forward:**
```bash
kubectl port-forward -n auto-grand-premium-outlet service/auto-grand-premium-outlet-service 4000:80

# In another terminal
curl http://localhost:4000/api/vehicles/available
```

**Via Ingress:**
```bash
# Add to /etc/hosts (or equivalent)
# <INGRESS_IP> auto-grand-premium-outlet.local

curl http://auto-grand-premium-outlet.local/api/vehicles/available
```

## 🔧 Configuration

### Update ConfigMap

```bash
kubectl edit configmap auto-grand-premium-outlet-config -n auto-grand-premium-outlet
```

### Update Secrets

```bash
kubectl edit secret auto-grand-premium-outlet-secrets -n auto-grand-premium-outlet
```

### Scale Application

```bash
kubectl scale deployment auto-grand-premium-outlet --replicas=3 -n auto-grand-premium-outlet
```

## 🗑️ Remove

```bash
kubectl delete -f k8s/
```

Or remove specific resources:

```bash
kubectl delete namespace auto-grand-premium-outlet
```

## 📝 Notes

- The **initContainer** runs the migrations before starting the application
- PostgreSQL uses a **PersistentVolumeClaim** for persistence
- The application is configured with **2 replicas** by default
- The **NodePort** exposes the application on port 30080
- The **Ingress** is optional and requires an Ingress Controller (e.g. NGINX)
