[CmdletBinding()]
param(
    [string]$Distro = "YOLO",
    [int]$Port = 8010,
    [string]$VenvPython = "/root/yolo26/.venv/bin/python",
    [switch]$Stop
)

$projectWin = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$driveLetter = $projectWin.Substring(0, 1).ToLower()
$projectSuffix = $projectWin.Substring(2).Replace("\", "/")
$projectWsl = "/mnt/$driveLetter$projectSuffix"
$healthUrl = "http://127.0.0.1:$Port/api/health"
$serviceName = "yolo-webui.service"

$serviceExistsCmd = "systemctl list-unit-files '$serviceName' --no-legend 2>/dev/null | grep -q '^yolo-webui.service'"
$serviceExists = $false
try {
    wsl -d $Distro -u root -- bash -lc $serviceExistsCmd | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $serviceExists = $true
    }
} catch {
}

if ($serviceExists) {
    if ($Stop) {
        wsl -d $Distro -u root -- bash -lc "systemctl stop $serviceName"
        Write-Host "Stopped YOLO WebUI service on distro '$Distro'."
        exit 0
    }

    wsl -d $Distro -u root -- bash -lc "systemctl restart $serviceName"
} else {
    $stopCmd = "pkill -f 'python run_webui.py' || true"
    wsl -d $Distro -u root -- bash -lc $stopCmd | Out-Null

    if ($Stop) {
        Write-Host "Stopped YOLO WebUI on distro '$Distro'."
        exit 0
    }

    $startCmd = "cd '$projectWsl' && mkdir -p runtime && export VENV_PYTHON='$VenvPython' && export WEBUI_HOST='0.0.0.0' && export WEBUI_PORT='$Port' && exec bash scripts/wsl/run_yolo_webui.sh '$projectWsl'"
    Start-Process -FilePath "wsl.exe" -ArgumentList @("-d", $Distro, "-u", "root", "--", "bash", "-lc", $startCmd) -WindowStyle Hidden | Out-Null
}

$ready = $false
for ($i = 0; $i -lt 90; $i++) {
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
    Write-Error "YOLO WebUI did not become ready at $healthUrl"
    exit 1
}

Write-Host "YOLO WebUI ready at http://127.0.0.1:$Port/yolo"
