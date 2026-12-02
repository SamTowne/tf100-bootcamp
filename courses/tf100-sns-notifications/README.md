# TF100: SNS Notifications

Use Terraform to connect an SNS topic to an SQS queue in Floci, then publish
and receive a notification with the AWS CLI. This local lab needs no AWS
account or real AWS credentials.

## Course outcome

Provision a topic, queue, and subscription; publish a message and confirm its
delivery through the queue; explain the SNS notification envelope and clean up
the delivered message and resources.

## Intended learner

- Comfortable with a POSIX shell and basic Git
- Has completed `tf100-static-site` or understands Terraform's init/plan/apply
  workflow
- Understands basic queue and publish/subscribe terminology

## Course learning threads

- **Version control:** review changes to the notification infrastructure.
- **Toolchain boundaries:** Terraform creates topic, queue, and subscription;
  AWS CLI publishes and receives; Floci emulates the SNS and SQS APIs.
- **Lifecycle:** plan before apply, observe delivery, and explicitly clean up.
- **State and messages:** Terraform state tracks infrastructure; the sample
  notification is transient queue data, not a Terraform resource.
- **Validation and safety:** connect only to the loopback Floci endpoint and
  use dummy credentials; inspect the received SNS envelope.

## Baseline: Prepare for the course

Complete this section before the lab. Host-specific installation steps and
troubleshooting are in [SETUP.md](SETUP.md).

### Requirements

- POSIX-compatible terminal: macOS Terminal, Linux shell, or Ubuntu in WSL 2
- Git, Terraform 1.7 or later, AWS CLI version 2
- Docker with Docker Compose plugin 2.1 or later
- Internet access to download the AWS provider and Floci image

No AWS account, profile, or real credentials are needed. Compose binds Floci to
`127.0.0.1:4566`; both Terraform and the AWS CLI use
`http://localhost:4566`.

### 1. Install and verify tools

Follow [SETUP.md](SETUP.md), then run:

```sh
git --version
terraform version
aws --version
docker --version
docker compose version
docker info --format 'Docker Engine {{.ServerVersion}} is running'
```

Use Terraform 1.7 or later and AWS CLI v2. Docker must be running, with Compose
plugin 2.1 or later.

### 2. Get the course files

Use the repository URL supplied by the instructor:

```sh
git clone <starter-repository-url>
cd <starter-repository-directory>
git status --short --branch
```

Run the remaining commands from this course's root directory.

### 3. Start Floci and configure local AWS CLI values

```sh
docker compose up -d --wait
docker compose ps
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

These are emulator-only dummy values. Never substitute real AWS credentials.
Check that both local APIs respond:

```sh
aws sns list-topics --endpoint-url "$AWS_ENDPOINT_URL"
aws sqs list-queues --endpoint-url "$AWS_ENDPOINT_URL"
```

Each command should return JSON; on a fresh emulator the `Topics` and
`QueueUrls` lists are empty. Terraform also uses the fixed endpoint and dummy
credentials.

### 4. Check Terraform readiness without provisioning

```sh
[ -f terraform/terraform.tfvars ] || cp terraform/terraform.tfvars.example terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
terraform -chdir=terraform plan
```

Proceed when initialization, validation, and mocked tests succeed. The plan
should propose one topic, one queue, and one subscription. **Do not run
`terraform apply` until the lab.**

## Labs

| Lab | Focus | Evidence of completion |
| --- | --- | --- |
| [1. SNS to SQS notification](labs/01-sns-to-sqs-notification.md) | Publish to a topic and receive the delivered notification from its subscribed queue | The SQS message envelope contains the exact sample message; the message is deleted and infrastructure destroyed |

## Floci API compatibility

This exercise uses the Floci-supported SNS actions `CreateTopic`,
`Subscribe`, and `Publish`, and SQS actions `CreateQueue`,
`GetQueueAttributes`, `ReceiveMessage`, and `DeleteMessage`. Floci's SNS
documentation explicitly describes SNS-to-SQS fan-out and the standard SQS
notification envelope. The
[SNS AWS CLI compatibility test](https://github.com/floci-io/floci/blob/main/compatibility-tests/sdk-test-awscli/test/sns.bats)
covers create, list, get attributes, publish, and delete-topic; the
[SQS AWS CLI compatibility test](https://github.com/floci-io/floci/blob/main/compatibility-tests/sdk-test-awscli/test/sqs.bats)
covers create/get/list queue, send/receive/delete message, and queue attributes.
The [SNS integration test](https://github.com/floci-io/floci/blob/main/src/test/java/io/floci/aws/services/sns/SnsIntegrationTest.java)
exercises SQS subscription and publish fan-out. API support was checked against
Floci's [SNS service documentation](https://github.com/floci-io/floci/blob/main/docs/services/sns.md)
and current compatibility-test sources; it assumes the Floci image used by
Compose implements those documented APIs.

## Environment and safety

- **Environment:** local Floci SNS and SQS emulation, not AWS.
- **Credentials:** dummy `test` values only; endpoint fixed to
  `http://localhost:4566`.
- **Network boundary:** Compose binds the emulator to loopback only.
- **Docker access:** this course does not mount Docker's socket into Floci.
  Docker socket access grants Floci broad control over the host. Do not mount
  `/var/run/docker.sock` for this lab.
- **Cost and cleanup:** no AWS resources or cloud charges are created. Delete
  the received message, destroy all Terraform-managed resources, then stop
  Floci.

## Completion

Complete the lab, identify what the SNS subscription changes, explain why the
SQS message body is an SNS envelope, confirm the contained message text, and
show that no local infrastructure remains after cleanup.
