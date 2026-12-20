$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$webDir = Join-Path $projectRoot 'build\web'
$indexFile = Join-Path $webDir 'index.html'

if (-not (Test-Path $indexFile)) {
    Write-Host 'Web derlemesi bulunamadi, ilk acilis icin derleniyor (flutter build web)...' -ForegroundColor Yellow
    Push-Location $projectRoot
    try {
        & flutter build web
        if ($LASTEXITCODE -ne 0) {
            Write-Host 'Derleme basarisiz oldu. Lutfen Flutter kurulumunu kontrol edin.' -ForegroundColor Red
            Read-Host 'Kapatmak icin Enter tusuna basin'
            exit 1
        }
    } finally {
        Pop-Location
    }
}

# Bos bir yerel port bul
$tcp = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
$tcp.Start()
$port = $tcp.LocalEndpoint.Port
$tcp.Stop()

$url = "http://127.0.0.1:$port/"

# Chrome veya Edge yolunu bul
$browserCandidates = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LocalAppData\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)
$browserPath = $browserCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

$mimeTypes = @{
    '.html' = 'text/html; charset=utf-8'
    '.js'   = 'application/javascript; charset=utf-8'
    '.mjs'  = 'application/javascript; charset=utf-8'
    '.css'  = 'text/css; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'
    '.png'  = 'image/png'
    '.jpg'  = 'image/jpeg'
    '.jpeg' = 'image/jpeg'
    '.gif'  = 'image/gif'
    '.svg'  = 'image/svg+xml'
    '.ico'  = 'image/x-icon'
    '.wasm' = 'application/wasm'
    '.ttf'  = 'font/ttf'
    '.otf'  = 'font/otf'
    '.woff' = 'font/woff'
    '.woff2'= 'font/woff2'
}

$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add($url)
$listener.Start()

Write-Host "Korsan Hazinesi baslatildi: $url" -ForegroundColor Green
Write-Host 'Oyun penceresini kapattiginizda bu pencere de otomatik kapanir.' -ForegroundColor DarkGray

$browserProc = $null
if ($browserPath) {
    $profileDir = Join-Path $env:TEMP 'korsan_hazinesi_app_profile'
    $args = @(
        "--app=$url",
        '--window-size=430,860',
        "--user-data-dir=$profileDir",
        '--no-first-run',
        '--no-default-browser-check'
    )
    $browserProc = Start-Process -FilePath $browserPath -ArgumentList $args -PassThru
} else {
    Start-Process $url
}

try {
    $contextTask = $listener.GetContextAsync()
    while ($listener.IsListening) {
        if ($browserProc -and $browserProc.HasExited) {
            break
        }

        if ($contextTask.Wait(200)) {
            $ctx = $contextTask.Result
            $contextTask = $listener.GetContextAsync()

            $relPath = [System.Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
            if ([string]::IsNullOrWhiteSpace($relPath)) {
                $relPath = 'index.html'
            }

            $fullPath = [System.IO.Path]::GetFullPath((Join-Path $webDir $relPath))
            $webRootFull = [System.IO.Path]::GetFullPath($webDir)

            if ($fullPath.StartsWith($webRootFull, [System.StringComparison]::OrdinalIgnoreCase) -and (Test-Path $fullPath -PathType Leaf)) {
                $ext = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
                $ctx.Response.ContentType = if ($mimeTypes.ContainsKey($ext)) { $mimeTypes[$ext] } else { 'application/octet-stream' }
                $ctx.Response.StatusCode = 200
                $bytes = [System.IO.File]::ReadAllBytes($fullPath)
                $ctx.Response.ContentLength64 = $bytes.Length
                $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
            } else {
                $ctx.Response.StatusCode = 404
            }
            $ctx.Response.OutputStream.Close()
        }
    }
} finally {
    if ($listener.IsListening) {
        $listener.Stop()
    }
    $listener.Close()
}
