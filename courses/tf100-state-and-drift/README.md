# TF100: Terraform State and Drift

Learn what Terraform state records, how to compare that record with a live
resource, and how Terraform detects and corrects out-of-band changes. The lab
uses an S3 bucket in Floci, so it does not need an AWS account or create cloud
resources.

## Course outcome

Provision a tagged S3 bucket, inspect its Terraform state, change a tag outside
Terraform, identify drift with a plan, and restore the declared configuration.

## Intended learner

- Technically comfortable with a POSIX shell and basic Git
- Has completed `tf100-static-site` or knows Terraform's basic workflow
- Understands the purpose of Terraform configuration and a plan

## Course learning threads

- **Git:** keep configuration changes reviewable and ignore local state.
- **Toolchain boundaries:** Terraform manages the bucket; AWS CLI changes and
  inspects the live bucket; Floci emulates the S3 API.
- **Terraform lifecycle:** initialize, plan, apply, inspect, and destroy.
- **State management:** distinguish Terraform's last saved state from the
  current remote resource.
- **Validation and safety:** observe drift before choosing to reconcile it;
  keep all changes in the local emulator.

## Baseline: Prepare for the course

Complete this section before the lab. Host-specific installation steps and
troubleshooting are in [SETUP.md](SETUP.md).

### Requirements

- POSIX-compatible terminal: macOS Terminal, Linux shell, or Ubuntu in WSL 2
- Git
- Terraform 1.7 or later
- AWS CLI version 2
- Docker with Docker Compose plugin 2.1 or later
- Internet access to download the AWS provider and Floci image

No AWS account, AWS profile, or real AWS credentials are needed. Floci is bound
to `127.0.0.1:4566` on the learner's computer.

### 1. Install and verify the tools

Install the required tools using the instructions in [SETUP.md](SETUP.md), then
verify that they are available:

```sh
git --version
terraform version
aws --version
docker --version
docker compose version
docker info --format 'Docker Engine {{.ServerVersion}} is running'
```

Use Terraform 1.7 or later and AWS CLI v2. Docker must be running, and the
Compose plugin must be 2.1 or later.

### 2. Clone the course repository

Use the repository URL supplied by the instructor:

```sh
git clone <starter-repository-url>
cd <starter-repository-directory>
git status --short --branch
```

Run all remaining commands from the repository root.

### 3. Start Floci and configure the AWS CLI

```sh
docker compose up -d --wait
docker compose ps
```

Confirm the `floci` service is healthy. In the same terminal, set dummy
credentials and the local endpoint:

```sh
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

These are emulator-only placeholder credentials, not AWS credentials. The
Terraform provider is also hard-coded to Floci and uses dummy credentials.

### 4. Validate readiness without provisioning

Confirm the emulator starts empty:

```sh
aws s3api list-buckets --endpoint-url "$AWS_ENDPOINT_URL"
```

Create local variables if needed, initialize Terraform, run the unit tests, and
create a plan:

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed when Floci is healthy, the AWS CLI can list buckets, and all Terraform
commands succeed. The unit tests use a mocked provider. The plan should show
one bucket to add; **do not run `terraform apply` yet**.

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. State and drift on S3](labs/01-state-and-drift.md) | Compare Terraform state, live S3 tags, and desired configuration | Drift is observed, corrected, and destroyed |

## Completion

Complete the lab, explain what state records, show how a plan surfaces drift,
restore the desired tag, and destroy the bucket.
