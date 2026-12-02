# TF100 Initial Pilot

Welcome to the first TF100 learner pilot.

## What you will do

The required pilot lab is **TF100: Static Site with Terraform**. You will
provision a local S3-compatible website with Terraform, verify it with the AWS
CLI, inspect Terraform state, and destroy the resources.

The other nine TF100 courses are optional during the pilot. After submitting
the pilot feedback form, learners will receive access to the additional course
materials.

## Live walkthrough

- **Date:** Saturday, December 12, 2026
- **Time:** 9:00 AM MST (UTC−07:00)
- **Expected duration:** approximately 2 hours and 20 minutes
- **Community:** use the cohort's Discord server for announcements and support

The meeting link and Discord invitation are provided through the cohort
registration confirmation. Do not post private meeting links publicly.

## Before the session

Complete the baseline setup in [README.md](README.md) and host-specific
instructions in [SETUP.md](SETUP.md). At minimum, your machine must be able to
run the Docker daemon because Floci runs as a Docker Compose service.

Confirm these commands work before the live session:

```sh
git --version
terraform version
aws --version
docker --version
docker compose version
docker info
```

Then follow the README's readiness validation. You do not need an AWS account
or real AWS credentials. Use the dummy Floci credentials documented there.

## Pilot boundaries

- This is a free learning pilot, not an accredited certification or job
  placement program.
- Floci is a local emulator; the lab does not provision real AWS resources.
- Do not share AWS credentials, `.tfvars` files, Terraform state files,
  employer-confidential material, or private repository access.
- The Lambda course, when used later, has additional Docker socket warnings;
  read its setup instructions before running it.
- Ask for permission before sharing learner names, quotes, screenshots, or
  project work.

## What to bring to the walkthrough

- A clean clone of the learner repository
- Docker Desktop or Docker Engine running
- A terminal you can use throughout the session
- Questions about the commands or concepts

If your setup is blocked, join the walkthrough anyway and describe the exact
command and error. The facilitator will use a known-good environment to
demonstrate the happy path.

## Pilot feedback and additional courses

After the walkthrough, submit the pilot feedback form. The feedback helps
improve setup instructions, lab pacing, and support. Submission unlocks access
to the remaining TF100 course materials for continued self-paced practice.
