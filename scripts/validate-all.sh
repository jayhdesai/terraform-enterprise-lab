#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ENVIRONMENTS=("dev" "uat" "prod")

echo "======================================"
echo " Enterprise Terraform Quality Checks"
echo "======================================"

cd "$PROJECT_ROOT"

echo ""
echo "STEP 1: Terraform formatting"
terraform fmt -check -recursive

for ENV in "${ENVIRONMENTS[@]}"; do
    ENV_DIR="$PROJECT_ROOT/environments/$ENV"

    echo ""
    echo "======================================"
    echo "Validating environment: $ENV"
    echo "======================================"

    cd "$ENV_DIR"

    echo ""
    echo "STEP 2: Terraform initialization - $ENV"
    terraform init -backend=false -input=false

    echo ""
    echo "STEP 3: Terraform validation - $ENV"
    terraform validate

    echo ""
    echo "STEP 4: TFLint - $ENV"
    tflint --init
    tflint
done

echo ""
echo "======================================"
echo "STEP 5: Checkov module security scan"
echo "======================================"

cd "$PROJECT_ROOT"
checkov -d modules --framework terraform

echo ""
echo "======================================"
echo "STEP 6: Terraform plan safety tests"
echo "======================================"

./scripts/test-plan-safety.sh

echo ""
echo "======================================"
echo " ALL QUALITY CHECKS COMPLETED"
echo "======================================"
