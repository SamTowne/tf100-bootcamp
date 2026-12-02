# Lab 1: DynamoDB Table and Items

## Outcome

Provision a simple DynamoDB table with Terraform, write and retrieve an item by
its partition key with the AWS CLI, inspect Terraform state, and clean up.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Terraform lifecycle | Plan, apply, inspect, and destroy a table | Terraform output and state identify the table |
| Tool boundaries | Terraform provisions the table; AWS CLI operates on items | CLI `get-item` returns the item |
| Docker, Compose, and Floci | Start and stop the loopback emulator with Compose | Floci is healthy before the lab and stopped after cleanup |
| Safety | Use Floci and dummy credentials only | Every AWS CLI request specifies the local endpoint |

### New concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Partition key | Create a table keyed by string attribute `pk` | The table schema and item key use `pk` |
| Item operations | Put, get, and delete one item | `get-item` returns the exact attributes; a later read is empty |
| Terraform state scope | Inspect state after table creation | Table appears in state; CLI-created row does not |

## Before you begin

- **Starting state:** complete the README baseline; Floci is running and dummy
  AWS CLI environment variables are set.
- **Files or tools:** Terraform 1.7+, AWS CLI v2, Docker Compose, and this
  course's `terraform/` directory.
- **Safety:** use only `http://localhost:4566` and the dummy `test` credentials.
  This lab does not use a real AWS account.

## Steps

### 1. Initialize and review the plan

Why: initialization installs the locked AWS provider; planning confirms the
resource change before it is applied.

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Expected result: the tests pass and the plan shows one DynamoDB table to add.

### 2. Create and inspect the table

Why: Terraform manages the table's schema, billing mode, and tags.

```sh
terraform -chdir=terraform apply
terraform -chdir=terraform output
aws dynamodb describe-table \
  --table-name tf100-foundations \
  --endpoint-url "$AWS_ENDPOINT_URL"
```

Type `yes` at Terraform's confirmation prompt. Expected result: Terraform
reports one resource added; `describe-table` shows an `ACTIVE` table with
partition key `pk` of type `S`.

### 3. Put and read an item

Why: a DynamoDB item must include the table's partition key. CLI changes here
create row data, not a separately managed Terraform resource.

```sh
aws dynamodb put-item \
  --table-name tf100-foundations \
  --item '{"pk":{"S":"learner-001"},"name":{"S":"Ada"},"track":{"S":"foundations"}}' \
  --endpoint-url "$AWS_ENDPOINT_URL"

aws dynamodb get-item \
  --table-name tf100-foundations \
  --key '{"pk":{"S":"learner-001"}}' \
  --consistent-read \
  --endpoint-url "$AWS_ENDPOINT_URL"
```

Expected result: `get-item` returns `pk` equal to `learner-001`, `name` equal
to `Ada`, and `track` equal to `foundations`. The key must be supplied using
the DynamoDB typed-attribute JSON shape.

### 4. Compare the item with Terraform state

Why: Terraform state records managed infrastructure, not arbitrary item data
written separately through the AWS API.

```sh
terraform -chdir=terraform state list
terraform -chdir=terraform state show aws_dynamodb_table.items
```

Expected result: state lists `aws_dynamodb_table.items` and its table schema.
It does not contain the `learner-001` row or the `Ada` value.

### 5. Delete the item and verify deletion

Why: deleting the row separately demonstrates that item lifecycle is distinct
from table lifecycle.

```sh
aws dynamodb delete-item \
  --table-name tf100-foundations \
  --key '{"pk":{"S":"learner-001"}}' \
  --return-values ALL_OLD \
  --endpoint-url "$AWS_ENDPOINT_URL"

aws dynamodb get-item \
  --table-name tf100-foundations \
  --key '{"pk":{"S":"learner-001"}}' \
  --endpoint-url "$AWS_ENDPOINT_URL"
```

Expected result: delete returns the removed item in `Attributes`; the following
read has no `Item` property.

## Validate

The table was created with the declared key schema, the item was retrieved by
its key, and `state list` showed the table resource without its CLI-written
item. The item deletion read returned no result.

## Reflect

- Why can the `get-item` and `delete-item` commands not identify this item
  without `pk`?
- What state or plan behavior would you expect if an item were managed as a
  Terraform resource instead of written directly with the CLI?

## Clean up

After confirming the sample item is gone, destroy the table:

```sh
terraform -chdir=terraform destroy
aws dynamodb list-tables --endpoint-url "$AWS_ENDPOINT_URL"
docker compose down
```

Confirm Terraform reports one resource destroyed. `list-tables` should no
longer include `tf100-foundations`. If cleanup is interrupted, rerun the CLI
delete command for `learner-001`, then rerun `terraform destroy`. Local
Terraform state remains ignored by Git; remove it only after successful
destroy if you want to reset the exercise.
