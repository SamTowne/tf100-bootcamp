# Lab 1: Enforce a Tag Standard with a Module

## Outcome

Use a local `tags` module to apply a validated cost-allocation tag set to an
S3 bucket, audit it by tag, and destroy it.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the repository root and keep Floci running.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Use a lab branch | Work is isolated |
| Terraform lifecycle | Test, plan, apply, destroy | One bucket is reconciled |
| AWS CLI | Read bucket tags and query by tag | Live tags match module output |
| Docker, Compose, and Floci | Start and stop the emulator | Floci is stopped after cleanup |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Tag standard | Review `modules/tags` | Five required keys are always present |
| Precedence | `merge(var.extra_tags, local.standard_tags)` | Extra tags cannot override the standard |
| Validation | Break `cost_center` on purpose | Plan fails before anything is created |
| Tag audit | Resource Groups Tagging API | Bucket is found by `CostCenter` |

## Exercise 1: Review the module

```sh
git switch -c lab/finops-tags
terraform -chdir=terraform init
cat terraform/modules/tags/variables.tf terraform/modules/tags/main.tf terraform/modules/tags/outputs.tf terraform/main.tf
```

Why does `merge` list `extra_tags` first and `standard_tags` second?

## Exercise 2: Test and apply

```sh
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Type `yes` to approve. Read the resulting tags:

```sh
terraform -chdir=terraform output tags
aws s3api get-bucket-tagging --bucket tf100-finops-tags
```

## Exercise 3: Audit by tag

```sh
aws resourcegroupstaggingapi get-resources \
  --tag-filters Key=CostCenter,Values=PL-1234 \
  --query 'ResourceTagMappingList[].ResourceARN'
```

The bucket should be listed. Cost allocation reports group spend the same way:
a resource without the tag cannot be attributed.

## Exercise 4: Reject a bad value

Set `cost_center = "1234"` in `terraform/terraform.tfvars` and run:

```sh
terraform -chdir=terraform plan
```

The plan fails with the module's validation message. Restore `PL-1234`.

## Exercise 5: Clean up

```sh
terraform -chdir=terraform destroy
docker compose down
```

## Validate

`get-bucket-tagging` shows `Application`, `CostCenter`, `Environment`,
`ManagedBy`, `Owner`, and `Course`. The tag query returns the bucket. After
destroy, the tag query returns nothing for the bucket.

## Reflection

- Which tags would your finance team need to see on every resource?
- What is lost when each team invents its own tag keys?
- Why validate tag values in the module instead of in a report afterward?
