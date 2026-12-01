#!/usr/bin/env bash
# One-off enabling of trusted access for the AWS services Terraform configures organization
# features of. Terraform does not manage this without taking over the whole organization resource.
# Safe to re-run: services already enabled are skipped.
#
# Usage: AWS_PROFILE=my-adm-mgmt ./bootstrap/enable-trusted-access.sh
set -euo pipefail

EXPECTED_ACCOUNT="277576839910"
SERVICE_PRINCIPALS=("iam.amazonaws.com") # Centralized root access (root-access.tf)

account=$(aws sts get-caller-identity --query Account --output text)
if [[ "$account" != "$EXPECTED_ACCOUNT" ]]; then
  echo "Refusing to run: credentials are for account $account, expected $EXPECTED_ACCOUNT (Management)." >&2
  exit 1
fi

for principal in "${SERVICE_PRINCIPALS[@]}"; do
  enabled=$(aws organizations list-aws-service-access-for-organization \
    --query "EnabledServicePrincipals[?ServicePrincipal=='$principal'] | length(@)" --output text)
  if [[ "$enabled" == "1" ]]; then
    echo "Trusted access already enabled for $principal."
  else
    aws organizations enable-aws-service-access --service-principal "$principal"
    echo "Enabled trusted access for $principal."
  fi
done
