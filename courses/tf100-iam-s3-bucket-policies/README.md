# TF100: S3 Bucket Policies

Learn resource-based S3 authorization: how a bucket policy grants access, how
`Principal`, `Action`, and `Resource` set the policy scope, and why a local
emulator requires an explicit boundary around the exercise.

## Course outcome

By the end of this course, learners can read and change a resource-based S3
bucket policy, explain which requests it allows, verify the policy with
Terraform's built-in tests, and keep the configuration local to Floci.

## Intended learner

- Comfortable with a POSIX shell and basic Git
- Has completed the TF100 Terraform basics course or understands `plan`, state,
  and resource references
- Is learning AWS policy JSON, not preparing a public production bucket

## Course learning threads

- **Git:** keep course and policy changes reviewable.
- **Toolchain boundaries:** Terraform defines JSON and S3 resources; the AWS
  CLI is the live API client; Floci emulates AWS locally.
- **Policy scope:** a bucket policy attaches to a bucket, `Principal` names who
  is allowed, `Action` names operations, and `Resource` names covered objects.
- **Validation and safety:** mocked Terraform tests inspect the policy without
  creating resources or calling AWS. All endpoints remain local.

## Baseline: Prepare for the course

Complete this section before the lab. Host-specific installation steps are in
[SETUP.md](SETUP.md).

### Requirements

- POSIX-compatible terminal: macOS Terminal, Linux shell, or Ubuntu in WSL 2
- Git
- Terraform 1.7 or later
- AWS CLI version 2
- Docker with Docker Compose plugin 2.1 or later
- Internet access to download the AWS provider and Floci image

No AWS account, AWS profile, or real AWS credentials are needed.

### 1. Install and verify the tools

```sh
git --version
terraform version
aws --version
docker --version
docker compose version
docker info --format 'Docker Engine {{.ServerVersion}} is running'
```

Docker must be running. Terraform must be 1.7 or later and AWS CLI v2.

### 2. Configure the local environment

Run commands from the repository root. Set emulator-only placeholders:

```sh
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

The values are dummy credentials, never real AWS credentials. The provider is
hard-coded to `http://localhost:4566`.

### 3. Start Floci and verify the endpoint

```sh
docker compose up -d --wait
docker compose ps
aws s3api list-buckets --endpoint-url "$AWS_ENDPOINT_URL"
```

Confirm that Floci is healthy and the list is local. Stop before the readiness
check if Docker reports unhealthy.

### 4. Readiness without provisioning

Copy the example variables and initialize locally:

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed only when validation and tests pass and the plan is limited to local
configuration. Do not run `terraform apply`.

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Resource-based S3 bucket policies](labs/01-bucket-policy.md) | Principal, action, resource, and local-only scope | Policy JSON is inspected and mocked tests pass |

## Environment and safety

- Environment: loopback-bound Floci emulator
- Credentials: dummy `test` values only
- Local-only boundary: every provider endpoint is
  `http://localhost:4566`; do not point this lab at a real AWS account
- Cleanup: remove local `.tfvars` and Terraform working data; never commit state

## Completion

Complete the lab, explain why a bucket policy is attached to the bucket, identify
the object resource scope, describe the policy's local-source condition, and
destroy no real cloud resources.
