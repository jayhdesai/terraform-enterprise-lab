# Terraform Drift Detection Runbook

## Objective

Detect infrastructure changes made outside Terraform.

## Prerequisites

- Terraform-managed infrastructure already exists.
- Azure remote state storage and blob container are available.
- Terraform state exists in the configured backend.
- Azure authentication is configured securely.
- The monitoring identity has appropriate read permissions.
- State locking is available.

## Backend initialization

For an environment with no existing state to migrate:

terraform init -reconfigure -input=false \
  -backend-config=../../global/backend/dev.hcl

If an existing local state must be preserved and migrated, use
the appropriate state migration procedure instead.

## Manual drift detection

Run a refresh-only plan:

terraform plan \
  -refresh-only \
  -input=false \
  -detailed-exitcode \
  -lock-timeout=30s

## Detailed exit codes

- 0: No changes detected.
- 1: Terraform error.
- 2: Changes detected; review possible drift.

## Scheduled monitoring

A GitHub Actions workflow can run the refresh-only plan on a schedule.

The workflow should:

1. Authenticate to Azure securely.
2. Initialize the correct environment backend.
3. Run the refresh-only plan.
4. Report detected changes.
5. Notify the infrastructure team.
6. Never automatically apply infrastructure changes.

## Security

- Never commit credentials or Terraform state files.
- Protect plan output and artifacts because they may contain sensitive information.
- Use least-privilege access for monitoring.
- Require human review before state reconciliation or infrastructure changes.

## Current lab limitation

The Azure state backend and managed infrastructure have not been provisioned.
Live Azure drift detection is therefore not yet operational.

The local checksum exercise demonstrates the basic concept only.
