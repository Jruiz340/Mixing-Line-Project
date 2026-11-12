# Servidor local para VER (11/11/2026): sirve esta carpeta, un video del
# disco (con saltos, para poder buscar en él) y guarda en .\salida lo que la
# página manda con POST /guardar/<nombre>.png.
#   powershell -ExecutionPolicy Bypass -File servidor.ps1 "<ruta del video>"
# Página: http://localhost:8766/hojas.html?ini=0&fin=120&n=24&cols=6&nombre=hoja1
param([string]$video = "")
$root = $PSScriptRoot
$out = Join-Path $root "salida"
New-Item -ItemType Directory -Force $out | Out-Null
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:8766/")
$l.Start()
Write-Output "listo en http://localhost:8766/"
while ($l.IsListening) {
	$c = $l.GetContext()
	$req = $c.Request; $res = $c.Response
	try {
		$path = [Uri]::UnescapeDataString($req.Url.AbsolutePath.TrimStart('/'))
		if ($req.HttpMethod -eq "POST" -and $path.StartsWith("guardar/")) {
			$name = [IO.Path]::GetFileName($path.Substring(8))
			$ms = New-Object IO.MemoryStream
			$req.InputStream.CopyTo($ms)
			[IO.File]::WriteAllBytes((Join-Path $out $name), $ms.ToArray())
			$b = [Text.Encoding]::UTF8.GetBytes("ok " + $ms.Length)
			$res.OutputStream.Write($b, 0, $b.Length)
		} elseif ($path -eq "video") {
			$fs = [IO.File]::Open($video, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
			try {
				$total = $fs.Length
				$from = 0; $to = $total - 1
				$range = $req.Headers["Range"]
				if ($range -and $range -match "bytes=(\d+)-(\d*)") {
					$from = [int64]$Matches[1]
					if ($Matches[2] -ne "") { $to = [int64]$Matches[2] }
				}
				$max = 4MB
				if ($to - $from + 1 -gt $max) { $to = $from + $max - 1 }
				$len = [int]($to - $from + 1)
				$res.StatusCode = 206
				$res.ContentType = "video/mp4"
				$res.AddHeader("Accept-Ranges", "bytes")
				$res.AddHeader("Content-Range", "bytes $from-$to/$total")
				$res.ContentLength64 = $len
				$buf = New-Object byte[] $len
				$fs.Position = $from
				$read = 0
				while ($read -lt $len) { $n = $fs.Read($buf, $read, $len - $read); if ($n -le 0) { break }; $read += $n }
				$res.OutputStream.Write($buf, 0, $read)
			} finally { $fs.Close() }
		} else {
			if ($path -eq "") { $path = "hojas.html" }
			$f = Join-Path $root $path
			if (Test-Path $f -PathType Leaf) {
				$b = [IO.File]::ReadAllBytes($f)
				if ($f.EndsWith(".html")) { $res.ContentType = "text/html; charset=utf-8" } elseif ($f.EndsWith(".png")) { $res.ContentType = "image/png" } elseif ($f.EndsWith(".js")) { $res.ContentType = "text/javascript" } elseif ($f.EndsWith(".json")) { $res.ContentType = "application/json" }
			} else { $res.StatusCode = 404; $b = [Text.Encoding]::UTF8.GetBytes("no") }
			$res.OutputStream.Write($b, 0, $b.Length)
		}
	} catch { Write-Output "error $_" }
	try { $res.Close() } catch {}
}
