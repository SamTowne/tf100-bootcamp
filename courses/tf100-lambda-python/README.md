# TF100: Package and Invoke a Python Lambda

Package a small Python handler, provision it with Terraform in Floci, invoke it
with the AWS CLI, inspect the response, and remove the function.

## Course outcome

By the end of this course, learners can create a reproducible ZIP deployment
package, describe a minimal Lambda execution role, deploy a Python 3.12 function
with Terraform, invoke it locally, and clean it up.

## Intended learner

- Comfortable with POSIX shell basics and basic Git
- Has completed an introductory Terraform course
- Wants a small, local Lambda deployment and invocation exercise

## Course learning threads

- **Git:** package source and configuration together; keep generated state local.
- **Toolchain boundaries:** Python/ZIP packaging creates the artifact; Terraform
  provisions Lambda; AWS CLI invokes and inspects it; Docker runs the runtime.
- **Lifecycle:** package, initialize, plan, apply, invoke, verify, and destroy.
- **State or artifacts:** Terraform state records the function; the ZIP is the
  deployment artifact.
- **Validation and safety:** mocked tests cover configuration; Floci is a local
  emulator with dummy credentials and loopback-only access.

## Baseline: Prepare for the course

Complete this section before the lab. Host-specific installation steps and
troubleshooting are in [SETUP.md](SETUP.md).

### Requirements

- POSIX-compatible terminal: macOS Terminal, Linux shell, or Ubuntu in WSL 2
- Git, Python 3, Docker with Docker Compose plugin 2.1 or later
- Terraform 1.7 or later and AWS CLI version 2
- Internet access for the AWS provider, Floci image, and Lambda runtime image

No AWS account or real AWS credentials are needed. Floci binds only to
`127.0.0.1:4566`.

### 1. Install and verify the tools

```sh
git --version
python3 --version
terraform version
aws --version
docker --version
docker compose version
docker info --format 'Docker Engine {{.ServerVersion}} is running'
```

### 2. Clone the course repository

```sh
git clone <starter-repository-url>
cd <starter-repository-directory>
git status --short --branch
```

### 3. Start Floci and configure dummy credentials

From the repository root:

```sh
docker compose up -d --wait
docker compose ps
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
aws lambda list-functions
```

These values are emulator-only placeholders.

### 4. Package and validate without provisioning

```sh
python3 src/package_function.py
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed only when Docker can start Floci, `aws lambda list-functions` succeeds,
the ZIP exists, and the Terraform plan and mocked tests pass. The readiness plan
should show one IAM role and one Lambda function to add.

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Package and invoke Python Lambda](labs/01-python-lambda.md) | Build a local ZIP and deploy and invoke a harmless Python function | Invocation returns JSON and resources are destroyed |

## Environment and safety

This course runs locally. Its Lambda Compose configuration deliberately mounts
the Docker socket so Floci can launch runtime containers. Anyone able to control
that socket may control the Docker host; use it only on a trusted workstation,
inside the loopback Floci setup, and stop the service after the lab. Do not point
real credentials or production Docker contexts at this emulator.

## Completion

Learners complete the course when they reproduce the ZIP, provision and invoke
the function, explain the role/handler/runtime boundaries, and destroy both
Terraform resources.
