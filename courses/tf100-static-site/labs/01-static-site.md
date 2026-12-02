# Lab 1: Provision and Deploy a Static Website

## Outcome

Provision an S3 website bucket with Terraform, upload a static page using the
AWS CLI, verify it through Floci, and destroy all lab resources.

Complete the [course baseline](../README.md#baseline-prepare-for-the-lab) first.
Run commands in this lab from the course repository root.

## Key learning items

### Foundations reinforced

- **Git:** check the working tree and create a lab branch.
- **Terraform workflow:** use `init`, `plan`, `apply`, `state`, and `destroy`
  for the infrastructure lifecycle.
- **Terraform state:** inspect which resources Terraform tracks and their
  current attributes.
- **Tool boundaries:** compare Terraform's infrastructure changes with the
  AWS CLI's object upload.

### Lab-specific concepts

- Configure an S3 bucket for website hosting and object encryption.
- Understand why the website needs a public-read bucket policy, even though
  this lab runs locally in Floci.
- Use the Floci S3 website endpoint to verify the result.

## Exercise 1: Initialize the learner workspace

Check the repository status and create a working branch:

```sh
git status --short --branch
git switch -c lab/s3-static-site
terraform -chdir=terraform init
```

## Exercise 2: Create the S3 bucket

The default bucket is `bootcamp-site` inside Floci, so it does not need to be
globally unique. Confirm `terraform/terraform.tfvars` contains:

```hcl
bucket_name = "bootcamp-site"
aws_region  = "us-east-1"
```

You may change the name to another valid local bucket name. This file is
ignored by Git. Review the plan, then apply the Terraform configuration:

```sh
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Type `yes` after reviewing the plan. Terraform prints the local bucket name and
website endpoint after creation. The unit tests use a mocked provider and do
not create real AWS resources.

Inspect the Terraform-managed resources and one resource's attributes:

```sh
terraform -chdir=terraform state list
terraform -chdir=terraform state show aws_s3_bucket.website
```

Terraform state maps configuration addresses to managed resources. It is
operational data: do not edit it manually or commit it to Git.

## Exercise 3: Upload the website with AWS CLI

Synchronize the website files to Floci:

```sh
aws s3 sync website/ "s3://$(terraform -chdir=terraform output -raw bucket_name)/"
```

The AWS CLI uses the local endpoint configured in the course baseline.

## Exercise 4: Test the website

Get the local website endpoint:

```sh
terraform -chdir=terraform output -raw website_endpoint
```

Open the endpoint in a browser. Confirm the page loads and shows the lab welcome
message. Floci serves this website over HTTP on your local machine.

## Exercise 5: Tear down

Remove the website objects first, then destroy the Terraform-managed
infrastructure:

```sh
aws s3 rm "s3://$(terraform -chdir=terraform output -raw bucket_name)" --recursive
terraform -chdir=terraform destroy
```

Type `yes` after reviewing the resources to be removed. Confirm the bucket is
gone; `head-bucket` is expected to return an error after successful deletion:

```sh
aws s3api head-bucket --bucket bootcamp-site
```

Stop Floci when finished:

```sh
docker compose down
```
