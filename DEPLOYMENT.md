# Deployment & Pipeline

The GitLab pipeline builds the frontend image, pushes it to ECR, and deploys it to EC2 via SSM (no SSH).

## Pipeline flow
- **build**: uses Docker-in-Docker to build from the repo-root `Dockerfile`, tags with `CI_COMMIT_SHORT_SHA` (and `latest` on `main`), logs into ECR via OIDC, and pushes.
- **deploy**: on `main` (auto) or manually from `client-dashboard-frontend`, sends an SSM command to the target EC2 to install Docker if needed, pull the commit tag, replace the `c-d-f_container`, and show status/logs.

## Required GitLab CI/CD variables
- `AWS_ROLE_ARN` - role to assume via OIDC (GitLab provides the JWT token).
- `AWS_REGION` - target region (defaults to `ap-south-1` in the pipeline).
- `AWS_ACCOUNT_ID` - AWS account ID (defaults to `496488676775`).
- `ECR_REPO` - ECR repo name (defaults to `client-dashboard-frontend-ecr`).
- `EC2_INSTANCE_ID` - deployment target (defaults to `i-0ea86ca7ffa1654aa`).

## Accessing the app
- App listens on the EC2 host at `http://<EC2_PUBLIC_IP>:8080` (host port 8080 maps to container port 80).

## Rollback
- Re-run the deploy pipeline job pointing to an older image tag (previous `CI_COMMIT_SHORT_SHA`) already in ECR; it will pull and restart the container with that tag.

## Checking on EC2 via SSM
- Use SSM Run Command or Session Manager to run:
  - `docker ps`
  - `docker logs --tail 100 c-d-f_container`
