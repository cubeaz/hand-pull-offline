$ErrorActionPreference = 'Stop'
$projectRoot = [IO.Path]::GetFullPath((Split-Path -Parent $MyInvocation.MyCommand.Path))
$rootPrefix = $projectRoot.TrimEnd('\') + '\'
$listener = $null
$selectedPort = $null

foreach ($candidatePort in 4173..4190) {
    try {
        $candidate = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $candidatePort)
        $candidate.Start()
        $listener = $candidate
        $selectedPort = $candidatePort
        break
    } catch { }
}

if (-not $listener) { throw 'No local port is available.' }

$mimeTypes = @{
    '.html' = 'text/html; charset=utf-8'
    '.mjs'  = 'text/javascript; charset=utf-8'
    '.js'   = 'text/javascript; charset=utf-8'
    '.css'  = 'text/css; charset=utf-8'
    '.wasm' = 'application/wasm'
    '.task' = 'application/octet-stream'
    '.png'  = 'image/png'
    '.jpg'  = 'image/jpeg'
    '.svg'  = 'image/svg+xml'
}

$pageUrl = "http://127.0.0.1:$selectedPort/"
Write-Host ''
Write-Host 'Hand filter effect is running.' -ForegroundColor Cyan
Write-Host "URL: $pageUrl"
Write-Host 'Keep this window open. Close it to stop the server.' -ForegroundColor DarkGray
if ($env:HAND_FILTER_NO_BROWSER -ne '1') { Start-Process $pageUrl }

try {
    while ($true) {
        $client = $listener.AcceptTcpClient()
        try {
            $stream = $client.GetStream()
            $reader = [IO.StreamReader]::new($stream, [Text.Encoding]::ASCII, $false, 1024, $true)
            $requestLine = $reader.ReadLine()
            while ($reader.ReadLine()) { }

            $requestPath = '/'
            if ($requestLine -match '^\S+\s+([^\s?]+)') { $requestPath = $Matches[1] }
            if ($requestPath -eq '/') { $requestPath = '/index.html' }
            $relativePath = [Uri]::UnescapeDataString($requestPath.TrimStart('/')).Replace('/', '\')
            $fullPath = [IO.Path]::GetFullPath((Join-Path $projectRoot $relativePath))

            if (-not $fullPath.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase) -or -not [IO.File]::Exists($fullPath)) {
                $body = [Text.Encoding]::UTF8.GetBytes('404')
                $header = "HTTP/1.1 404 Not Found`r`nContent-Type: text/plain`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
            } else {
                $body = [IO.File]::ReadAllBytes($fullPath)
                $extension = [IO.Path]::GetExtension($fullPath).ToLowerInvariant()
                $mime = if ($mimeTypes.ContainsKey($extension)) { $mimeTypes[$extension] } else { 'application/octet-stream' }
                $header = "HTTP/1.1 200 OK`r`nContent-Type: $mime`r`nContent-Length: $($body.Length)`r`nCache-Control: no-cache`r`nConnection: close`r`n`r`n"
            }

            $headerBytes = [Text.Encoding]::ASCII.GetBytes($header)
            $stream.Write($headerBytes, 0, $headerBytes.Length)
            $stream.Write($body, 0, $body.Length)
            $stream.Flush()
        } catch { } finally {
            $client.Close()
        }
    }
} finally {
    $listener.Stop()
}
