# TF100 FinOps: Bedrock Application Inference Profiles

Create a tagged Amazon Bedrock application inference profile with Terraform so
model usage can be attributed to a team, then invoke the model through the
profile using Floci. No AWS account or real model spend is used.

## Course outcome

Copy a system-defined inference profile into a team-owned application inference
profile with cost-allocation tags, list it, invoke through its ARN, and destroy it.

## Intended learner

- Comfortable with POSIX shell basics and basic Git
- Has completed an introductory Terraform course
- Wants to learn how generative-AI spend is attributed to teams

## Course learning threads

- **Git:** keep the lab branch and Terraform source reviewable.
- **Attribution:** on-demand Bedrock usage is billed per model; an application
  inference profile carries tags, so usage and cost group by team or app.
- **Source profile:** a profile is created by copying a system-defined
  inference profile or foundation model.
- **Invocation:** callers pass the application profile ARN as the model ID.
- **Safety:** all provider calls use dummy credentials and the loopback Floci endpoint.

## Service-support notes

Floci provides system-defined profiles such as `us.amazon.nova-lite-v1:0`,
supports creating application profiles, and answers `Converse` with a stub
response. It does not produce real model output or billing data. This course
uses the Terraform AWS provider's `aws_bedrock_inference_profile` resource.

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
aws bedrock list-inference-profiles --type-equals SYSTEM_DEFINED \
  --query 'inferenceProfileSummaries[].inferenceProfileId'
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed when all commands succeed and the list includes
`us.amazon.nova-lite-v1:0`. The plan should add one profile. **Do not run
`terraform apply` yet.**

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Attribute model usage with an inference profile](labs/01-inference-profile.md) | Application profiles, tags, invocation by ARN | The profile is listed with its tags, invoked, and destroyed |

## Completion

Complete the lab, show the tags on the profile, invoke the model through the
profile ARN, explain how this enables per-team cost reporting, and destroy it.
