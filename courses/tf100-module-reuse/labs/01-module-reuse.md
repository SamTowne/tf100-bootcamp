# Lab 1: Terraform Module Reuse

## Outcome

Instantiate a small local `tagged_bucket` module, pass root variables into its
interface, and read module values through root-module outputs.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the course repository root and keep Floci running.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Use a lab branch and ignore local state | Module work is isolated |
| Terraform lifecycle | Initialize, test, plan, apply, and destroy | One module-managed bucket is reconciled |
| AWS CLI | Inspect the bucket tags created by the module | Live tags match module inputs |
| Docker, Compose, and Floci | Start and stop the loopback emulator with Compose | Floci is healthy before the lab and stopped after cleanup |
| Tool boundaries | The root owns caller inputs; the module owns the bucket | Resource construction is separated from reuse |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Module arguments | Pass `bucket_name`, `environment`, and `team` to `module "tagged_bucket"` | The child resource receives root values |
| Module resources | Inspect `module.tagged_bucket.aws_s3_bucket.this` in state | Terraform records the resource address under the module |
| Module outputs | Read `module_bucket_name` and `module_bucket_tags` | The root forwards the child module's values |

## Exercise 1: Initialize the learner workspace

Check the worktree and create a lab branch:

```sh
git status --short --branch
git switch -c lab/module-reuse
terraform -chdir=terraform init
```

## Exercise 2: Review the module contract

Read the module inputs and outputs before applying:

```sh
sed -n '1,240p' terraform/modules/tagged_bucket/variables.tf
sed -n '1,200p' terraform/modules/tagged_bucket/main.tf
sed -n '1,200p' terraform/modules/tagged_bucket/outputs.tf
sed -n '1,200p' terraform/main.tf
```

The module accepts one bucket name and tag inputs. It owns creation of
`aws_s3_bucket.this`. The root module supplies the caller values and forwards
two child outputs.

## Exercise 3: Configure, test, and plan

Confirm `terraform/terraform.tfvars` contains:

```hcl
bucket_name = "tf100-module-reuse"
aws_region  = "us-east-1"
environment = "training"
team        = "platform"
```

Create the file from the example if needed:

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Format, validate, and run the mocked tests:

```sh
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

The tests exercise both the module's child resource and the root module outputs
with `mock_provider "aws"`; they do not call Floci.

## Exercise 4: Apply and inspect the module

Apply after reviewing the plan:

```sh
terraform -chdir=terraform apply
```

Type `yes` after reviewing the plan. Inspect the module resource and state:

```sh
terraform -chdir=terraform state list
terraform -chdir=terraform state show 'module.tagged_bucket.aws_s3_bucket.this'
terraform -chdir=terraform output
terraform -chdir=terraform output -raw module_bucket_name
terraform -chdir=terraform output -json module_bucket_tags
```

`module_bucket_name` and `module_bucket_tags` are root outputs that forward
values from the child module. Confirm the live tags:

```sh
aws s3api get-bucket-tagging --bucket tf100-module-reuse
```

Change `team` or `environment` in `terraform.tfvars`, then review the plan:

```sh
terraform -chdir=terraform plan
```

The child bucket's tag set should change because the root passes the new caller
values into the module.

## Exercise 5: Tear down

Destroy the module-managed bucket after reviewing the plan:

```sh
terraform -chdir=terraform destroy
```

Type `yes` to confirm. Verify the bucket is gone:

```sh
aws s3api head-bucket --bucket tf100-module-reuse
```

This command is expected to fail after successful destruction. Stop Floci:

```sh
docker compose down
```

## Reflection

- Why does the root module not define `aws_s3_bucket` itself?
- Which values are module inputs, and which are module outputs?
- What could be reused safely across applications versus kept in the root module?
