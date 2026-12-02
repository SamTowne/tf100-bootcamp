# TF100: Static Site with Terraform

For the December 2026 initial cohort, start with the
[pilot guide](PILOT.md). It includes the live walkthrough details, Docker
daemon requirement, and pilot boundaries.

Use Terraform to create an S3 bucket in Floci, a local AWS emulator, then use
the AWS CLI to upload the files in `website/`. No AWS account or cloud
resources are used.

## Course outcome

Provision, deploy, verify, and tear down a static website using Terraform,
Floci, and the AWS CLI without creating real AWS resources.

## Intended learner

- Technically comfortable with a POSIX shell and basic Git
- Interested in moving from IT support toward infrastructure or platform engineering
- New to Terraform and AWS-style infrastructure workflows

## Course learning threads

- **Toolchain boundaries:** Git tracks source; Docker runs Floci; Compose
  manages the local service; Terraform provisions infrastructure; AWS CLI
  uploads site content.
- **Infrastructure lifecycle:** initialize, format, validate, plan, apply,
  inspect, and destroy.
- **State management:** Terraform state maps configuration addresses to
  resources; it is local working data, not source code.
- **Validation and safety:** use a mock provider for tests and Floci for the
  end-to-end lab; do not point this course at a real AWS account.

## Baseline: Prepare for the lab

Complete this section before the exercises. Platform-specific installation
instructions and troubleshooting are in [SETUP.md](SETUP.md).

### Requirements

- POSIX-compatible terminal: macOS Terminal, Linux shell, or Ubuntu in WSL 2
- Git
- Terraform 1.7 or later
- AWS CLI version 2
- Docker with Docker Compose plugin 2.1 or later
- Internet access to download tools, the Terraform AWS provider, and Floci

No AWS account, AWS profile, or real AWS credentials are needed. Floci runs the
AWS-compatible S3 service locally in Docker, and its port is bound to this
computer only.

### 1. Install the tools

Install Git, Terraform, AWS CLI v2, Docker, and Docker Compose using the
instructions for your operating system in [SETUP.md](SETUP.md). Floci itself
does not need a separate installation; Docker Compose downloads its image from
the repository's `compose.yaml`.

### 2. Verify the toolchain

Run these commands in the terminal you will use for the lab:

```sh
git --version
terraform version
aws --version
docker --version
docker compose version
docker info --format 'Docker Engine {{.ServerVersion}} is running'
```

Confirm Terraform is 1.7 or later, the AWS CLI output starts with `aws-cli/2.`,
and Docker Compose is 2.1 or later. `docker info` must return the server
version without a daemon-connection error.

### 3. Clone the learner repository

Use the repository URL supplied by the instructor. Replace the placeholders:

```sh
git clone <starter-repository-url>
cd <starter-repository-directory>
git status --short --branch
```

Run the remaining commands from the repository root, where `compose.yaml`,
`terraform/`, and `website/` are located.

### 4. Start Floci and configure local AWS CLI values

Start the emulator and wait for its health check:

```sh
docker compose up -d --wait
docker compose ps
```

The `floci` service should show as running and healthy. In the same terminal,
set dummy credentials and the local endpoint:

```sh
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

These are placeholder values for Floci only. Do not replace them with AWS
credentials. The Terraform provider is also configured with dummy credentials
and a fixed `localhost:4566` S3 endpoint. Keep this terminal open for the lab.

### 5. Validate readiness

First confirm that the AWS CLI reaches Floci. On a fresh emulator, the bucket
list should be empty:

```sh
aws s3api list-buckets --endpoint-url "$AWS_ENDPOINT_URL"
```

Then create the local Terraform variables file if it is not already present,
initialize the provider, validate the configuration, and create a plan:

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

You are ready when Floci is healthy, `list-buckets` succeeds, and all Terraform
commands exit successfully. `terraform test` uses a mocked AWS provider and
does not create resources. The plan should show resources to add. **Do not run
`terraform apply` during readiness validation.** Planning does not create
resources; changes begin in exercise 2.

If a check fails, use the host-specific help in [SETUP.md](SETUP.md).

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Provision and deploy a static website](labs/01-static-site.md) | Terraform lifecycle, state, S3 website hosting, and AWS CLI deployment | The local site loads and all resources are destroyed |

## Completion

Complete the lab, verify the website, inspect Terraform state, and destroy the
bucket and its uploaded objects. Terraform manages the bucket and its
configuration; the AWS CLI manages website content.

Floci reference: https://github.com/floci-io/floci/blob/main/docs/getting-started/terraform.md
