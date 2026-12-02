# TF100: DynamoDB Foundations

Build a DynamoDB table locally with Terraform, then use the AWS CLI to put,
read, and delete an item. The course runs against Floci and requires no AWS
account or real AWS credentials.

## Course outcome

Create a simple table with a string partition key, understand how its key
schema shapes item operations, and distinguish Terraform's table state from
the data stored in the table.

## Intended learner

- Comfortable with a POSIX shell and basic Git
- Has completed `tf100-static-site` or understands Terraform's init/plan/apply
  workflow
- New to DynamoDB tables, keys, and item operations

## Course learning threads

- **Version control:** review Terraform configuration before changing it.
- **Toolchain boundaries:** Terraform manages the table; AWS CLI writes and
  reads items; Floci emulates the local DynamoDB API.
- **Lifecycle:** initialize, plan, apply, inspect, and destroy deliberately.
- **State and data:** Terraform state records the table resource; item data is
  not separately tracked by Terraform in this lab.
- **Validation and safety:** use only the fixed local endpoint and dummy
  credentials; verify each CLI result and remove the sample item.

## Baseline: Prepare for the course

Complete this section before the lab. Host-specific installation steps and
troubleshooting are in [SETUP.md](SETUP.md).

### Requirements

- POSIX-compatible terminal: macOS Terminal, Linux shell, or Ubuntu in WSL 2
- Git, Terraform 1.7 or later, AWS CLI version 2
- Docker with Docker Compose plugin 2.1 or later
- Internet access to download the AWS provider and Floci image

No AWS account, profile, or real credentials are needed. Floci is bound to
`127.0.0.1:4566` on the learner's computer. The AWS provider endpoint is fixed
to `http://localhost:4566`.

### 1. Install and verify tools

Follow [SETUP.md](SETUP.md), then run:

```sh
git --version
terraform version
aws --version
docker --version
docker compose version
docker info --format 'Docker Engine {{.ServerVersion}} is running'
```

Use Terraform 1.7 or later and AWS CLI v2. Docker must be running, with Compose
plugin 2.1 or later.

### 2. Get the course files

Use the repository URL supplied by the instructor:

```sh
git clone <starter-repository-url>
cd <starter-repository-directory>
git status --short --branch
```

Run the remaining commands from this course's root directory.

### 3. Start Floci and configure local AWS CLI values

```sh
docker compose up -d --wait
docker compose ps
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

These are emulator-only dummy values. Never substitute real AWS credentials.
Confirm the local DynamoDB API responds:

```sh
aws dynamodb list-tables --endpoint-url "$AWS_ENDPOINT_URL"
```

The command should return a JSON object with a `TableNames` list (empty on a
fresh emulator). Terraform also uses fixed dummy credentials and the same
endpoint.

### 4. Check Terraform readiness without provisioning

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed when initialization, validation, and mocked tests succeed. The plan
should propose one DynamoDB table. **Do not run `terraform apply` until the
lab.**

## Labs

| Lab | Focus | Evidence of completion |
| --- | --- | --- |
| [1. DynamoDB table and items](labs/01-dynamodb-table-and-items.md) | Create a keyed table, use CLI item operations, and inspect Terraform state | The expected item is read by its partition key, deleted, and the table is destroyed |

## Environment and safety

- **Environment:** local Floci emulator, not AWS.
- **Credentials:** dummy `test` values only; the AWS endpoint is fixed at
  `http://localhost:4566`.
- **Network boundary:** Compose binds the emulator to loopback only.
- **Docker access:** this course does not mount the Docker socket into Floci.
  Docker socket access grants Floci broad control over the host; do not add
  `/var/run/docker.sock` unless a separately reviewed course requirement
  explicitly needs it.
- **Cost and cleanup:** no AWS resources or cloud charges are created. Destroy
  the table and stop Floci after the lab.

## Completion

Complete the lab, explain why the partition key is required to retrieve or
delete the item, show that Terraform state tracks the table rather than the
sample item, and remove all resources.
