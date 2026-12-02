# Lab 1: Monitor and Alert on Cost Anomalies

## Outcome

Provision an anomaly monitor, an SNS alert topic, and an immediate-alert
subscription with a USD threshold; inspect them; destroy them.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the repository root and keep Floci running.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Use a lab branch | Work is isolated |
| Terraform lifecycle | Test, plan, apply, destroy | Three resources are reconciled |
| AWS CLI | Read monitors and subscriptions | CLI output matches configuration |
| Docker, Compose, and Floci | Start and stop the emulator | Floci is stopped after cleanup |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Monitors | `DIMENSIONAL` on `SERVICE` | Monitor appears in `get-anomaly-monitors` |
| Thresholds | `ANOMALY_TOTAL_IMPACT_ABSOLUTE` | Only anomalies at or above the value alert |
| Delivery rules | SNS requires `IMMEDIATE` | Subscription frequency is `IMMEDIATE` |

## Exercise 1: Review and test

```sh
git switch -c lab/finops-cost-anomaly
terraform -chdir=terraform init
cat terraform/main.tf
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
```

The subscription references the monitor's ARN and the topic's ARN, so Terraform
creates those first.

## Exercise 2: Apply

```sh
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Type `yes` to approve.

## Exercise 3: Inspect with the CLI

```sh
aws ce get-anomaly-monitors \
  --query 'AnomalyMonitors[].[MonitorName,MonitorType,MonitorDimension]'
aws ce get-anomaly-subscriptions \
  --query 'AnomalySubscriptions[].[SubscriptionName,Frequency,Subscribers]'
aws sns list-topics
```

## Exercise 4: Try an invalid design

In `terraform/main.tf`, change `frequency` to `"DAILY"` and run
`terraform -chdir=terraform apply`. Floci rejects the request because SNS
subscribers cannot receive daily summaries, matching AWS. Revert the change.

## Exercise 5: Clean up

```sh
terraform -chdir=terraform destroy
docker compose down
```

## Validate

The monitor lists `SERVICE` as its dimension, the subscription frequency is
`IMMEDIATE`, and the SNS topic exists. After destroy, `get-anomaly-monitors`
returns no `tf100-service-monitor`.

## Reflection

- What threshold would be noisy for your team? What would be too quiet?
- Why monitor by service instead of one account-wide monitor?
- Who should be subscribed, and how would you route alerts by cost center?
