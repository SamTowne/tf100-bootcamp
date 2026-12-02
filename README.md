# TF100 Bootcamp

Hands-on Terraform and infrastructure-as-code labs for people moving from IT
support toward platform engineering.

## Initial pilot

The first required course is [TF100: Static Site with Terraform](courses/tf100-static-site/README.md).
Start with the [pilot guide](courses/tf100-static-site/PILOT.md), then complete
the course baseline and lab.

The first live walkthrough is **Saturday, December 12, 2026 at 9:00 AM MST**.
The pilot is free, uses Floci locally, and does not require an AWS account or
real AWS credentials. Your machine must be able to run the Docker daemon.

Join the [TF100 Discord](https://discord.gg/AQu2vZv9a) for announcements,
live-session details, and learner support.

## Course library

- [Static site](courses/tf100-static-site/README.md)
- [State and drift](courses/tf100-state-and-drift/README.md)
- [Variables and outputs](courses/tf100-variables-and-outputs/README.md)
- [Module reuse](courses/tf100-module-reuse/README.md)
- [S3 bucket policies](courses/tf100-iam-s3-bucket-policies/README.md)
- [IAM policy basics](courses/tf100-iam-policy-basics/README.md)
- [DynamoDB foundations](courses/tf100-dynamodb-foundations/README.md)
- [Python Lambda](courses/tf100-lambda-python/README.md)
- [SNS notifications](courses/tf100-sns-notifications/README.md)
- [CloudWatch Logs](courses/tf100-cloudwatch-logs/README.md)
- [FinOps: cost-allocation tags module](courses/tf100-finops-tags/README.md)
- [FinOps: cost anomaly detection](courses/tf100-finops-cost-anomaly/README.md)
- [FinOps: Bedrock application inference profiles](courses/tf100-finops-bedrock-profiles/README.md)

## Discord provisioning

The [Discord provisioning guide](discord/README.md) explains how to run the
idempotent setup script without storing the bot token in the repository.

## Safety boundaries

These labs use Floci, a local AWS emulator. Do not provide AWS credentials,
Terraform state, `.tfvars` files, employer-confidential material, or private
repository access as part of support.
