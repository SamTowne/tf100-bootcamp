# Lab 1: Terraform Variables and Outputs

## Outcome

Use typed input variables to configure an S3 bucket, apply validation, and
consume named root-module outputs.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the course repository root and keep Floci running.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Work on an isolated branch and ignore local state | The lab changes stay separate from source |
| Terraform lifecycle | Initialize, plan, apply, inspect, and destroy | Commands complete against Floci |
| Terraform state | Inspect the managed bucket after apply | State lists the bucket and its current attributes |
| AWS CLI | Inspect the bucket created from caller values | `get-bucket-tagging` shows the live tags |
| Docker, Compose, and Floci | Start and stop the loopback emulator with Compose | Floci is healthy before the lab and stopped after cleanup |
| Safety | Keep all endpoints and credentials local | No real AWS account is contacted |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Input variables | Set bucket name, region, environment, and team in `terraform.tfvars` | Resource attributes reflect the values |
| Variable validation | Enter invalid values and see Terraform stop | A validation error identifies the bad input |
| Root outputs | Read `bucket_name`, `bucket_arn`, and `bucket_tags` | Each output represents an attribute or configured value |

## Exercise 1: Initialize the learner workspace

Check the worktree and create a lab branch:

```sh
git status --short --branch
git switch -c lab/variables-and-outputs
terraform -chdir=terraform init
```

## Exercise 2: Configure inputs

Confirm `terraform/terraform.tfvars` contains:

```hcl
bucket_name = "tf100-variables"
aws_region  = "us-east-1"
environment = "training"
team        = "platform"
```

Create it from the example if needed:

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Format, validate, and test the configuration:

```sh
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

The plan is evidence of input-to-resource wiring, but it does not create the
bucket.

## Exercise 3: Observe validation

Try one invalid bucket name. Plan-time validation should reject it before AWS:

```sh
terraform -chdir=terraform plan -var='bucket_name=Invalid_Name'
```

The command should fail with the `bucket_name` validation message. Restore the
valid value in `terraform.tfvars`; do not add this invalid override to source.
The tests also cover short, long, and malformed names.

## Exercise 4: Apply and inspect outputs

Apply after reviewing the valid plan:

```sh
terraform -chdir=terraform apply
```

Type `yes` after reviewing the plan. Read the root outputs:

```sh
terraform -chdir=terraform output
terraform -chdir=terraform output -raw bucket_name
terraform -chdir=terraform output -json bucket_tags
```

`bucket_name` and `bucket_tags` come from the input design and resource.
`bucket_arn` comes from the created resource. Confirm the live tags:

```sh
terraform -chdir=terraform state list
terraform -chdir=terraform state show aws_s3_bucket.lab
aws s3api get-bucket-tagging --bucket tf100-variables
```

Change a caller input and observe a plan. For example, replace `training` with
`sandbox` in `terraform.tfvars`, then:

```sh
terraform -chdir=terraform plan
```

The plan should show an in-place tag update for `Environment`. Restore
`training` unless you intentionally want to keep the sandbox value for another
exercise.

## Exercise 5: Tear down

Destroy the bucket after reviewing the plan:

```sh
terraform -chdir=terraform destroy
```

Type `yes` to confirm. The following command should fail because the bucket no
longer exists:

```sh
aws s3api head-bucket --bucket tf100-variables
```

Stop Floci when finished:

```sh
docker compose down
```

## Reflection

- Which input should have a default, and which should require an explicit value?
- Where do validation rules run, and why are they different from a provider call?
- What is the difference between an input variable, a resource attribute, and an output?
