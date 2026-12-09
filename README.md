hh# devops-a3-app

PHP + MySQL login application (from the course repo) used for:

- **Assignment 3** – Jenkins pipeline on AWS EC2: GitHub webhook → deploy with Docker Compose → Selenium tests (headless Chrome) in Docker → results emailed to the commit author. See `Jenkinsfile`, `docker-compose.yml`, and the tests repo [devops-a3-tests](https://github.com/AhmadRahman007/devops-a3-tests).
- **Lab Assignment 6** – deployment on a two-node k3s cluster. See `k8s/`.

| File | Purpose |
|---|---|
| `Dockerfile` | Web server image (php:8.3.1-apache + mysqli + app code) |
| `db/Dockerfile` | Database image (mysql:8.2.0 + schema in `db/theusers.sql`) |
| `docker-compose.yml` | Containerized deployment used by Jenkins |
| `Jenkinsfile` | CI/CD pipeline |
| `k8s/` | Kubernetes manifests for k3s |
