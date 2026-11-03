# Servidor local para armar las portadas: sirve esta carpeta y guarda en
# ..\ lo que la pagina manda con POST /guardar/<nombre>.png
$root = $PSScriptRoot
$out = Split-Path $root -Parent
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:8765/")
$l.Start()
Write-Output "listo"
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
			Write-Output "guardado $name $($ms.Length)"
		} else {
			if ($path -eq "") { $path = "iconos.html" }
			$f = Join-Path $root $path
			if (-not (Test-Path $f -PathType Leaf)) { $f = Join-Path $out $path }
			if (Test-Path $f -PathType Leaf) {
				$b = [IO.File]::ReadAllBytes($f)
				if ($f.EndsWith(".html")) { $res.ContentType = "text/html; charset=utf-8" } elseif ($f.EndsWith(".png")) { $res.ContentType = "image/png" }
			} else { $res.StatusCode = 404; $b = [Text.Encoding]::UTF8.GetBytes("no") }
		}
		$res.OutputStream.Write($b, 0, $b.Length)
	} catch { Write-Output "error $_" }
	$res.Close()
}
