# LaunchDarkly Bulk Flag Update Script

This script automatically updates ALL feature flags in your LaunchDarkly project by adding custom properties to each flag. The script handles pagination, rate limiting, and provides real-time progress updates.

## 🚀 Quick Start

1. Install prerequisites: `brew install ldcli jq`
2. Authenticate: `ldcli config`
3. Edit `update-flags.sh`:
   - **Line 9:** Change `PROJECT="tricon"` to your project name
   - **Lines 41-46:** Configure your custom property (key, name, value)
4. Run: `./update-flags.sh`

Done! The script will update all flags automatically.

## What This Script Does

The `update-flags.sh` script will:
1. Connect to your LaunchDarkly project
2. Fetch ALL flags from the project (handles pagination automatically)
3. Add a custom property to each flag
4. Handle API rate limits with automatic retry
5. Report success/failure for each flag update

## Prerequisites

- **LaunchDarkly CLI (`ldcli`)** - [Installation Guide](https://docs.launchdarkly.com/home/getting-started/cli)
- **jq** - JSON processor for parsing API responses
  - macOS: `brew install jq`
  - Linux: `apt-get install jq` or `yum install jq`
- **Bash shell** - Available on macOS and Linux by default

## Setup

1. **Install the LaunchDarkly CLI:**
   ```bash
   brew install ldcli
   ```

2. **Authenticate with LaunchDarkly:**
   ```bash
   ldcli config
   ```
   Follow the prompts to authenticate with your LaunchDarkly account.

3. **Make the script executable:**
   ```bash
   chmod +x update-flags.sh
   ```

## ⚙️ Configuration - IMPORTANT: Update Before Running!

Before running the script, you MUST edit `update-flags.sh` and configure the following values:

### 1. Set Your Project Name (Line 9)
```bash
PROJECT="tricon"   # ⚠️ CHANGE THIS to your LaunchDarkly project key
```
Replace `"tricon"` with your actual LaunchDarkly project key (e.g., `"default"`, `"production"`, `"my-project"`).

### 2. Configure Custom Property (Lines 41-46)
```bash
{ "op": "add", "path": "/customProperties/launchdarkly", "value": {
    "type": "New",
    "new": true,
    "name": "LaunchDarkly",
    "value": ["value"]
}}
```

**What to change:**
- **`/customProperties/launchdarkly`** - Change `launchdarkly` to your desired custom property key
- **`"name": "LaunchDarkly"`** - Change `LaunchDarkly` to the display name you want to see
- **`"value": ["value"]`** - Change `["value"]` to your desired value(s)
- **`"type": "New"`** - Change to match your custom property type
- **`"new": true`** - Keep as-is or adjust based on your needs

### 3. Optional: Adjust Pagination (Line 10)
```bash
LIMIT=100          # Number of flags to fetch per page (usually no need to change)
```

## Useful Commands

### List All Flag Keys
To see all flag keys in your project:
```bash
ldcli flags list --project term-demo -o json --limit 100 --offset 0 | jq '.items[] | .key' -r
```

### Get Flag Details
To view details of a specific flag:
```bash
ldcli flags get --project PROJECT_KEY --flag FLAG_KEY -o json
```

### List Flags with Full Details
To see all flags with their complete information:
```bash
ldcli flags list --project PROJECT_KEY -o json
```

## 🚀 Usage

After configuring the script with your project name and custom property values, simply run:

```bash
./update-flags.sh
```

### What Happens When You Run It

The script will automatically:
1. ✅ Connect to your LaunchDarkly project
2. ✅ Fetch ALL flags (handles pagination if you have 100+ flags)
3. ✅ Update each flag with your custom property
4. ✅ Show real-time progress with ✅ or ❌ for each flag
5. ✅ Auto-retry if rate limited (waits 2 seconds and retries)
6. ✅ Display final summary when complete

### Optional: Preview Flags Before Updating

If you want to see what flags exist before running the update:
```bash
./list-flags.sh YOUR_PROJECT_NAME
# Example: ./list-flags.sh tricon
```

**Note:** The `list-flags.sh` utility is optional. The main `update-flags.sh` script does everything you need.

## 📊 Example Output

Here's what you'll see when running the script:

```
Starting bulk flag update for project: tricon
================================================
Updating flag: release_widget_backend (version 3)
✅ Updated release_widget_backend successfully
Updating flag: release_widget_ui (version 1)
✅ Updated release_widget_ui successfully
Updating flag: new-api-logic (version 3)
✅ Updated new-api-logic successfully
Updating flag: approvalflag (version 1)
✅ Updated approvalflag successfully

✅ Done. No more flags to process.

================================================
Bulk update process completed!
```

If rate limiting occurs, you'll see:
```
⚠️  Rate limited on feature-flag-name. Sleeping 2s and retrying...
✅ Updated feature-flag-name successfully
```

## ✨ Features

- ✅ **Pagination Support** - Handles projects with any number of flags
- ✅ **Rate Limiting Protection** - Automatically retries when rate limited
- ✅ **Error Handling** - Reports errors without stopping the entire process
- ✅ **Progress Tracking** - Shows which flags are being updated in real-time
- ✅ **No Manual Listing Needed** - Automatically discovers and processes all flags

## 🔧 Troubleshooting

**Authentication errors:**
- Run `ldcli config` to re-authenticate
- Ensure your access token has the required permissions

**"Project not found" errors:**
- Double-check the `PROJECT` variable (Line 9) matches your exact LaunchDarkly project key
- Project keys are case-sensitive

**Rate limiting:**
- The script handles this automatically with 2-second delays
- For very large projects, you may want to increase the sleep duration in Line 62

**Permission errors:**
- Ensure your LaunchDarkly API token has write permissions for flags
- Check that you have access to modify custom properties

**Script runs but custom property not appearing:**
- Verify the custom property configuration (Lines 41-46) matches your LaunchDarkly custom property schema
- Check that the custom property key doesn't already exist with different values

## 📝 Summary: What You Need to Change

Before running the script, make sure to edit these values in `update-flags.sh`:

| What to Change | Line | Current Value | What to Set |
|---------------|------|---------------|-------------|
| **Project Key** | 9 | `PROJECT="tricon"` | Your LaunchDarkly project key |
| **Custom Property Key** | 41 | `"/customProperties/launchdarkly"` | Your custom property identifier |
| **Display Name** | 44 | `"name": "LaunchDarkly"` | Human-readable name |
| **Property Value** | 45 | `"value": ["value"]` | Your actual value(s) |

That's it! Once configured, just run `./update-flags.sh` and it handles everything automatically.

## 📚 Support

For issues or questions about LaunchDarkly CLI, visit:
- [LaunchDarkly Documentation](https://docs.launchdarkly.com/)
- [LaunchDarkly CLI Documentation](https://docs.launchdarkly.com/home/getting-started/cli)

---

**Need Help?** The script provides detailed output showing exactly what it's doing. If a flag fails to update, the error message will help you diagnose the issue.

