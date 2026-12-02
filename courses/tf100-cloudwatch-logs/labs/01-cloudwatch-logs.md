# Lab 1: Create and Read CloudWatch Log Events

## Outcome

Provision one log group and one log stream, set seven-day retention, write
events explicitly with the AWS CLI, read and filter them, and destroy the log
resources.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the repository root and keep Floci running.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Work on an isolated lab branch | Work is visible in the worktree |
| Terraform lifecycle | Apply and destroy the group and stream | Floci contains only local resources |
| AWS CLI | Put and get log events | CLI output contains learner messages |
| Docker, Compose, and Floci | Start and stop the loopback emulator with Compose | Floci is healthy before the lab and stopped after cleanup |
| Tool boundaries | Terraform configures resources; CLI writes data | State and event data are distinguished |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Log hierarchy | Create group and stream | One group contains one stream |
| Event ingestion | Supply timestamps and messages | `put-log-events` accepts both events |
| Log retrieval | Use get and filter operations | Matching ERROR event is returned |

## Before you begin

- Starting state: baseline readiness is complete and Floci is running.
- Files and tools: `terraform/`, AWS CLI v2, and Python 3 for event timestamps.
- Safety: Floci emulates Logs locally. Events are not sent to AWS and are
  not useful as durable production log storage.

## Exercise 1: Provision the log group and stream

Create a branch and initialize Terraform:

```sh
git switch -c lab/cloudwatch-logs
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Type `yes` to approve. The plan should add one log group and one log stream.
Confirm with the AWS CLI:

```sh
aws logs describe-log-groups \
  --log-group-name-prefix tf100-cloudwatch-logs
aws logs describe-log-streams \
  --log-group-name tf100-cloudwatch-logs
```

## Exercise 2: Write explicit events

Use two events with distinct messages:

```sh
NOW_MS=$(python3 -c 'import time; print(int(time.time()*1000))')
aws logs put-log-events \
  --log-group-name tf100-cloudwatch-logs \
  --log-stream-name learner-events \
  --log-events \
    timestamp="$NOW_MS",message="INFO course started" \
    timestamp="$NOW_MS",message="ERROR harmless training event"
```

AWS requires event timestamps to be in milliseconds and to follow the API's
sequence rules. Both messages are harmless demo text.

## Exercise 3: Read and filter events

Read every event from the stream:

```sh
aws logs get-log-events \
  --log-group-name tf100-cloudwatch-logs \
  --log-stream-name learner-events \
  --start-from-head
```

Filter the ERROR message:

```sh
aws logs filter-log-events \
  --log-group-name tf100-cloudwatch-logs \
  --log-stream-name-prefix learner-events \
  --filter-pattern "ERROR"
```

The filter result should include only the `ERROR harmless training event`
message. Floci documents these operations and their pagination behavior.

## Exercise 4: Verify Terraform state and clean up

Inspect state and destroy the resources:

```sh
terraform -chdir=terraform state list
terraform -chdir=terraform state show aws_cloudwatch_log_group.course
terraform -chdir=terraform destroy
```

Type `yes` after reviewing the plan. Confirm the group is gone:

```sh
aws logs describe-log-groups \
  --log-group-name-prefix tf100-cloudwatch-logs
```

The output list should be empty. Stop Floci:

```sh
docker compose down
```

## Validate

After apply, the `describe-log-groups` result should show
`tf100-cloudwatch-logs` and retention of seven days. After `put-log-events`,
`get-log-events` should show both messages and `filter-log-events` should show
the ERROR message only. After destroy, the group prefix should return no groups.

## Reflection

- What is Terraform's source of truth for the group and stream?
- Why are event messages written after Terraform apply instead of being resources
  in this configuration?
- Which parts of this exercise would be unsafe or inappropriate to run against
  a real AWS account with the same credentials?
