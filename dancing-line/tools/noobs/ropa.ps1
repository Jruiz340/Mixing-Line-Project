# Dibuja las camisas y pantalones de los noobs (21/11/2026) en la plantilla R6
# de Roblox (585 x 559), a partir de assets/noobs/ropa.json (lo escribe
# tools/noobs/ropa_json.luau). Salida: assets/noobs/ropa/<zona>_<n>_camisa.png
# y _pantalon.png. Tela con grano, sombras en los lados, costuras y detalles.
#   powershell -ExecutionPolicy Bypass -File tools/noobs/ropa.ps1
Add-Type -AssemblyName System.Drawing
$base = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$json = Get-Content -Raw -Path (Join-Path $base "assets/noobs/ropa.json") | ConvertFrom-Json
$out = Join-Path $base "assets/noobs/ropa"
New-Item -ItemType Directory -Force -Path $out | Out-Null

# Las caras de la plantilla: torso (T), brazo/pierna derecho (RA), izquierdo (LA)
$T = @{ U = @(231, 8, 128, 64); F = @(231, 74, 128, 128); R = @(165, 74, 64, 128); B = @(427, 74, 128, 128); L = @(361, 74, 64, 128); D = @(231, 204, 128, 64) }
$RA = @{ U = @(217, 289, 64, 64); F = @(217, 355, 64, 128); I = @(151, 355, 64, 128); B = @(85, 355, 64, 128); O = @(19, 355, 64, 128); D = @(217, 485, 64, 64) }
$LA = @{ U = @(308, 289, 64, 64); F = @(308, 355, 64, 128); I = @(374, 355, 64, 128); B = @(440, 355, 64, 128); O = @(506, 355, 64, 128); D = @(308, 485, 64, 64) }
$ARMS = @($RA, $LA)

function C($a, $alpha) { if ($null -eq $alpha) { $alpha = 255 }; return [System.Drawing.Color]::FromArgb($alpha, [int]$a[0], [int]$a[1], [int]$a[2]) }
function Mix($a, $f) { return @([math]::Min(255, [math]::Max(0, $a[0] * $f)), [math]::Min(255, [math]::Max(0, $a[1] * $f)), [math]::Min(255, [math]::Max(0, $a[2] * $f))) }
function Box($g, $col, $x, $y, $w, $h) { $b = New-Object System.Drawing.SolidBrush $col; $g.FillRectangle($b, [int]$x, [int]$y, [int]$w, [int]$h); $b.Dispose() }
function FillR($g, $col, $r) { Box $g $col $r[0] $r[1] $r[2] $r[3] }

# El grano de la tela: una capa de puntitos claros y oscuros (una vez)
$rng = New-Object System.Random 42
$grano = New-Object System.Drawing.Bitmap 585, 559, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$gg = [System.Drawing.Graphics]::FromImage($grano)
for ($y = 0; $y -lt 559; $y += 3) {
  for ($x = 0; $x -lt 585; $x += 3) {
    $v = $rng.Next(0, 100)
    if ($v -lt 22) { Box $gg ([System.Drawing.Color]::FromArgb(16, 0, 0, 0)) $x $y 3 3 }
    elseif ($v -gt 80) { Box $gg ([System.Drawing.Color]::FromArgb(14, 255, 255, 255)) $x $y 3 3 }
  }
}
$gg.Dispose()

function Caras($g, $r, $col) { foreach ($k in $r.Keys) { FillR $g $col $r[$k] } }
function Sombras($g) {
  foreach ($k in @("R", "L")) { FillR $g ([System.Drawing.Color]::FromArgb(30, 0, 0, 0)) $T[$k] }
  FillR $g ([System.Drawing.Color]::FromArgb(18, 0, 0, 0)) $T["B"]
  FillR $g ([System.Drawing.Color]::FromArgb(22, 255, 255, 255)) $T["U"]
  foreach ($a in $ARMS) {
    foreach ($k in @("O", "I")) { FillR $g ([System.Drawing.Color]::FromArgb(28, 0, 0, 0)) $a[$k] }
    FillR $g ([System.Drawing.Color]::FromArgb(16, 0, 0, 0)) $a["B"]
  }
}
# Cuadros o rayas sobre unas caras
function Dibujo($g, $caras, $pat, $acc) {
  foreach ($r in $caras) {
    if ($pat -eq "cuadros") {
      for ($i = 6; $i -lt $r[2]; $i += 22) { Box $g (C $acc 95) ($r[0] + $i) $r[1] 7 $r[3] }
      for ($j = 6; $j -lt $r[3]; $j += 22) { Box $g (C $acc 95) $r[0] ($r[1] + $j) $r[2] 7 }
      for ($i = 15; $i -lt $r[2]; $i += 22) { Box $g (C (Mix $acc 1.6) 50) ($r[0] + $i) $r[1] 2 $r[3] }
    } elseif ($pat -eq "rayas") {
      for ($j = 4; $j -lt $r[3]; $j += 24) { Box $g (C $acc 120) $r[0] ($r[1] + $j) $r[2] 8 }
    }
  }
}
function TodasCamisa() { $l = @(); foreach ($k in $T.Keys) { $l += , $T[$k] }; foreach ($a in $ARMS) { foreach ($k in $a.Keys) { $l += , $a[$k] } }; return $l }

