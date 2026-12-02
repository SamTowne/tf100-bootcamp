# TF100 FinOps: Cost Anomaly Detection

Provision an AWS Cost Anomaly Detection monitor and alert subscription with
Terraform, delivered to an SNS topic, and inspect them with the AWS CLI using
Floci. No AWS account or real spend data is used.

## Course outcome

Create a per-service anomaly monitor, an immediate-alert subscription with a
dollar threshold, and an SNS topic; verify them through the CLI; destroy them.

## Intended learner

- Comfortable with POSIX shell basics and basic Git
- Has completed an introductory Terraform course
- Wants to learn how teams get alerted to unexpected cloud spend

## Course learning threads

- **Git:** keep the lab branch and Terraform source reviewable.
- **Monitor:** a `DIMENSIONAL` monitor on `SERVICE` watches each AWS service
  for spend that deviates from its own history.
- **Subscription:** a threshold on absolute anomaly impact (USD) decides which
  anomalies are worth an alert.
- **Delivery:** SNS subscribers require `IMMEDIATE` frequency; `DAILY` and
  `WEEKLY` summaries require `EMAIL` subscribers.
- **Safety:** all provider calls use dummy credentials and the loopback Floci endpoint.

## Service-support notes

Floci emulates Cost Explorer and SNS control-plane calls, so the monitor and
subscription can be created and read back. It does not generate anomalies or
spend data. On real AWS, the SNS topic also needs a policy allowing
`costalerts.amazonaws.com` to publish; that is out of scope here.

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
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed when all commands succeed. The plan should add a topic, a monitor, and
a subscription. **Do not run `terraform apply` yet.**

## Lab sequence

| Lab | Focus | Evidence |
| --- | --- | --- |
| [1. Monitor and alert on cost anomalies](labs/01-cost-anomaly.md) | Monitor, subscription, threshold, SNS delivery | CLI shows the monitor and subscription; all resources are destroyed |

## Completion

Complete the lab, explain what the threshold controls, read the monitor and
subscription back through the CLI, and destroy everything.
