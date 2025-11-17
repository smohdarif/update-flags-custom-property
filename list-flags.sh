#!/bin/bash
# Simple script to list all flag keys in a LaunchDarkly project

set -euo pipefail

# Configuration
PROJECT="${1:-default}"  # Use first argument or default to "default"

echo "Listing all flag keys for project: $PROJECT"
echo "============================================"
echo ""

# List all flag keys
ldcli flags list --project "$PROJECT" -o json --limit 100 --offset 0 | jq '.items[] | .key' -r

echo ""
echo "Done!"

