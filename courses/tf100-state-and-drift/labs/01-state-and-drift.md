# Lab 1: Terraform State and Drift

## Outcome

Provision a tagged S3 bucket, inspect Terraform's state, make an out-of-band
change with the AWS CLI, identify the resulting drift, and restore the
configuration.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the course repository root and keep Floci running.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Inspect the worktree and create a course branch | The lab work is isolated on a branch |
| Terraform lifecycle | Plan, apply, inspect, and destroy infrastructure | Commands complete against Floci |
| AWS CLI | Inspect and modify the S3 bucket outside Terraform | `get-bucket-tagging` shows the live values |
| Tool boundaries | Compare configuration, state, and the live resource | The learner explains each tool's source of truth |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Terraform state | Use `state list` and `state show` | State records the managed bucket and its tags |
| Drift | Change one tag outside Terraform, then run `plan` | The plan shows the out-of-band change and proposed correction |
| Reconciliation | Apply the reviewed plan | The live S3 tags match the configuration again |

## Exercise 1: Initialize the learner workspace

Check the worktree and create a lab branch:

```sh
git status --short --branch
git switch -c lab/state-and-drift
terraform -chdir=terraform init
```

## Exercise 2: Create and inspect the managed bucket

The local bucket name is `tf100-state-drift`. Confirm
`terraform/terraform.tfvars` contains:

```hcl
bucket_name = "tf100-state-drift"
aws_region  = "us-east-1"
environment = "training"
```

Review the plan and apply the configuration:

```sh
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Type `yes` after reviewing the plan. Then inspect the Terraform state and the
live S3 tags:

```sh
terraform -chdir=terraform state list
terraform -chdir=terraform state show aws_s3_bucket.tracked
aws s3api get-bucket-tagging --bucket tf100-state-drift
```

The state file is Terraform's last saved record of managed resources. It is
local operational data, not source code: do not edit it manually or commit it.

## Exercise 3: Create drift outside Terraform

Change only the `Environment` tag using AWS CLI. `put-bucket-tagging` replaces
the tag set, so include all three tags:

```sh
aws s3api put-bucket-tagging \
  --bucket tf100-state-drift \
  --tagging '{"TagSet":[{"Key":"Course","Value":"tf100-state-and-drift"},{"Key":"Environment","Value":"manual-change"},{"Key":"ManagedBy","Value":"Terraform"}]}'
```

Verify the live value through the AWS CLI, then compare it with the last saved
Terraform state:

```sh
aws s3api get-bucket-tagging --bucket tf100-state-drift
terraform -chdir=terraform state show aws_s3_bucket.tracked
```

The CLI should show `manual-change`; the state snapshot still shows
`training`. Neither command changes the Terraform configuration.

## Exercise 4: Detect and reconcile drift

Run a plan. It refreshes the live bucket and shows an in-place tag update from
`manual-change` back to `training`:

```sh
terraform -chdir=terraform plan
```

Review the proposed update. The plan does not change the bucket.

Apply the reviewed correction:

```sh
terraform -chdir=terraform apply
```

Type `yes` after reviewing the plan. Confirm the live bucket and state now agree:

```sh
aws s3api get-bucket-tagging --bucket tf100-state-drift
terraform -chdir=terraform state show aws_s3_bucket.tracked
```

## Exercise 5: Tear down

Destroy the bucket after reviewing the plan:

```sh
terraform -chdir=terraform destroy
```

Type `yes` to confirm. The following command should fail because the bucket no
longer exists:

```sh
aws s3api head-bucket --bucket tf100-state-drift
```

Stop Floci when finished:

```sh
docker compose down
```

## Reflection

- What did the state show before and after the normal plan and apply?
- Why did `terraform plan` propose a change after the CLI changed the live tag?
- Which parts of this workflow are Terraform-specific, and which are general
  infrastructure-as-code practices?
