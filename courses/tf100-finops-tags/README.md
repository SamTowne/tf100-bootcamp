# TF100 FinOps: Cost-Allocation Tags Module

Build a small reusable Terraform tags module that enforces a cost-allocation
tag standard, apply it to an S3 bucket in Floci, and audit the result with the
AWS CLI. No AWS account or cloud resources are used.

## Course outcome

Create a `tags` module that produces a validated, consistent tag map, apply it
to a resource, query resources by tag, and explain why consistent tags are the
foundation of cost allocation.

## Intended learner

- Comfortable with POSIX shell basics and basic Git
- Has completed `tf100-module-reuse` or understands local Terraform modules
- Wants to learn how tagging supports FinOps reporting

## Course learning threads

- **Git:** keep the module and root configuration reviewable on a lab branch.
- **Tag standard:** `Application`, `CostCenter`, `Environment`, `ManagedBy`,
  and `Owner` are required; callers may add extra tags but cannot override them.
- **Validation:** module variable validation rejects malformed cost centers and
  unknown environments before any resource is planned.
- **Audit:** the Resource Groups Tagging API finds resources by tag, the same
  way cost-allocation reports group spend.
- **Safety:** all provider calls use dummy credentials and the loopback Floci endpoint.

## Module choice

This course teaches the pattern with a local module in
`terraform/modules/tags`, so it works offline from the registry and every line
is readable. The same interface (`application`, `environment`, `cost_center`,
`owner`, `extra_tags` in; `tags` out) is what registry tagging modules such as
the Cloud Posse `tags` module provide; adopting one later is a change to the
`source` line plus input names.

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

No AWS account, AWS profile, or real AWS credentials are needed. Floci binds only
to `127.0.0.1:4566`.

### 1. Install and verify the tools

```sh
git --version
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
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

These values are placeholders for Floci only.

### 3. Validate readiness without provisioning

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed when all commands succeed. The plan should add one bucket. **Do not run
`terraform apply` yet.**

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Enforce a tag standard with a module](labs/01-tags-module.md) | Module inputs, validation, tag precedence, tag-based audit | The bucket carries the standard tags and is found by cost center |

## Completion

Complete the lab, show that invalid input is rejected, find the bucket by its
`CostCenter` tag, and destroy it.
