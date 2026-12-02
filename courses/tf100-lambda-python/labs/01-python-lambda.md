# Lab 1: Package and Invoke a Python Lambda

## Outcome

Build a deterministic Python ZIP, provision a minimal Lambda function and IAM
execution role with Terraform, invoke the function with the AWS CLI, inspect the
JSON result, and destroy the resources.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the repository root and keep Floci running.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Keep a lab branch and package source under source control | ZIP and configuration changes are isolated |
| Terraform lifecycle | Plan, apply, inspect, invoke, and destroy | Function and role exist only in Floci |
| AWS CLI | Invoke the function and save its response | CLI writes `response.json` |
| Docker, Compose, and Floci | Start the loopback emulator and Lambda runtime network | Floci is healthy and runtime execution is local |
| Tool boundaries | Package locally; Terraform provisions; Docker executes | Learner explains each boundary |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Lambda deployment package | Run the deterministic ZIP packager | `dist/function.zip` contains `handler.py` |
| Execution role | Let Lambda assume a minimal IAM role | Terraform creates the role and function |
| Runtime container | Floci starts a Python 3.12 runtime container | Invocation succeeds after Docker image/startup |

## Before you begin

- Starting state: baseline readiness is complete and Docker/Floci are running.
- Files: `src/handler.py`, `src/package_function.py`, and `terraform/`.
- Safety: the function is harmless and no AWS account is used. Lambda container
  execution depends on Docker socket access; stop here if Docker is unavailable.

## Exercise 1: Package the handler reproducibly

Create a ZIP from the Python source without third-party packages:

```sh
git switch -c lab/python-lambda
python3 src/package_function.py
unzip -l dist/function.zip
python3 -c 'import hashlib, pathlib; print(hashlib.sha256(pathlib.Path("dist/function.zip").read_bytes()).hexdigest())'
python3 src/package_function.py
python3 -c 'import hashlib, pathlib; print(hashlib.sha256(pathlib.Path("dist/function.zip").read_bytes()).hexdigest())'
```

The SHA-256 should be identical on repeated runs. The script uses a fixed ZIP
timestamp and sorted source bytes, so the archive is reproducible. It contains
only `handler.py`.

## Exercise 2: Review and apply Terraform

Confirm `terraform/terraform.tfvars` contains:

```hcl
aws_region    = "us-east-1"
function_name = "tf100-lambda-python"
```

Initialize and review the configuration:

```sh
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Type `yes` to approve. The plan should add one IAM role and one Lambda function.

## Exercise 3: Inspect and invoke

List the function and invoke it:

```sh
aws lambda get-function --function-name tf100-lambda-python
aws lambda invoke \
  --function-name tf100-lambda-python \
  --cli-binary-format raw-in-base64-out \
  --payload '{"name":"Ada"}' \
  response.json
cat response.json
```

Expected JSON:

```json
{"statusCode": 200, "body": "{\"message\": \"Hello, Ada!\"}"}
```

The first invocation may wait for Docker to pull the Python 3.12 AWS runtime
image. Floci starts a real runtime container through the Docker socket mounted
in Compose. The runtime container calls Floci's Runtime API and is attached to
the Compose Lambda network automatically through the configured network value.

## Exercise 4: State and cleanup

Inspect the managed resources and remove them:

```sh
terraform -chdir=terraform state list
terraform -chdir=terraform state show aws_lambda_function.python
terraform -chdir=terraform destroy
```

Type `yes` to approve the destroy plan. Confirm the function is gone:

```sh
aws lambda get-function --function-name tf100-lambda-python
```

That read should report `ResourceNotFoundException`. Remove response evidence
if you do not need it:

```sh
rm -f response.json
docker compose down
```

## Reflection

- Why is packaging separate from Terraform provisioning?
- Why does the role grant the Lambda service permission to assume it rather than
  granting application permissions?
- What local-only security boundaries does Docker socket access change?

## Local Docker security

Mounting `/var/run/docker.sock` lets Floci create, start, stop, and remove
containers and, in general, drive Docker as a privileged Docker client. It grants
broad control of the Docker host, not merely access to port 4566. Use this course
only on a trusted local host, keep ports loopback-only, use dummy credentials,
do not expose the Docker socket or port 4566 to a LAN, and stop Floci when done.
Floci's own documentation notes that a socket accessible only to root may require
`FLOCI_RUN_AS_ROOT=true`; that setting increases privileges and should not be
enabled merely to bypass a local permission check on an untrusted machine.
