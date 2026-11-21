param([string]$Dir, [int]$Port = 8765, [int]$Seconds = 600)
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
$end = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $end) {
  $ctx = $l.GetContextAsync()
  while (-not $ctx.IsCompleted -and (Get-Date) -lt $end) { Start-Sleep -Milliseconds 100 }
  if (-not $ctx.IsCompleted) { break }
  $c = $ctx.Result
  $name = [System.IO.Path]::GetFileName($c.Request.Url.LocalPath)
  $file = Join-Path $Dir $name
  if (Test-Path $file) {
    $bytes = [System.IO.File]::ReadAllBytes($file)
    $c.Response.ContentType = "image/png"
    $c.Response.ContentLength64 = $bytes.Length
    $c.Response.OutputStream.Write($bytes, 0, $bytes.Length)
  } else { $c.Response.StatusCode = 404 }
  $c.Response.Close()
}
$l.Stop()