foreach ($traje in $json.trajes) {
  $piel = $json.piel
  $c = $traje.c; $a = $traje.a; $p = $traje.p
  $mano = $piel; if ($traje.mano) { $mano = $traje.mano }
  $over = @($traje.over); $pover = @($traje.pover)

  # ---------------- LA CAMISA ----------------
  $bmp = New-Object System.Drawing.Bitmap 585, 559, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0))
  Caras $g $T (C $c)
  foreach ($arm in $ARMS) { Caras $g $arm (C $c) }
  Dibujo $g (TodasCamisa) $traje.pat $a
  # mangas: cortas (piel debajo) o largas (puño y mano)
  foreach ($arm in $ARMS) {
    foreach ($k in @("F", "B", "I", "O")) {
      $r = $arm[$k]
      if ($traje.s -eq "corto") {
        Box $g (C $piel) $r[0] ($r[1] + 46) $r[2] ($r[3] - 46)
        Box $g (C (Mix $c 0.72)) $r[0] ($r[1] + 40) $r[2] 6
      } else {
        Box $g (C (Mix $c 0.75)) $r[0] ($r[1] + 100) $r[2] 10
        Box $g (C $mano) $r[0] ($r[1] + 110) $r[2] 18
      }
    }
    FillR $g (C $(if ($traje.s -eq "corto") { $piel } else { $mano })) $arm["D"]
  }
  $F = $T["F"]; $Bk = $T["B"]
  foreach ($o in $over) {
    switch ($o) {
      "peto" {
        Box $g (C $p) ($F[0] + 18) ($F[1] + 46) 92 82
        Box $g (C (Mix $p 0.8)) ($F[0] + 18) ($F[1] + 46) 92 4
        Box $g (C $p) ($F[0] + 24) $F[1] 14 50
        Box $g (C $p) ($F[0] + 90) $F[1] 14 50
        Box $g (C (Mix $p 1.5)) ($F[0] + 27) ($F[1] + 44) 8 8
        Box $g (C (Mix $p 1.5)) ($F[0] + 93) ($F[1] + 44) 8 8
        Box $g (C (Mix $p 0.82)) ($F[0] + 46) ($F[1] + 62) 36 26
        Box $g (C $p) ($Bk[0] + 24) $Bk[1] 14 128
        Box $g (C $p) ($Bk[0] + 90) $Bk[1] 14 128
        Box $g (C $p) ($Bk[0] + 18) ($Bk[1] + 84) 92 44
        foreach ($k in @("R", "L")) { $r = $T[$k]; Box $g (C $p) $r[0] ($r[1] + 84) $r[2] 44 }
      }
      "tirantes" {
        foreach ($r in @($F, $Bk)) { Box $g (C $p) ($r[0] + 28) $r[1] 10 $r[3]; Box $g (C $p) ($r[0] + 90) $r[1] 10 $r[3] }
        Box $g (C (Mix $p 1.5)) ($F[0] + 29) ($F[1] + 70) 8 8; Box $g (C (Mix $p 1.5)) ($F[0] + 91) ($F[1] + 70) 8 8
      }
      "chaleco" {
        Box $g (C $a) $F[0] $F[1] 46 128
        Box $g (C $a) ($F[0] + 82) $F[1] 46 128
        Box $g (C (Mix $a 0.75)) ($F[0] + 44) $F[1] 3 128
        Box $g (C (Mix $a 0.75)) ($F[0] + 82) $F[1] 3 128
        for ($j = 26; $j -lt 120; $j += 26) { Box $g (C (Mix $a 1.6)) ($F[0] + 36) ($F[1] + $j) 6 6 }
        Box $g (C (Mix $a 0.85)) ($F[0] + 10) ($F[1] + 70) 24 4
        Box $g (C (Mix $a 0.85)) ($F[0] + 94) ($F[1] + 70) 24 4
        FillR $g (C $a) $Bk
        foreach ($k in @("R", "L")) { FillR $g (C $a) $T[$k] }
        Box $g (C (Mix $a 0.8)) ($Bk[0] + 20) ($Bk[1] + 90) 88 6
      }
      "botones" {
        Box $g (C (Mix $c 0.7)) ($F[0] + 63) $F[1] 2 128
        for ($j = 16; $j -lt 124; $j += 22) { Box $g (C (Mix $a 0.9)) ($F[0] + 60) ($F[1] + $j) 8 8; Box $g (C (Mix $a 1.4)) ($F[0] + 62) ($F[1] + $j + 2) 3 3 }
      }
      "bolsillos" {
        foreach ($x in @(14, 84)) {
          Box $g (C (Mix $c 0.82)) ($F[0] + $x) ($F[1] + 28) 30 26
          Box $g (C (Mix $c 0.68)) ($F[0] + $x) ($F[1] + 28) 30 7
          Box $g (C (Mix $a 1.2)) ($F[0] + $x + 12) ($F[1] + 30) 6 6
        }
      }
      "cuello" {
        $col = C (Mix $c 0.7)
        $pts = @((New-Object System.Drawing.Point(($F[0] + 36), $F[1])), (New-Object System.Drawing.Point(($F[0] + 64), ($F[1] + 30))), (New-Object System.Drawing.Point(($F[0] + 92), $F[1])))
        $b = New-Object System.Drawing.SolidBrush $col; $g.FillPolygon($b, $pts); $b.Dispose()
        $pts2 = @((New-Object System.Drawing.Point(($F[0] + 46), $F[1])), (New-Object System.Drawing.Point(($F[0] + 64), ($F[1] + 20))), (New-Object System.Drawing.Point(($F[0] + 82), $F[1])))
        $b = New-Object System.Drawing.SolidBrush (C $piel); $g.FillPolygon($b, $pts2); $b.Dispose()
      }
      "faja" {
        foreach ($k in @("F", "B", "R", "L")) { $r = $T[$k]; Box $g (C $a) $r[0] ($r[1] + 80) $r[2] 22; Box $g (C (Mix $a 0.8)) $r[0] ($r[1] + 80) $r[2] 3 }
        Box $g (C (Mix $a 0.85)) ($F[0] + 92) ($F[1] + 96) 14 26
      }
      "kimono" {
        $pen = New-Object System.Drawing.Pen ((C (Mix $c 0.6))), 10
        $g.DrawLine($pen, ($F[0] + 30), $F[1], ($F[0] + 92), ($F[1] + 82)); $pen.Dispose()
        $pen = New-Object System.Drawing.Pen ((C $a)), 6
        $g.DrawLine($pen, ($F[0] + 22), $F[1], ($F[0] + 84), ($F[1] + 82)); $pen.Dispose()
        foreach ($arm in $ARMS) { foreach ($k in @("F", "B", "I", "O")) { $r = $arm[$k]; Box $g (C $a) $r[0] ($r[1] + 92) $r[2] 8 } }
      }
      "parka" {
        foreach ($r in (TodasCamisa)) { for ($j = 20; $j -lt $r[3]; $j += 22) { Box $g (C (Mix $c 0.78)) $r[0] ($r[1] + $j) $r[2] 3 } }
        Box $g (C (Mix $c 1.35)) ($F[0] + 62) $F[1] 4 128
        foreach ($k in @("F", "B", "R", "L")) { $r = $T[$k]; Box $g (C @(236, 232, 224)) $r[0] $r[1] $r[2] 14; Box $g (C @(214, 208, 198)) $r[0] ($r[1] + 14) $r[2] 3 }
      }
      "poncho" {
        foreach ($k in @("F", "B", "R", "L")) {
          $r = $T[$k]; Box $g (C $a) $r[0] $r[1] $r[2] 70
          for ($i = 0; $i -lt $r[2]; $i += 16) {
            $pts = @((New-Object System.Drawing.Point(($r[0] + $i), ($r[1] + 40))), (New-Object System.Drawing.Point(($r[0] + $i + 8), ($r[1] + 30))), (New-Object System.Drawing.Point(($r[0] + $i + 16), ($r[1] + 40))))
            $b = New-Object System.Drawing.SolidBrush (C $c); $g.FillPolygon($b, $pts); $b.Dispose()
          }
          Box $g (C (Mix $a 0.7)) $r[0] ($r[1] + 66) $r[2] 4
        }
        foreach ($arm in $ARMS) { foreach ($k in @("F", "B", "I", "O", "U")) { $r = $arm[$k]; Box $g (C $a) $r[0] $r[1] $r[2] 30 } }
      }
      "bufanda" {
        foreach ($k in @("F", "B", "R", "L")) { $r = $T[$k]; Box $g (C $a) $r[0] $r[1] $r[2] 18; Box $g (C (Mix $a 0.8)) $r[0] ($r[1] + 6) $r[2] 3 }
        Box $g (C $a) ($F[0] + 84) ($F[1] + 18) 18 46
        Box $g (C (Mix $a 0.8)) ($F[0] + 84) ($F[1] + 56) 18 3
      }
    }
  }
  if ($pover -contains "cinturon") {
    foreach ($k in @("F", "B", "R", "L")) { $r = $T[$k]; Box $g (C @(70, 50, 36)) $r[0] ($r[1] + 114) $r[2] 12 }
    Box $g (C @(196, 166, 92)) ($F[0] + 56) ($F[1] + 113) 16 14
    Box $g (C @(70, 50, 36)) ($F[0] + 60) ($F[1] + 117) 8 6
  }
  Sombras $g
  $g.DrawImage($grano, 0, 0)
  $g.Dispose()
  $bmp.Save((Join-Path $out ($traje.nombre + "_camisa.png")), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()

  # ---------------- EL PANTALÓN ----------------
  $bmp = New-Object System.Drawing.Bitmap 585, 559, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0))
  $pc = $p; if ($pover -contains "tunica") { $pc = $c }
  Caras $g $T (C $pc)
  foreach ($leg in $ARMS) { Caras $g $leg (C $pc) }
  foreach ($leg in $ARMS) {
    # la costura de fuera y la del medio
    Box $g (C (Mix $pc 0.8)) ($leg["O"][0] + 31) $leg["O"][1] 2 128
    Box $g (C (Mix $pc 0.85)) ($leg["F"][0] + 31) ($leg["F"][1] + 10) 2 100
    if ($pover -contains "tunica") {
      foreach ($k in @("F", "B", "I", "O")) { $r = $leg[$k]; Box $g (C (Mix $pc 0.78)) $r[0] ($r[1] + 92) $r[2] 6 }
    }
    if ($pover -contains "rodilleras") { Box $g (C (Mix $pc 0.78)) ($leg["F"][0] + 14) ($leg["F"][1] + 54) 36 26; Box $g (C (Mix $pc 0.65)) ($leg["F"][0] + 14) ($leg["F"][1] + 54) 36 3 }
    if ($pover -contains "bolsillos") { Box $g (C (Mix $pc 0.82)) ($leg["O"][0] + 14) ($leg["O"][1] + 40) 36 30; Box $g (C (Mix $pc 0.68)) ($leg["O"][0] + 14) ($leg["O"][1] + 40) 36 7 }
    if ($pover -contains "botas") {
      foreach ($k in @("F", "B", "I", "O")) { $r = $leg[$k]; Box $g (C @(66, 48, 38)) $r[0] ($r[1] + 92) $r[2] 36; Box $g (C @(92, 68, 52)) $r[0] ($r[1] + 92) $r[2] 6; Box $g (C @(44, 34, 28)) $r[0] ($r[1] + 120) $r[2] 8 }
      FillR $g (C @(44, 34, 28)) $leg["D"]
    }
  }
  foreach ($k in @("R", "L")) { FillR $g ([System.Drawing.Color]::FromArgb(30, 0, 0, 0)) $T[$k] }
  foreach ($leg in $ARMS) { foreach ($k in @("O", "I")) { FillR $g ([System.Drawing.Color]::FromArgb(28, 0, 0, 0)) $leg[$k] }; FillR $g ([System.Drawing.Color]::FromArgb(16, 0, 0, 0)) $leg["B"] }
  $g.DrawImage($grano, 0, 0)
  $g.Dispose()
  $bmp.Save((Join-Path $out ($traje.nombre + "_pantalon.png")), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}
"ok " + $json.trajes.Count
