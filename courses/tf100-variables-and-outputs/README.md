# TF100: Terraform Variables and Outputs

Learn to make a Terraform configuration reusable with typed input variables,
validation rules, and named outputs. This course uses only a local S3 bucket in
Floci, so it requires no AWS account or real cloud resources.

## Course outcome

Change a lab configuration through input variables, apply it to a tagged S3
bucket, inspect root outputs, and tear down all local resources.

## Intended learner

- Technically comfortable with a POSIX shell and basic Git
- Has completed `tf100-static-site` or understands `init`, `plan`, `apply`, and `destroy`
- Ready to understand how callers provide data to Terraform and receive data back

## Course learning threads

- **Git:** track configuration and ignore local state and variable values.
- **Toolchain boundaries:** Terraform creates the bucket; AWS CLI inspects the
  live resource; Floci emulates S3.
- **Input design:** use typed variables, defaults, and validation to catch bad
  caller values early.
- **Outputs:** expose useful computed values through the root module.
- **Safety:** keep credentials, endpoints, and all cloud calls local to Floci.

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

Confirm the `floci` service is healthy. Set only emulator placeholder values:

```sh
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

These values are not AWS credentials. The Terraform provider is also hard-coded
to the Floci S3 endpoint at `http://localhost:4566`.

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

Proceed when the emulator starts empty, AWS CLI can list buckets, and all
Terraform commands succeed. `terraform test` uses `mock_provider "aws"` and does
not create resources. **Do not run `terraform apply` yet**.

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Parameterize and expose an S3 bucket](labs/01-variables-and-outputs.md) | Input variables, validation, and root-module outputs | The bucket and outputs reflect configured values, then are destroyed |

## Completion

Complete the lab, change a variable and inspect its effect, explain how
validation protects inputs, read both root outputs, and destroy the bucket.
