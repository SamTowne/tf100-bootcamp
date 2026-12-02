# Lab 1: Resource-Based S3 Bucket Policies

## Outcome

Read a bucket policy's principal, action, resource, and local-source condition;
change one policy scope; and validate the result with mocked Terraform tests.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the course repository root.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Keep policy changes reviewable | The course source stays under version control |
| Terraform lifecycle and state | Initialize, plan, apply, inspect state, and destroy | State records the bucket and attached policy |
| AWS CLI | Inspect the policy through Floci's S3 API | `get-bucket-policy` returns the attached JSON |
| Docker, Compose, and Floci | Start and stop the loopback emulator with Compose | Floci is healthy before the lab and stopped after cleanup |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Resource-based policy | Attach JSON to `aws_s3_bucket_policy` | Policy belongs to the bucket |
| Principal | Inspect and explain `"*"`, with a loopback condition | The wildcard is not an internet-wide grant |
| Action | Read `s3:GetObject` | The statement grants object reads only |
| Resource scope | Inspect `${bucket}/*` | Bucket-level operations are not covered |
| Mocked validation | Run `terraform test` | Tests inspect `jsondecode` policy JSON |

## Exercise 1: Initialize and inspect

Create a lab branch and initialize Terraform:

```sh
git status --short --branch
git switch -c lab/s3-bucket-policy
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
```

Open the decoded policy in the Terraform console:

```sh
terraform -chdir=terraform console
```

At the console prompt, enter:

```hcl
jsondecode(aws_s3_bucket_policy.object_read.policy)
```

Leave the console with `exit`.

## Exercise 2: Explain each scope

Read `terraform/main.tf`. A bucket policy is resource-based: it is attached to
the bucket and can grant access to a request. In this policy:

- `Principal = "*"` names all identities as candidates, not an automatic grant
  for every network.
- `Action = "s3:GetObject"` allows only object retrieval.
- `Resource = "arn:aws:s3:::<bucket>/*"` covers objects below the bucket, not
  bucket-level operations.
- `IpAddress.aws:SourceIp = "127.0.0.1/32"` explicitly keeps the policy exercise
  in the loopback boundary.

The wildcard principal is therefore not evidence that this configuration is
safe for public AWS use. Do not remove the source condition or use real
credentials.

## Exercise 3: Change the action scope

In `terraform/main.tf`, change `Action = "s3:GetObject"` to
`Action = "s3:PutObject"`, then format and test:

```sh
terraform -chdir=terraform fmt
terraform -chdir=terraform test
```

The mocked test should fail because it still expects `s3:GetObject`. Restore
the original read-only action, format, and run the test again:

```sh
terraform -chdir=terraform fmt
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

## Exercise 4: Apply and inspect the policy

Review the local plan, then create the bucket and attach its policy:

```sh
terraform -chdir=terraform apply
```

Type `yes` after reviewing the plan. Inspect the policy stored by Floci:

```sh
terraform -chdir=terraform state list
terraform -chdir=terraform state show aws_s3_bucket_policy.object_read
aws s3api get-bucket-policy \
  --bucket tf100-s3-bucket-policy \
  --endpoint-url "$AWS_ENDPOINT_URL"
```

The returned JSON should include the wildcard principal, the `s3:GetObject`
action, the object ARN scope, and the `127.0.0.1/32` source condition. This
exercise inspects the attached policy; it does not use a local object request
to prove authorization because Floci may see the Docker-forwarded source
address rather than `127.0.0.1`.

The wildcard principal is intentionally paired with a narrow source condition
for policy-reading practice. It is not a production policy and must never be
copied to a real AWS account.

## Exercise 5: Clean up

Destroy the local bucket and policy:

```sh
terraform -chdir=terraform destroy
```

Type `yes` after reviewing the destroy plan. Confirm Terraform reports all
managed resources destroyed. Check that the environment still has only dummy
credentials:

```sh
env | grep '^AWS_' | sort
```

Stop Floci and remove local course data:

```sh
rm -f terraform/terraform.tfvars terraform/*.tfplan
rm -rf terraform/.terraform
docker compose down
git status --short --branch
```

Do not commit `.terraform`, state, plans, or `.tfvars`.
