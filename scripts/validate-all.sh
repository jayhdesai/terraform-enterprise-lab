#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ENVIRONMENTS=("dev" "uat" "prod")

TEMP_TF_DATA_ROOT="$(mktemp -d)"

cleanup() {
    rm -rf "$TEMP_TF_DATA_ROOT"
}

trap cleanup EXIT

echo "======================================"
echo " Enterprise Terraform Quality Checks"
echo "======================================"

cd "$PROJECT_ROOT"

echo ""
echo "STEP 1: Terraform formatting"
terraform fmt -check -recursive

echo ""
echo "Initializing TFLint plugins"
tflint --init --config="$PROJECT_ROOT/.tflint.hcl"


for ENV in "${ENVIRONMENTS[@]}"; do
    ENV_DIR="$PROJECT_ROOT/environments/$ENV"
    ENV_TF_DATA_DIR="$TEMP_TF_DATA_ROOT/$ENV"

    mkdir -p "$ENV_TF_DATA_DIR"

    echo ""
    echo "======================================"
    echo "Validating environment: $ENV"
    echo "======================================"

    echo ""
    echo "STEP 2: Terraform initialization - $ENV"

    TF_DATA_DIR="$ENV_TF_DATA_DIR" \
        terraform -chdir="$ENV_DIR" init \
        -backend=false \
        -input=false

    echo ""
    echo "STEP 3: Terraform validation - $ENV"

    TF_DATA_DIR="$ENV_TF_DATA_DIR" \
        terraform -chdir="$ENV_DIR" validate

    echo ""
    echo "STEP 4: TFLint - $ENV"

    tflint --config="$PROJECT_ROOT/.tflint.hcl" \
        --chdir="$ENV_DIR"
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
