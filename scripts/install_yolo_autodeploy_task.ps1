[CmdletBinding()]
param(
    [string]$TaskName = "YOLO-WebUI-AutoDeploy",
    [int]$EveryMinutes = 5
)

$scriptPath = (Resolve-Path (Join-Path $PSScriptRoot "deploy_yolo_webui.ps1")).Path
$taskCommand = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""

schtasks /Create /TN $TaskName /SC MINUTE /MO $EveryMinutes /TR $taskCommand /F | Out-Null
Write-Host "Installed scheduled task '$TaskName' to run every $EveryMinutes minutes."
