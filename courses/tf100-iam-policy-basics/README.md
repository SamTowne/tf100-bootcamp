# TF100: IAM Policy Basics

Learn how identity policies and role trust policies express AWS permissions.
This course focuses on least-privilege identity policies, the role trust
separation, and policy JSON written with `jsonencode`.

## Course outcome

By the end of this course, learners can create a least-privilege S3 identity
policy, attach it to an IAM role, explain the role trust document, inspect both
policies with mocked Terraform tests, and keep every API call on localhost.

## Intended learner

- Comfortable with a POSIX shell and basic Git
- Has completed TF100 Terraform basics or understands resource references and
  Terraform plans
- Is learning IAM policy structure, not administering a real AWS account

## Course learning threads

- **Git:** keep policy and role definitions reviewable.
- **Toolchain boundaries:** Terraform creates local IAM-shaped resources;
  policy JSON is data in configuration; Floci emulates IAM locally.
- **Least privilege:** grant only the bucket operations and object resources
  needed by the example.
- **Identity versus trust:** an identity policy grants permissions to a role;
  a trust policy decides which principal may assume it.
- **Validation and safety:** no test contacts AWS; mock-provider tests inspect
  decoded JSON and attachments.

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
export AWS_EC2_METADATA_DISABLED=true
```

These values are dummy. The provider is hard-coded to
`http://localhost:4566`.

### 3. Start Floci and verify the endpoint

```sh
docker compose up -d --wait
docker compose ps
aws iam list-policies --scope Local --endpoint-url "$AWS_ENDPOINT_URL"
```

Confirm that Floci is healthy and IAM responds locally. Stop before the
readiness check if Docker reports unhealthy.

### 4. Readiness without provisioning

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed only when initialization, validation, tests, and the plan succeed.
Do not run `terraform apply`.

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Least-privilege identity and role trust](labs/01-identity-policy.md) | Identity grants versus role trust | Policy JSON, attachment, and trust JSON pass mocked tests |

## Environment and safety

- Environment: loopback-bound Floci emulator
- Credentials: dummy `test` values only
- Fixed endpoint: `http://localhost:4566`
- Real AWS safety: never remove the dummy credentials or add an AWS profile
- Cleanup: remove local `.tfvars` and Terraform working data; never commit state

## Completion

Complete the lab, explain the difference between an identity policy and a trust
policy, identify the least-privilege resource scopes, and leave no real AWS
resources behind.
