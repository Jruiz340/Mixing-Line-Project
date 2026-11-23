# Las caras de los noobs (22/11/2026): expresiones que conservan la sonrisa
# (el dueño: "expresiones diferentes, pero conservando la sonrisa feliz, una
# expresión a veces respecto a lo que estén haciendo"). Dibuja PNG de 256x256
# con fondo transparente en assets/noobs/caras/, al estilo de la cara clásica
# (trazo negro fino). Se suben con upload_image y los ids van a RopaNoob.CARAS.
Add-Type -AssemblyName System.Drawing
$dir = Join-Path $PSScriptRoot "..\..\assets\noobs\caras"
New-Item -ItemType Directory -Force $dir | Out-Null

function Nueva { $b = New-Object System.Drawing.Bitmap 256, 256; $g = [System.Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.Clear([System.Drawing.Color]::Transparent); return @($b, $g) }
$negro = [System.Drawing.Color]::FromArgb(255, 22, 20, 20)
function Lapiz($w) { $p = New-Object System.Drawing.Pen $negro, $w; $p.StartCap = 'Round'; $p.EndCap = 'Round'; return $p }
$relleno = New-Object System.Drawing.SolidBrush $negro
$blanco = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 250, 248, 240))
$rosa = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(110, 230, 120, 110))
$lengua = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 200, 90, 90))

# ojos y bocas
function OjosNormales($g) { $g.FillEllipse($relleno, 92, 88, 16, 30); $g.FillEllipse($relleno, 148, 88, 16, 30) }
function OjosCerrados($g) { $p = Lapiz 7; $g.DrawArc($p, 86, 92, 28, 22, 200, 140); $g.DrawArc($p, 142, 92, 28, 22, 200, 140) }
function OjosConcentrados($g) {
	$g.FillEllipse($relleno, 92, 96, 16, 20); $g.FillEllipse($relleno, 148, 96, 16, 20)
	# cejas un poco alzadas por fuera y rectas (concentrado pero contento; antes, hacia el centro, parecía enfadado)
	$p = Lapiz 5; $g.DrawArc($p, 86, 80, 28, 14, 200, 140); $g.DrawArc($p, 142, 80, 28, 14, 200, 140)
}
function OjosSonadores($g) {
	$g.FillPie($relleno, 90, 92, 20, 26, 0, 180); $g.FillPie($relleno, 146, 92, 20, 26, 0, 180)
	$p = Lapiz 5; $g.DrawLine($p, 88, 104, 112, 104); $g.DrawLine($p, 144, 104, 168, 104)
}
function Guino($g) { $g.FillEllipse($relleno, 92, 88, 16, 30); $p = Lapiz 7; $g.DrawArc($p, 142, 96, 28, 18, 200, 140) }
function Sonrisa($g) { $p = Lapiz 7; $g.DrawArc($p, 84, 120, 88, 56, 20, 140) }
function SonrisaGrande($g) { $p = Lapiz 7; $g.DrawArc($p, 80, 112, 96, 66, 15, 150) }
function Risa($g) {
	$path = New-Object System.Drawing.Drawing2D.GraphicsPath
	$path.AddArc(86, 120, 84, 60, 0, 180); $path.CloseFigure()
	$g.FillPath($relleno, $path)
	$g.FillEllipse($lengua, 112, 156, 32, 20)
}
function Dientes($g) {
	$path = New-Object System.Drawing.Drawing2D.GraphicsPath
	$path.AddArc(86, 124, 84, 50, 0, 180); $path.CloseFigure()
	$g.FillPath($relleno, $path)
	$g.FillRectangle($blanco, 96, 149, 64, 10)
	$p = Lapiz 3; foreach ($x in 112, 128, 144) { $g.DrawLine($p, $x, 149, $x, 159) }
}
function Mejillas($g) { $g.FillEllipse($rosa, 66, 120, 30, 18); $g.FillEllipse($rosa, 160, 120, 30, 18) }

$caras = [ordered]@{
	gusto      = { param($g) OjosCerrados $g; SonrisaGrande $g }
	concentrado = { param($g) OjosConcentrados $g; Sonrisa $g }
	risa       = { param($g) OjosNormales $g; Risa $g }
	guino      = { param($g) Guino $g; SonrisaGrande $g }
	sonrojado  = { param($g) OjosNormales $g; Sonrisa $g; Mejillas $g }
	esfuerzo   = { param($g) OjosCerrados $g; Dientes $g; Mejillas $g }
	sonador    = { param($g) OjosSonadores $g; Sonrisa $g }
	carcajada  = { param($g) OjosCerrados $g; Risa $g; Mejillas $g }
}
foreach ($k in $caras.Keys) {
	$bg = Nueva; $b = $bg[0]; $g = $bg[1]
	& $caras[$k] $g
	$b.Save((Join-Path $dir "$k.png"), [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose(); $b.Dispose()
}
"ok $($caras.Count) caras en $dir"
