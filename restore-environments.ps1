param(
    [Parameter(Mandatory = $true)]
    [string]$ConfigPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Invoke-Pac {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Args
    )

    $output = & pac @Args 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Command failed: pac $($Args -join ' ')`n$output"
    }

    return $output
}

if (-not (Get-Command pac -ErrorAction SilentlyContinue)) {
    throw "Power Platform CLI (pac) is not installed or not in PATH."
}

if (-not (Test-Path -LiteralPath $ConfigPath)) {
    throw "Config file not found: $ConfigPath"
}

$config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json

if (-not $config.masterEnvironment) { throw "Missing required property: masterEnvironment" }
if (-not $config.backup) { throw "Missing required property: backup" }
if (-not $config.restoreTargets) { throw "Missing required property: restoreTargets" }

$masterEnvironment = [string]$config.masterEnvironment
$backup = [string]$config.backup
$restoreTargets = @($config.restoreTargets)

if ($restoreTargets.Count -eq 0) {
    throw "restoreTargets must contain at least one environment."
}

$whatIf = $false
if ($null -ne $config.options -and $null -ne $config.options.whatIf) {
    $whatIf = [bool]$config.options.whatIf
}

Write-Host "Master environment: $masterEnvironment"
Write-Host "Backup selector: $backup"
Write-Host "Targets: $($restoreTargets.Count)"
Write-Host ""

# Fail fast if not authenticated
Invoke-Pac -Args @("auth", "list") | Out-Null

foreach ($target in $restoreTargets) {
    $targetEnv = [string]$target
    if ([string]::IsNullOrWhiteSpace($targetEnv)) {
        Write-Warning "Skipping empty target value."
        continue
    }

    if ($targetEnv -eq $masterEnvironment) {
        Write-Warning "Skipping target equal to master environment: $targetEnv"
        continue
    }

    $args = @(
        "admin", "restore",
        "--source-env", $masterEnvironment,
        "--target-env", $targetEnv,
        "--selected-backup", $backup
    )

    if ($whatIf) {
        Write-Host "WHATIF: pac $($args -join ' ')"
        continue
    }

    Write-Host "Restoring target: $targetEnv"
    Invoke-Pac -Args $args | Out-Host
    Write-Host "Done: $targetEnv"
    Write-Host ""
}

Write-Host "All restore operations submitted."
