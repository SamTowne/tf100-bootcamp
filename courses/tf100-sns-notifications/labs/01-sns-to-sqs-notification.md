# Lab 1: SNS to SQS Notification

## Outcome

Create an SNS topic and an SQS subscriber queue, publish a notification, verify
Floci delivers it to the queue, then delete the message and infrastructure.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Terraform lifecycle | Plan, apply, inspect, and destroy notification resources | Terraform state lists topic, queue, and subscription |
| Tool boundaries | Terraform provisions; AWS CLI publishes and receives | The CLI reads a message from the local queue |
| Docker, Compose, and Floci | Start and stop the loopback emulator with Compose | Floci is healthy before the lab and stopped after cleanup |
| Safe scope | Use Floci's loopback endpoint and dummy credentials | Every AWS CLI request specifies `localhost:4566` |

### New concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Publish/subscribe | Connect an SQS queue to an SNS topic | Terraform state includes an SQS subscription |
| Fan-out delivery | Publish a message and receive it from the queue | Received SNS envelope's `Message` field matches the published text |
| Message lifecycle | Delete the received message using its receipt handle | The queue can be destroyed cleanly |

## Before you begin

- **Starting state:** complete the README baseline; Floci is running and dummy
  AWS CLI environment variables are set.
- **Files or tools:** Terraform 1.7+, AWS CLI v2, Docker Compose, and this
  course's `terraform/` directory.
- **Safety:** use only `http://localhost:4566` and the dummy `test` credentials.
  This lab does not use a real AWS account.

## Steps

### 1. Initialize and review the plan

Why: inspect the infrastructure changes before creating the SNS and SQS
resources.

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Expected result: mocked tests pass and the plan shows an SNS topic, an SQS
queue, and an SNS topic subscription to that queue.

### 2. Create and inspect the notification path

Why: the subscription connects the publisher (topic) with the receiver
(queue).

```sh
terraform -chdir=terraform apply
terraform -chdir=terraform output
terraform -chdir=terraform state list
```

Type `yes` at Terraform's confirmation prompt. Expected result: Terraform
creates three resources. State lists `aws_sns_topic.notifications`,
`aws_sqs_queue.inbox`, and `aws_sns_topic_subscription.inbox`.

### 3. Publish one message

Why: SNS accepts a single publish operation and fans the notification out to
its SQS subscriber.

```sh
TOPIC_ARN=$(terraform -chdir=terraform output -raw topic_arn)
aws sns publish \
  --topic-arn "$TOPIC_ARN" \
  --message 'Hello from TF100 SNS!' \
  --endpoint-url "$AWS_ENDPOINT_URL"
```

Expected result: AWS CLI returns a non-empty `MessageId`.

### 4. Receive and inspect delivery

Why: SQS is a durable subscriber interface that allows a learner to inspect
the delivered notification without configuring an external email or HTTP
endpoint.

```sh
QUEUE_URL=$(terraform -chdir=terraform output -raw queue_url)
aws sqs receive-message \
  --queue-url "$QUEUE_URL" \
  --max-number-of-messages 1 \
  --wait-time-seconds 1 \
  --endpoint-url "$AWS_ENDPOINT_URL"
```

Expected result: output includes one message. Its `Body` is an SNS
`Notification` JSON envelope (including fields such as `Type`, `MessageId`,
`TopicArn`, `Message`, and `Timestamp`), and the `Message` field is exactly
`Hello from TF100 SNS!`. Floci's SNS-to-SQS compatibility test verifies
delivery of the notification envelope; it is not just the raw text.

Copy the `ReceiptHandle` from the returned message into the shell variable:

```sh
RECEIPT_HANDLE='<paste the ReceiptHandle value here>'
```

Expected result: this variable contains the handle for the received message,
not the queue URL or message ID.

### 5. Acknowledge and remove the message

Why: receiving a message makes it temporarily invisible, but does not remove
it. Delete it using its receipt handle before destroying the queue.

```sh
aws sqs delete-message \
  --queue-url "$QUEUE_URL" \
  --receipt-handle "$RECEIPT_HANDLE" \
  --endpoint-url "$AWS_ENDPOINT_URL"
```

Expected result: the CLI succeeds without output, acknowledging removal of the
sample notification.

## Validate

Terraform's state has the topic, queue, and subscription. SNS `publish`
returned a message ID. SQS `receive-message` returned an envelope whose
`Message` field exactly equals `Hello from TF100 SNS!`, and the CLI successfully
deleted that message.

## Reflect

- What is the difference between SNS's topic ARN, the SQS queue ARN, and its
  queue URL?
- Why does receiving a message not itself delete it?
- How would a second queue subscribed to the topic change the delivery path?

## Clean up

Delete the received message first, then destroy Terraform-managed resources:

```sh
terraform -chdir=terraform destroy
aws sns list-topics --endpoint-url "$AWS_ENDPOINT_URL"
aws sqs list-queues --endpoint-url "$AWS_ENDPOINT_URL"
docker compose down
```

Confirm Terraform reports three resources destroyed and the course's topic and
queue no longer appear in the API lists. If the `RECEIPT_HANDLE` was lost,
receive the message again to obtain a current handle, delete it, and retry
destroy. Local Terraform state remains ignored by Git; remove it only after
successful destroy if you want to reset the exercise.
