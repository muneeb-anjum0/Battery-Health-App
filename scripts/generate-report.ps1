param(
    [Parameter(Mandatory = $false)]
    [string]$BaseDir = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'

function ConvertTo-JsString([string]$value) {
    if ($null -eq $value) { return 'null' }
    $escaped = $value `
        -replace '\\', '\\' `
        -replace '"', '\"' `
        -replace "`r", '\r' `
        -replace "`n", '\n' `
        -replace "`t", '\t' `
        -replace "`b", '\b' `
        -replace "`f", '\f' `
        -replace '</', '<\/' `
        -replace ([string][char]0x2028), '\u2028' `
        -replace ([string][char]0x2029), '\u2029'
    $escaped = [regex]::Replace($escaped, '[\x00-\x1f]', {
        param($m)
        '\u{0:x4}' -f [int][char]$m.Value
    })
    return '"' + $escaped + '"'
}

function Open-InBrowser([string]$filePath) {
    $uri = ([System.Uri]::new($filePath)).AbsoluteUri
    $epoch = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $targetUrl = "$uri`?v=$epoch"

    try {
        $progId = (Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\http\UserChoice' -Name 'ProgId' -ErrorAction Stop).ProgId
        if ($progId) {
            $cmd = (Get-ItemProperty -Path "Registry::HKEY_CLASSES_ROOT\$progId\shell\open\command" -Name '(default)' -ErrorAction Stop).'(default)'
            if ($cmd -and ($cmd -notmatch 'rundll32|openwith')) {
                $exe = $null
                if ($cmd -match '^"([^"]+)"') {
                    $exe = $Matches[1]
                } elseif ($cmd -match '^([^\s]+)') {
                    $exe = $Matches[1]
                }
                if ($exe -and (Test-Path -LiteralPath $exe)) {
                    Start-Process -FilePath $exe -ArgumentList @("`"$targetUrl`"")
                    return
                }
            }
        }
    } catch {
        # Fallback to Windows default handler below
    }

    Start-Process -FilePath $filePath
}

function Ensure-WritableWorkspace([string]$sourceDir) {
    $resolved = [System.IO.Path]::GetFullPath($sourceDir)
    $dataDir = Join-Path $resolved 'data'
    $htmlPath = Join-Path $resolved 'BatteryHealth.html'
    try {
        if (-not (Test-Path -LiteralPath $dataDir)) {
            New-Item -ItemType Directory -Path $dataDir -Force | Out-Null
        }
        $probe = Join-Path $dataDir '.write_test'
        [System.IO.File]::WriteAllText($probe, 'ok')
        Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
        return @{
            RootDir  = $resolved
            DataDir  = $dataDir
            HtmlPath = $htmlPath
        }
    } catch {
        $fallbackRoot = Join-Path $env:LOCALAPPDATA 'BatteryHealthApp'
        $fallbackData = Join-Path $fallbackRoot 'data'
        $fallbackHtml = Join-Path $fallbackRoot 'BatteryHealth.html'
        New-Item -ItemType Directory -Path $fallbackData -Force | Out-Null
        if (Test-Path -LiteralPath $htmlPath) {
            Copy-Item -LiteralPath $htmlPath -Destination $fallbackHtml -Force
        }
        return @{
            RootDir  = $fallbackRoot
            DataDir  = $fallbackData
            HtmlPath = $fallbackHtml
        }
    }
}

$workspace = Ensure-WritableWorkspace -sourceDir $BaseDir
$dataDir = $workspace.DataDir
$htmlPath = $workspace.HtmlPath
$rawReportPath = Join-Path $dataDir 'battery-report.html'
$tempReportPath = Join-Path $dataDir 'battery-report.tmp.html'
$jsDataPath = Join-Path $dataDir 'battery-data.js'
$powerCfgExe = Join-Path $env:SystemRoot 'System32\powercfg.exe'

$errorMessage = $null
$rawHtml = $null

try {
    if (-not (Test-Path -LiteralPath $powerCfgExe)) {
        throw "Could not find powercfg.exe at $powerCfgExe."
    }

    if (Test-Path -LiteralPath $tempReportPath) {
        Remove-Item -LiteralPath $tempReportPath -Force -ErrorAction SilentlyContinue
    }

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $powerCfgExe
    $psi.Arguments = "/batteryreport /output `"$tempReportPath`""
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi
    [void]$proc.Start()
    $stdOut = $proc.StandardOutput.ReadToEnd()
    $stdErr = $proc.StandardError.ReadToEnd()
    $proc.WaitForExit()

    if ($proc.ExitCode -ne 0) {
        $details = ($stdErr, $stdOut | Where-Object { $_ -and $_.Trim() }) -join ' '
        if (-not $details) { $details = "powercfg exited with code $($proc.ExitCode)." }
        throw $details.Trim()
    }

    if (-not (Test-Path -LiteralPath $tempReportPath)) {
        throw "powercfg finished without creating a battery report file."
    }

    $fileInfo = Get-Item -LiteralPath $tempReportPath
    if ($fileInfo.Length -lt 200) {
        throw "Generated battery report is unexpectedly empty ($($fileInfo.Length) bytes)."
    }

    Move-Item -LiteralPath $tempReportPath -Destination $rawReportPath -Force
    $rawHtml = [System.IO.File]::ReadAllText($rawReportPath, [System.Text.Encoding]::UTF8)
} catch {
    $errorMessage = $_.Exception.Message
    if (Test-Path -LiteralPath $tempReportPath) {
        Remove-Item -LiteralPath $tempReportPath -Force -ErrorAction SilentlyContinue
    }
}

$generatedAt = (Get-Date).ToString('o')
$jsPayload = @(
    'window.__BATTERY_PULSE_DATA__ = {'
    ('  generatedAt: ' + (ConvertTo-JsString $generatedAt) + ',')
    ('  rawReportFile: "data/battery-report.html",')
    ('  error: ' + (ConvertTo-JsString $errorMessage) + ',')
    ('  rawHtml: ' + (ConvertTo-JsString $rawHtml))
    '};'
) -join "`r`n"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($jsDataPath, $jsPayload + "`r`n", $utf8NoBom)

if (Test-Path -LiteralPath $htmlPath) {
    Open-InBrowser -filePath $htmlPath
}
