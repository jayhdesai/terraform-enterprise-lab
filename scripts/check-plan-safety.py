#!/usr/bin/env python3

import argparse
import json
import sys
from collections import Counter
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(
        description="Check Terraform plan for destructive changes."
    )
    parser.add_argument("plan_json", help="Path to Terraform plan JSON file")
    args = parser.parse_args()

    plan_path = Path(args.plan_json)

    try:
        with plan_path.open() as file:
            plan = json.load(file)
    except (OSError, json.JSONDecodeError) as error:
        print(f"ERROR: Unable to read plan JSON: {error}")
        return 2

    if not isinstance(plan, dict) or not isinstance(
        plan.get("resource_changes"), list
    ):
        print("ERROR: Invalid Terraform plan JSON structure.")
        return 2

    resources = plan["resource_changes"]

    actions = Counter(
        tuple(resource["change"]["actions"])
        for resource in resources
        if isinstance(resource, dict)
        and isinstance(resource.get("change"), dict)
        and isinstance(resource["change"].get("actions"), list)
    )

    print("TERRAFORM DEPLOYMENT SAFETY CHECK")
    print("=================================")

    for action, count in sorted(actions.items()):
        print(f"{' + '.join(action):20} : {count}")

    destructive = [
        resource
        for resource in resources
        if "delete" in resource.get("change", {}).get("actions", [])
    ]

    print("\nSAFETY RESULT")
    print("=============")

    if destructive:
        print("BLOCKED: Destructive changes detected.")
        for resource in destructive:
            print(f"- {resource.get('address', 'Unknown resource')}")
        return 1

    print("PASSED: No deletions or replacements detected.")
    print("Further human review is required before deployment.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
