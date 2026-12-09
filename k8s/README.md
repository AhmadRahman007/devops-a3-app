# Lab Assignment 6 – Kubernetes manifests (k3s, 2 nodes)

Images (built from `../Dockerfile` and `../db/Dockerfile`):
- `ahmedrehman007/devops-webserver:v1` – php:8.3.1-apache + mysqli + app code
- `ahmedrehman007/devops-dbserver:v1` – mysql:8.2.0 + schema (`db/theusers.sql`)

Build & push:
```bash
docker login -u ahmedrehman007
docker build -t ahmedrehman007/devops-webserver:v1 .
docker build -t ahmedrehman007/devops-dbserver:v1 ./db
docker push ahmedrehman007/devops-webserver:v1
docker push ahmedrehman007/devops-dbserver:v1
```

Deploy (on the master):
```bash
kubectl apply -f k8s/
```
