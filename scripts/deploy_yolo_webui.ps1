[CmdletBinding()]
param(
    [string]$Branch = "master",
    [string]$Remote = "origin",
    [string]$Distro = "YOLO",
    [int]$Port = 8010
)

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$healthUrl = "http://127.0.0.1:$Port/api/health"

Set-Location $projectRoot

git fetch $Remote --prune
if ($LASTEXITCODE -ne 0) {
    throw "git fetch failed"
}

$statusLines = @(git status --porcelain)
if ($statusLines.Count -gt 0) {
    throw "Working tree is not clean. Auto deploy aborted."
}

$localHead = (git rev-parse HEAD).Trim()
$remoteHead = (git rev-parse "$Remote/$Branch").Trim()
$changed = $localHead -ne $remoteHead

if ($changed) {
    git pull --ff-only $Remote $Branch
    if ($LASTEXITCODE -ne 0) {
        throw "git pull failed"
    }
}

$serviceEnabled = $false
wsl -d $Distro -u root -- bash -lc "systemctl is-enabled yolo-webui.service >/dev/null 2>&1"
if ($LASTEXITCODE -eq 0) {
    $serviceEnabled = $true
}

if ($serviceEnabled) {
    if ($changed) {
        wsl -d $Distro -u root -- bash -lc "systemctl restart yolo-webui.service"
    } else {
        wsl -d $Distro -u root -- bash -lc "systemctl is-active yolo-webui.service >/dev/null 2>&1 || systemctl start yolo-webui.service"
    }
} elseif ($changed) {
    & (Join-Path $PSScriptRoot "start_yolo_webui_wsl.ps1") -Distro $Distro -Port $Port
}

$ready = $false
for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Seconds 1
    try {
        $response = Invoke-WebRequest -UseBasicParsing $healthUrl -TimeoutSec 3
        if ($response.StatusCode -eq 200) {
            $ready = $true
            break
        }
    } catch {
    }
}

if (-not $ready) {
    throw "Health check failed after deploy: $healthUrl"
}

if ($changed) {
    Write-Host "YOLO deploy complete. Updated to $remoteHead"
} else {
    Write-Host "YOLO deploy check complete. No new commits."
}
