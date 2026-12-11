param(
  [ValidateSet("all", "warrior-clans", "warrior-clans-pixel", "warrior-clans-realistic", "stylized", "pixel", "realistic")]
  [string]$Edition = "all",
  [int]$TimeoutSec = 60,
  [string]$JsonOut = ""
)

$ErrorActionPreference = "Stop"

# Locate Headless Chromium (Google Chrome or Microsoft Edge)
$browserCandidates = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
)
$browserExe = $browserCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browserExe) {
  Write-Error "Neither Google Chrome nor Microsoft Edge was found for headless execution."
  exit 2
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$publicRoot = Join-Path $repoRoot "public"
if (-not (Test-Path $publicRoot)) {
  Write-Error "public/ directory not found at $publicRoot"
  exit 2
}

$styleMap = @{
  "warrior-clans"           = @{ Slug = "warrior-clans";           Style = "stylized" }
  "stylized"                = @{ Slug = "warrior-clans";           Style = "stylized" }
  "warrior-clans-pixel"     = @{ Slug = "warrior-clans-pixel";     Style = "pixel" }
  "pixel"                   = @{ Slug = "warrior-clans-pixel";     Style = "pixel" }
  "warrior-clans-realistic" = @{ Slug = "warrior-clans-realistic"; Style = "realistic" }
  "realistic"               = @{ Slug = "warrior-clans-realistic"; Style = "realistic" }
}

$editionsToRun = if ($Edition -eq "all") {
  @("warrior-clans", "warrior-clans-pixel", "warrior-clans-realistic")
} else {
  @($styleMap[$Edition].Slug)
}

# Start ephemeral local HTTP server on an OS-assigned loopback port
$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
$listener.Start()
$port = ([System.Net.IPEndPoint]$listener.LocalEndpoint).Port

$mimeTypes = @{
  ".html" = "text/html; charset=utf-8"
  ".js"   = "application/javascript; charset=utf-8"
  ".mjs"  = "application/javascript; charset=utf-8"
  ".css"  = "text/css; charset=utf-8"
  ".json" = "application/json; charset=utf-8"
  ".svg"  = "image/svg+xml"
  ".png"  = "image/png"
  ".jpg"  = "image/jpeg"
  ".ico"  = "image/x-icon"
}

function Send-HttpResponse {
  param(
    [System.Net.Sockets.NetworkStream]$Stream,
    [int]$StatusCode,
    [string]$StatusText,
    [string]$ContentType,
    [byte[]]$BodyBytes
  )
  try {
    $header = "HTTP/1.1 $StatusCode $StatusText`r`nContent-Type: $ContentType`r`nContent-Length: $($BodyBytes.Length)`r`nAccess-Control-Allow-Origin: *`r`nAccess-Control-Allow-Headers: Content-Type`r`nCache-Control: no-store`r`nConnection: close`r`n`r`n"
    $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($header)
    $Stream.Write($headerBytes, 0, $headerBytes.Length)
    if ($BodyBytes.Length -gt 0) {
      $Stream.Write($BodyBytes, 0, $BodyBytes.Length)
    }
    $Stream.Flush()
  } catch {
    # Ignore client-side socket resets after response starts
  }
}

function Read-HttpRequest {
  param([System.Net.Sockets.TcpClient]$Client)
  try {
    $Client.ReceiveTimeout = 3000
    $stream = $Client.GetStream()
    $ms = New-Object System.IO.MemoryStream
    $buf = New-Object byte[] 8192
    $headerEnd = -1

    while ($headerEnd -lt 0) {
      $read = $stream.Read($buf, 0, $buf.Length)
      if ($read -le 0) { break }
      $ms.Write($buf, 0, $read)
      $arr = $ms.ToArray()
      $txt = [System.Text.Encoding]::ASCII.GetString($arr)
      $idx = $txt.IndexOf("`r`n`r`n")
      if ($idx -ge 0) { $headerEnd = $idx }
    }

    if ($headerEnd -lt 0) { return $null }
    $allBytes = $ms.ToArray()
    $headerText = [System.Text.Encoding]::ASCII.GetString($allBytes, 0, $headerEnd)
    $lines = $headerText -split "`r`n"
    $reqParts = $lines[0] -split " "
    if ($reqParts.Length -lt 2) { return $null }
    $method = $reqParts[0]
    $rawUrl = $reqParts[1]

    $contentLen = 0
    foreach ($ln in $lines) {
      if ($ln -match "^(?i)Content-Length:\s*(\d+)") {
        $contentLen = [int]$Matches[1]
      }
    }

    $bodyOffset = $headerEnd + 4
    $alreadyBody = $allBytes.Length - $bodyOffset
    while ($alreadyBody -lt $contentLen) {
      $read = $stream.Read($buf, 0, $buf.Length)
      if ($read -le 0) { break }
      $ms.Write($buf, 0, $read)
      $alreadyBody += $read
    }

    $finalBytes = $ms.ToArray()
    $bodyText = ""
    if ($contentLen -gt 0 -and $finalBytes.Length -ge ($bodyOffset + $contentLen)) {
      $bodyText = [System.Text.Encoding]::UTF8.GetString($finalBytes, $bodyOffset, $contentLen)
    }

    return @{
      Stream = $stream
      Method = $method
      RawUrl = $rawUrl
      Body   = $bodyText
    }
  } catch {
    return $null
  }
}

Write-Host ""
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  WARRIOR CLANS — HEADLESS MECHANICS & GAMEPLAY TEST RUNNER" -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  Browser : $browserExe" -ForegroundColor DarkGray
Write-Host "  Server  : http://127.0.0.1:$port/" -ForegroundColor DarkGray
Write-Host ""

$allReports = @()
$overallOk = $true
$suiteStopwatch = [System.Diagnostics.Stopwatch]::StartNew()

try {
  foreach ($slug in $editionsToRun) {
    $profileDir = Join-Path ([System.IO.Path]::GetTempPath()) ("yamper_headless_" + $slug + "_" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null

    $styleId = $styleMap[$slug].Style
    $reportEndpoint = "/__test_report__/$slug"
    $targetUrl = "http://127.0.0.1:$port/warrior-clans/index.html?autotest=1&style=$styleId&edition=$slug&reportUrl=$([Uri]::EscapeDataString($reportEndpoint))"

    Write-Host "▶ Running [$slug · style=$styleId] headless simulation suite..." -ForegroundColor Yellow

    $chromeArgs = @(
      "--headless=new",
      "--enable-unsafe-swiftshader",
      "--ignore-gpu-blocklist",
      "--disable-gpu-sandbox",
      "--disable-background-timer-throttling",
      "--disable-renderer-backgrounding",
      "--no-first-run",
      "--no-default-browser-check",
      "--disable-extensions",
      "--window-size=1280,800",
      "--user-data-dir=`"$profileDir`"",
      "`"$targetUrl`""
    ) -join " "

    $proc = Start-Process -FilePath $browserExe -ArgumentList $chromeArgs -PassThru -WindowStyle Hidden
    $receivedReport = $null
    $deadline = [DateTime]::UtcNow.AddSeconds($TimeoutSec)

    try {
      while ($null -eq $receivedReport -and [DateTime]::UtcNow -lt $deadline) {
        if ($listener.Pending()) {
          $client = $listener.AcceptTcpClient()
          try {
            $req = Read-HttpRequest -Client $client
            if ($null -ne $req) {
              $cleanPath = ($req.RawUrl -split "\?")[0]
              if ($req.Method -eq "OPTIONS") {
                Send-HttpResponse -Stream $req.Stream -StatusCode 204 -StatusText "No Content" -ContentType "text/plain" -BodyBytes ([byte[]]@())
              } elseif ($req.Method -eq "POST" -and $cleanPath -eq $reportEndpoint) {
                $okBytes = [System.Text.Encoding]::UTF8.GetBytes('{"received":true}')
                Send-HttpResponse -Stream $req.Stream -StatusCode 200 -StatusText "OK" -ContentType "application/json" -BodyBytes $okBytes
                $receivedReport = $req.Body | ConvertFrom-Json
              } else {
                $relPath = [Uri]::UnescapeDataString($cleanPath.TrimStart("/"))
                if ([string]::IsNullOrWhiteSpace($relPath)) { $relPath = "index.html" }
                if ($relPath.EndsWith("/")) { $relPath += "index.html" }
                $diskPath = Join-Path $publicRoot ($relPath -replace "/", "\")
                if ((Test-Path $diskPath) -and -not (Get-Item $diskPath).PSIsContainer) {
                  $ext = [System.IO.Path]::GetExtension($diskPath).ToLowerInvariant()
                  $ctype = if ($mimeTypes.ContainsKey($ext)) { $mimeTypes[$ext] } else { "application/octet-stream" }
                  $bytes = [System.IO.File]::ReadAllBytes($diskPath)
                  Send-HttpResponse -Stream $req.Stream -StatusCode 200 -StatusText "OK" -ContentType $ctype -BodyBytes $bytes
                } else {
                  $nf = [System.Text.Encoding]::UTF8.GetBytes("Not found")
                  Send-HttpResponse -Stream $req.Stream -StatusCode 404 -StatusText "Not Found" -ContentType "text/plain" -BodyBytes $nf
                }
              }
            }
          } finally {
            $client.Close()
          }
        } else {
          if ($proc.HasExited) {
            Start-Sleep -Milliseconds 150
            if (-not $listener.Pending()) { break }
          }
          Start-Sleep -Milliseconds 25
        }
      }
    } finally {
      if (-not $proc.HasExited) {
        try { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue } catch {}
      }
      Start-Sleep -Milliseconds 150
      while ($listener.Pending()) {
        try { $stale = $listener.AcceptTcpClient(); $stale.Close() } catch { break }
      }
      Remove-Item -Path $profileDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    if ($null -eq $receivedReport) {
      Write-Host "  ✗ TIMEOUT / NO REPORT received from [$slug] within ${TimeoutSec}s" -ForegroundColor Red
      $overallOk = $false
      continue
    }

    $allReports += $receivedReport
    foreach ($r in $receivedReport.results) {
      if ($r.status -eq "PASS") {
        Write-Host ("    ✓ PASS  {0,-48} ({1} ms)" -f $r.name, $r.durationMs) -ForegroundColor Green
      } else {
        Write-Host ("    ✗ FAIL  {0,-48} ({1} ms)" -f $r.name, $r.durationMs) -ForegroundColor Red
        if ($r.error) {
          Write-Host ("            " + ($r.error -split "`n")[0]) -ForegroundColor Red
        }
      }
    }

    if ($receivedReport.runtimeErrors -and $receivedReport.runtimeErrors.Count -gt 0) {
      Write-Host "    ✗ Runtime/Console Errors ($($receivedReport.runtimeErrors.Count)):" -ForegroundColor Red
      foreach ($re in $receivedReport.runtimeErrors) {
        Write-Host "      - $re" -ForegroundColor Red
      }
    }

    $edColor = if ($receivedReport.ok) { "Cyan" } else { "Red" }
    Write-Host ("  Summary [{0}] v{1}: {2}/{3} tests passed, {4} assertions, {5} runtime errors ({6} ms)" -f `
      $receivedReport.edition, $receivedReport.version, $receivedReport.passed, $receivedReport.total, `
      $receivedReport.assertions, $receivedReport.runtimeErrors.Count, $receivedReport.durationMs) -ForegroundColor $edColor
    Write-Host ""

    if (-not $receivedReport.ok) {
      $overallOk = $false
    }
  }
} finally {
  $listener.Stop()
}

$suiteStopwatch.Stop()
$totalTests = ($allReports | Measure-Object -Property total -Sum).Sum
$totalPassed = ($allReports | Measure-Object -Property passed -Sum).Sum
$totalAssertions = ($allReports | Measure-Object -Property assertions -Sum).Sum

if ($JsonOut) {
  $summaryPayload = @{
    ok         = $overallOk
    editions   = $allReports.Count
    total      = $totalTests
    passed     = $totalPassed
    assertions = $totalAssertions
    durationMs = $suiteStopwatch.ElapsedMilliseconds
    reports    = $allReports
  }
  $summaryPayload | ConvertTo-Json -Depth 8 | Set-Content -Path $JsonOut -Encoding UTF8
}

Write-Host "======================================================================" -ForegroundColor Cyan
if ($overallOk -and $allReports.Count -eq $editionsToRun.Count) {
  Write-Host ("  ALL HEADLESS SUITES PASSED: {0}/{1} tests ({2} assertions) across {3} edition(s) in {4} ms" -f `
    $totalPassed, $totalTests, $totalAssertions, $allReports.Count, $suiteStopwatch.ElapsedMilliseconds) -ForegroundColor Green
  Write-Host "======================================================================" -ForegroundColor Cyan
  exit 0
} else {
  Write-Host ("  HEADLESS SUITE FAILED: {0}/{1} tests passed across {2}/{3} edition(s)" -f `
    $totalPassed, $totalTests, $allReports.Count, $editionsToRun.Count) -ForegroundColor Red
  Write-Host "======================================================================" -ForegroundColor Cyan
  exit 1
}
