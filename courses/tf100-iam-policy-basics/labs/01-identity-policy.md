# Lab 1: Least-Privilege Identity and Role Trust

## Outcome

Separate an IAM role's permission policy from its trust policy, narrow an
identity policy to a bucket and its objects, and verify both JSON documents
with mocked Terraform tests.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the course repository root.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Keep policy changes reviewable | The course source stays under version control |
| Terraform lifecycle and state | Initialize, plan, apply, inspect state, and destroy | State records the role, policy, and attachment |
| Docker, Compose, and Floci | Start and stop the loopback emulator with Compose | Floci is healthy before the lab and stopped after cleanup |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Identity policy | Grant `ListBucket` and `GetObject` | The policy JSON has two narrow statements |
| Resource scope | Match bucket ARN and `bucket/*` ARN | List and object reads have different scopes |
| Role trust | Allow `lambda.amazonaws.com` to assume the role | Trust JSON uses `sts:AssumeRole` |
| Attachment | Attach the managed policy to the role | The attachment resource references both objects |
| Mocked validation | Run `terraform test` | Tests decode JSON and inspect the attachment |

## Exercise 1: Initialize and inspect

Create a lab branch and initialize Terraform:

```sh
git status --short --branch
git switch -c lab/iam-policy-basics
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
```

Open the Terraform console and inspect each policy:

```sh
terraform -chdir=terraform console
```

Enter these expressions separately:

```hcl
jsondecode(aws_iam_policy.s3_reader.policy)
jsondecode(aws_iam_role.s3_reader.assume_role_policy)
aws_iam_role_policy_attachment.s3_reader.role
```

Leave the console with `exit`.

## Exercise 2: Compare identity and trust

Read `terraform/main.tf`.

The identity policy grants `s3:ListBucket` on the bucket ARN and
`s3:GetObject` on `bucket/*`. It does not grant object writes, bucket writes,
IAM administration, or unrelated AWS services.

The role trust policy is separate. `Principal.Service` names
`lambda.amazonaws.com`, and `Action` is `sts:AssumeRole`. Trust does not by
itself grant S3 access; the attached identity policy supplies the permissions.

## Exercise 3: Reduce the scope further

In the identity policy, change `Action = "s3:GetObject"` to
`Action = "s3:*"`. Format and run the tests:

```sh
terraform -chdir=terraform fmt
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

The tests should fail because they require `s3:GetObject`, showing that broad
wildcards need an explicit review. Restore `s3:GetObject`, then format and
validate again:

```sh
terraform -chdir=terraform fmt
terraform -chdir=terraform test
```

## Exercise 4: Apply and inspect with IAM

Review the plan, then create the local bucket, role, policy, and attachment:

```sh
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Type `yes` after reviewing the plan. Confirm the role trust and attached
identity policy through Floci's IAM API:

```sh
ROLE_NAME=$(terraform -chdir=terraform output -raw role_name)
POLICY_ARN=$(terraform -chdir=terraform output -raw identity_policy_arn)
terraform -chdir=terraform state list
terraform -chdir=terraform state show aws_iam_role.s3_reader
aws iam get-role --role-name "$ROLE_NAME"
aws iam list-attached-role-policies --role-name "$ROLE_NAME"
VERSION_ID=$(aws iam get-policy \
  --policy-arn "$POLICY_ARN" \
  --query 'Policy.DefaultVersionId' \
  --output text)
aws iam get-policy-version \
  --policy-arn "$POLICY_ARN" \
  --version-id "$VERSION_ID"
```

The role response should contain the Lambda service trust document. The
attached managed policy should contain only `s3:ListBucket` on the bucket and
`s3:GetObject` on its objects.

## Exercise 5: Verify and clean up

Confirm that the environment has only dummy credentials, then destroy the
local resources:

```sh
env | grep '^AWS_' | sort
terraform -chdir=terraform destroy
```

Type `yes` after reviewing the destroy plan. Remove local course data and stop
Floci:

```sh
rm -f terraform/terraform.tfvars terraform/*.tfplan
rm -rf terraform/.terraform
docker compose down
git status --short --branch
```

Do not commit `.terraform`, state, plans, or `.tfvars`. Do not add an AWS
profile or real credentials.
