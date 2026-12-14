#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CHECKER="$PROJECT_ROOT/scripts/check-plan-safety.py"
FIXTURES="$PROJECT_ROOT/tests/fixtures"

SAFE_OUTPUT="$(mktemp)"
DESTRUCTIVE_OUTPUT="$(mktemp)"

trap 'rm -f "$SAFE_OUTPUT" "$DESTRUCTIVE_OUTPUT"' EXIT

echo "======================================"
echo " Terraform Plan Safety Tests"
echo "======================================"

echo ""
echo "TEST 1: Safe plan"

if python3 "$CHECKER" "$FIXTURES/safe-plan.json" > "$SAFE_OUTPUT" 2>&1; then
    if grep -q "PASSED: No deletions or replacements detected." "$SAFE_OUTPUT"; then
        echo "PASS: Safe plan accepted."
    else
        cat "$SAFE_OUTPUT"
        echo "FAIL: Expected safety message not found."
        exit 1
    fi
else
    cat "$SAFE_OUTPUT"
    echo "FAIL: Safe plan was rejected."
    exit 1
fi

echo ""
echo "TEST 2: Destructive plan"

if python3 "$CHECKER" "$FIXTURES/destructive-plan.json" > "$DESTRUCTIVE_OUTPUT" 2>&1; then
    cat "$DESTRUCTIVE_OUTPUT"
    echo "FAIL: Destructive plan was accepted."
    exit 1
else
    STATUS=$?

    if [[ "$STATUS" -ne 1 ]] || ! grep -q "BLOCKED: Destructive changes detected." "$DESTRUCTIVE_OUTPUT"; then
        cat "$DESTRUCTIVE_OUTPUT"
        echo "FAIL: Unexpected destructive-plan test result."
        exit 1
    fi

    echo "PASS: Destructive plan blocked."
fi

echo ""
echo "======================================"
echo " ALL PLAN SAFETY TESTS PASSED"
echo "======================================"
