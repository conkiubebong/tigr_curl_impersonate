# Loopback HTTP/1.1 server for the offline tests. One connection at a time, one request per
# connection. It also answers proxy-style requests (absolute URL in the request line).
param([int]$Port = 18765)

$ErrorActionPreference = 'Stop'
$latin1 = [Text.Encoding]::GetEncoding(28591)
$listener = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, $Port)
$listener.Start()

function Send-Reply($stream, [string]$status, [string[]]$headers, [byte[]]$body, [bool]$noBody) {
    $head = "HTTP/1.1 $status`r`n"
    foreach ($h in $headers) { $head += "$h`r`n" }
    $head += "Content-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
    $bytes = $latin1.GetBytes($head)
    $stream.Write($bytes, 0, $bytes.Length)
    if (-not $noBody -and $body.Length -gt 0) { $stream.Write($body, 0, $body.Length) }
}

while ($true) {
    $client = $listener.AcceptTcpClient()
    try {
        $client.ReceiveTimeout = 5000
        $stream = $client.GetStream()
        $buffer = New-Object byte[] 65536
        $text = ''
        while ($text.IndexOf("`r`n`r`n") -lt 0) {
            $n = $stream.Read($buffer, 0, $buffer.Length)
            if ($n -le 0) { break }
            $text += $latin1.GetString($buffer, 0, $n)
        }
        $end = $text.IndexOf("`r`n`r`n")
        if ($end -lt 0) { continue }
        $length = 0
        if ($text.Substring(0, $end) -match '(?im)^Content-Length:\s*(\d+)') { $length = [int]$Matches[1] }
        while ($text.Length -lt $end + 4 + $length) {
            $n = $stream.Read($buffer, 0, $buffer.Length)
            if ($n -le 0) { break }
            $text += $latin1.GetString($buffer, 0, $n)
        }
        $parts = $text.Substring(0, $text.IndexOf("`r`n")).Split(' ')
        $method = $parts[0]
        $target = $parts[1] -replace '^https?://[^/]+', ''
        $path = $target.Split('?')[0]
        $query = ''
        if ($target.Contains('?')) { $query = $target.Substring($target.IndexOf('?') + 1) }
        $head = ($method -eq 'HEAD')
        $empty = New-Object byte[] 0

        if ($path -eq '/quit') { Send-Reply $stream '200 OK' @() $empty $head; break }
        elseif ($path -like '/status/*') {
            $code = $path.Substring(8)
            Send-Reply $stream "$code Test Reason" @('Content-Type: text/plain') $latin1.GetBytes('status body') $head
        }
        elseif ($path -like '/redirect/*') {
            $to = [Uri]::UnescapeDataString(($query -replace '^to=', ''))
            Send-Reply $stream "$($path.Substring(10)) Redirect" @("Location: $to") $empty $head
        }
        elseif ($path -eq '/loop') { Send-Reply $stream '302 Found' @('Location: /loop') $empty $head }
        elseif ($path -eq '/setcookie') {
            Send-Reply $stream '200 OK' @('Set-Cookie: a=1; Path=/', 'Set-Cookie: b=2; Path=/; HttpOnly', 'Set-Cookie: scoped=3; Path=/only', 'X-Multi: one', 'X-Multi: two') $empty $head
        }
        elseif ($path -eq '/cookie-redirect') {
            Send-Reply $stream '302 Found' @('Set-Cookie: hop=yes; Path=/', 'Location: /echo') $empty $head
        }
        elseif ($path -eq '/gzip') {
            $memory = New-Object IO.MemoryStream
            $gzip = New-Object IO.Compression.GZipStream($memory, [IO.Compression.CompressionMode]::Compress, $true)
            $plain = $latin1.GetBytes('compressed payload ' * 50)
            $gzip.Write($plain, 0, $plain.Length)
            $gzip.Close()
            Send-Reply $stream '200 OK' @('Content-Encoding: gzip') $memory.ToArray() $head
        }
        elseif ($path -eq '/latin1') { Send-Reply $stream '200 OK' @('Content-Type: text/plain; charset=ISO-8859-1') ([byte[]](99, 97, 102, 233)) $head }
        elseif ($path -eq '/binary') { Send-Reply $stream '200 OK' @('Content-Type: application/octet-stream') ([byte[]](0..255)) $head }
        elseif ($path -eq '/big') { Send-Reply $stream '200 OK' @() (New-Object byte[] 2097152) $head }
        elseif ($path -eq '/json') { Send-Reply $stream '200 OK' @('Content-Type: application/json') $latin1.GetBytes('{"name":"tigr","list":[1,2,3]}') $head }
        elseif ($path -eq '/slow') { Start-Sleep -Milliseconds 1500; Send-Reply $stream '200 OK' @() $empty $head }
        else { Send-Reply $stream '200 OK' @('Content-Type: text/plain; charset=utf-8') $latin1.GetBytes($text) $head }
    }
    catch { }
    finally { $client.Close() }
}
$listener.Stop()
