# TF100: Terraform Module Reuse

Reuse a small local Terraform module to create a consistently tagged S3 bucket.
The lab demonstrates module inputs, module resources, and root-module outputs
against Floci, with no AWS account or real cloud resources.

## Course outcome

Instantiate a local `tagged_bucket` module, supply caller values, inspect
module and root outputs, test the module, and destroy all local resources.

## Intended learner

- Technically comfortable with a POSIX shell and basic Git
- Has completed `tf100-variables-and-outputs` or understands variables and outputs
- Ready to organize repeated infrastructure behind a small module interface

## Course learning threads

- **Git:** track module and root configuration and ignore local state.
- **Module boundaries:** the module owns bucket construction; the root module
  supplies values and exposes selected results.
- **Reuse:** caller variables become module arguments, while module outputs
  become values available to the root.
- **Testing:** mock-provider tests exercise both the root module and module behavior.
- **Safety:** all provider calls use dummy credentials and the loopback Floci endpoint.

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

Install the tools using [SETUP.md](SETUP.md), then verify them:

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

### 3. Start Floci and configure dummy credentials

```sh
docker compose up -d --wait
docker compose ps
```

Set emulator-only placeholder credentials:

```sh
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

These values are not AWS credentials. The Terraform provider is hard-coded to
`http://localhost:4566` for S3.

### 4. Validate readiness without provisioning

```sh
aws s3api list-buckets --endpoint-url "$AWS_ENDPOINT_URL"
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed when Floci is healthy, AWS CLI can list buckets, and all Terraform
commands succeed. The plan should show the module to add one bucket. Unit tests
mock the AWS provider and do not provision resources. **Do not run
`terraform apply` yet**.

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Instantiate a local reusable module](labs/01-module-reuse.md) | Module inputs, resource encapsulation, module and root outputs | The reused module creates a tagged bucket and exposes a root result, then the bucket is destroyed |

## Completion

Complete the lab, explain the module's input/output contract, verify one bucket
created through the module, run its mocked tests, and destroy the bucket.
