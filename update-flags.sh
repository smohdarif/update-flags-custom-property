#!/bin/bash
# Script to bulk update LaunchDarkly feature flags with custom properties
# This script iterates through all flags in a project and adds a custom property to each one
# Includes rate limiting protection and automatic retry logic

set -euo pipefail

# Configuration
PROJECT="tricon"   # Change this to your LaunchDarkly project key
LIMIT=100          # Number of flags to fetch per page
OFFSET=0           # Starting offset for pagination

echo "Starting bulk flag update for project: $PROJECT"
echo "================================================"

# Main loop to handle pagination
while true; do
  # Fetch flags for current page
  FLAGS=$(ldcli flags list --project "$PROJECT" -o json --limit "$LIMIT" --offset "$OFFSET" | jq -r '.items[].key')

  # Check if we've processed all flags
  if [ -z "$FLAGS" ]; then
    echo ""
    echo "✅ Done. No more flags to process."
    break
  fi

  # Process each flag
  for FLAG in $FLAGS; do
    # Get current flag version (required for updates)
    VERSION=$(ldcli flags get --project "$PROJECT" --flag "$FLAG" -o json | jq '._version')
    echo "Updating flag: $FLAG (version $VERSION)"

    # Retry loop to handle rate limiting
    while true; do
      # Attempt to update the flag with custom property
      # Capture both stdout and stderr for error handling
      OUTPUT=$(ldcli flags update --project "$PROJECT" --flag "$FLAG" -d "{
        \"comment\": \"\",
        \"patch\": [
          { \"op\": \"add\", \"path\": \"/customProperties/launchdarkly\", \"value\": {
              \"type\": \"New\",
              \"new\": true,
              \"name\": \"LaunchDarkly\",
              \"value\": [\"value\"]
          }}
        ]
      }" 2>&1)

      STATUS=$?
      
      # Check if update was successful
      if [ $STATUS -eq 0 ]; then
        echo "✅ Updated $FLAG successfully"
        break
      fi

      # Handle rate limiting with retry
      if echo "$OUTPUT" | grep -qi "rate_limited"; then
        echo "⚠️  Rate limited on $FLAG. Sleeping 2s and retrying..."
        sleep 2
        continue
      fi

      # Handle other errors
      echo "❌ Error updating $FLAG:"
      echo "$OUTPUT"
      break
    done
  done

  # Move to next page
  OFFSET=$((OFFSET + LIMIT))
done

echo ""
echo "================================================"
echo "Bulk update process completed!"

