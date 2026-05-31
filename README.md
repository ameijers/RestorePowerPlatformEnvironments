# Power Platform Training Environment Reset

This project restores multiple training environments (trainer and trainees) from a backup of a master environment using Power Platform CLI (`pac`).

## Files

- `restore-environments.ps1`: PowerShell script that reads configuration and runs restore operations.
- `restore-config.json`: Example configuration file.

## Prerequisites

- Power Platform CLI installed (`pac`).
- Permissions to restore target environments in your tenant.
- PowerShell 7+ recommended.

## Authenticate

Before running the script:

```powershell
pac auth create
```

(Optional) Verify profiles:

```powershell
pac auth list
```

## Configuration

Edit `restore-config.json` with your environment IDs or URLs.

### JSON schema

```json
{
  "masterEnvironment": "<master-environment-id-or-url>",
  "backup": "latest",
  "restoreTargets": [
    "<target-env-1-id-or-url>",
    "<target-env-2-id-or-url>"
  ],
  "options": {
    "whatIf": false
  }
}
```

### Notes

- `masterEnvironment`: Source environment that contains the backup.
- `backup`: Use `latest` or a timestamp in `mm/dd/yyyy hh:mm` format.
- `restoreTargets`: List of environments to restore from the selected backup.
- `options.whatIf`: If `true`, prints commands without executing restores.

## Run

From this folder:

```powershell
./restore-environments.ps1 -ConfigPath ./restore-config.json
```

## Typical workflow

1. Set `options.whatIf` to `true` and run once to validate targets.
2. Set `options.whatIf` to `false`.
3. Run again to perform actual restores.

## Troubleshooting

- If you get auth errors, run `pac auth create` again.
- If a restore fails, verify:
  - backup exists in the master environment,
  - target environment ID/URL is correct,
  - your account has admin permissions for source and target.
