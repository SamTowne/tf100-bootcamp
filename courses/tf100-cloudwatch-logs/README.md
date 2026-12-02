# TF100: CloudWatch Logs in Floci

Provision a small CloudWatch Logs resource set with Terraform and write, read,
and filter log events through the AWS CLI using Floci.

## Course outcome

By the end of this course, learners can provision a log group and stream, set a
short retention period, write explicit log events with AWS CLI, retrieve them,
and destroy the resources.

## Intended learner

- Comfortable with POSIX shell basics and basic Git
- Has completed an introductory Terraform course
- Wants to learn CloudWatch Logs resource and event boundaries

## Course learning threads

- **Git:** keep the course branch and Terraform source reviewable.
- **Toolchain boundaries:** Terraform creates the group/stream/policy; AWS CLI
  sends and reads events; Floci emulates CloudWatch Logs.
- **Lifecycle:** initialize, plan, apply, write, read, filter, and destroy.
- **State or artifacts:** Terraform state tracks the log resources; events are
  emulator data, not source-controlled state.
- **Validation and safety:** unit tests mock the AWS provider; no real AWS API
  is called and only local dummy credentials are used.

## Baseline: Prepare for the course

Complete this section before the lab. Host-specific installation steps and
troubleshooting are in [SETUP.md](SETUP.md).

### Requirements

- POSIX-compatible terminal: macOS Terminal, Linux shell, or Ubuntu in WSL 2
- Git
- Python 3 (used to generate millisecond timestamps)
- Terraform 1.7 or later
- AWS CLI version 2
- Docker with Docker Compose plugin 2.1 or later
- Internet access to download the AWS provider and Floci image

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

### 2. Clone and configure

```sh
git clone <starter-repository-url>
cd <starter-repository-directory>
git status --short --branch
docker compose up -d --wait
docker compose ps
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

These credentials are emulator-only placeholders.

### 3. Validate readiness without provisioning

```sh
aws logs describe-log-groups
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed when the AWS CLI reaches Floci and the Terraform plan shows one log group
and one log stream.

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Create and read log events](labs/01-cloudwatch-logs.md) | Provision logs and write/read/filter events | Matching events are observed and resources are destroyed |

## Service-support notes

Floci's official CloudWatch Logs docs support `CreateLogGroup`,
`CreateLogStream`, `PutLogEvents`, `GetLogEvents`, and `FilterLogEvents`. This
course uses only those operations plus Terraform `describe` refresh behavior.

## Completion

Learners complete the course when they create the group and stream, write at
least two events, read and filter them, explain retention/state boundaries, and
destroy both resources.
