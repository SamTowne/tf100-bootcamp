# Lab 1: Attribute Model Usage with an Inference Profile

## Outcome

Create a tagged application inference profile, read its tags, invoke a model
through the profile ARN, and destroy it.

Complete the [course baseline](../README.md#baseline-prepare-for-the-course)
first. Run commands from the repository root and keep Floci running.

## Key learning items

### Foundations reinforced

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Git | Use a lab branch | Work is isolated |
| Terraform lifecycle | Test, plan, apply, destroy | One profile is reconciled |
| AWS CLI | List profiles, read tags, invoke | CLI output matches configuration |
| Docker, Compose, and Floci | Start and stop the emulator | Floci is stopped after cleanup |

### Lab-specific concepts

| Learning item | Practice in this lab | Evidence |
| --- | --- | --- |
| Application profiles | `model_source.copy_from` a system profile | Profile type is `APPLICATION` |
| Cost tags | `CostCenter` and `Team` on the profile | `list-tags-for-resource` shows them |
| Invocation | Pass the profile ARN as `--model-id` | Converse succeeds through the profile |

## Exercise 1: Review and test

```sh
git switch -c lab/finops-bedrock-profiles
terraform -chdir=terraform init
cat terraform/main.tf
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
```

## Exercise 2: Apply

```sh
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Type `yes` to approve.

## Exercise 3: Inspect the profile

```sh
aws bedrock list-inference-profiles --type-equals APPLICATION \
  --query 'inferenceProfileSummaries[].[inferenceProfileName,status,type]'
PROFILE_ARN=$(terraform -chdir=terraform output -raw profile_arn)
aws bedrock list-tags-for-resource --resource-arn "$PROFILE_ARN"
```

## Exercise 4: Invoke through the profile

```sh
aws bedrock-runtime converse \
  --model-id "$PROFILE_ARN" \
  --messages '[{"role":"user","content":[{"text":"Say hello"}]}]'
```

Floci returns a stub response. On real AWS, this usage would be billed against
the profile's tags, which you can activate as cost-allocation tags in Billing
and filter on in Cost Explorer.

## Exercise 5: Clean up

```sh
terraform -chdir=terraform destroy
docker compose down
```

## Validate

The `APPLICATION` list contains `tf100-finops-team-profile`, its tags include
`CostCenter=PL-1234` and `Team=platform`, and `converse` accepts the profile
ARN. After destroy, the application list is empty.

## Reflection

- Why can't tags on a foundation model attribute spend to one team?
- Should each team, each application, or each environment get its own profile?
- Which other FinOps courses here (tags module, anomaly alerts) pair with this one?
