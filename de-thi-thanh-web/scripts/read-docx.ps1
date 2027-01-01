# Dump a .docx exam: text in reading order, image positions, underline/red/highlight marks,
# the embedded images, and one numbered contact sheet (sheet.png) to look at.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File read-docx.ps1 -Docx <file> -Out <new empty folder>
param([Parameter(Mandatory)][string]$Docx, [Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
Add-Type -AssemblyName System.IO.Compression.FileSystem, System.Drawing
if (Test-Path -LiteralPath $Out) { if (Get-ChildItem -LiteralPath $Out -Force) { throw "Out folder is not empty: $Out" } }
$Out = (New-Item -ItemType Directory -Force $Out).FullName

# Only document.xml, its rels and media are taken out, each to a flat, known name.
$zip = [IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $Docx).Path)
try {
  foreach ($e in $zip.Entries) {
    if ($e.FullName -match '^word/(document\.xml|_rels/document\.xml\.rels|media/[^/\\]+)$') {
      [IO.Compression.ZipFileExtensions]::ExtractToFile($e, (Join-Path $Out $e.Name), $true)
    }
  }
} finally { $zip.Dispose() }

$rel = @{}
([xml](Get-Content -LiteralPath "$Out\document.xml.rels" -Encoding utf8 -Raw)).Relationships.Relationship | ForEach-Object { $rel[$_.Id] = ($_.Target -split '/')[-1] }
$x = New-Object Xml.XmlDocument; $x.PreserveWhitespace = $true; $x.Load("$Out\document.xml")
$ns = New-Object Xml.XmlNamespaceManager $x.NameTable
$ns.AddNamespace('w', 'http://schemas.openxmlformats.org/wordprocessingml/2006/main')
$ns.AddNamespace('a', 'http://schemas.openxmlformats.org/drawingml/2006/main')
$ns.AddNamespace('v', 'urn:schemas-microsoft-com:vml')
$ns.AddNamespace('mc', 'http://schemas.openxmlformats.org/markup-compatibility/2006')
foreach ($f in @($x.SelectNodes('//mc:Fallback', $ns))) { [void]$f.ParentNode.RemoveChild($f) }

'Marks: [c] table cell, * list item, _x_ underlined, !x red, ^x highlighted, ~x struck through'
foreach ($p in $x.SelectNodes('//w:p', $ns)) {
  $t = ''
  foreach ($n in $p.SelectNodes('.//w:t|.//w:tab|.//w:br|.//a:blip|.//v:imagedata', $ns)) {
    switch ($n.LocalName) {
      't' {
        $rp = $n.ParentNode.SelectSingleNode('w:rPr', $ns); $m = ''; $s = $n.InnerText
        if ($rp) {
          $c = $rp.SelectSingleNode('w:color/@w:val', $ns)
          if ($c -and $c.Value -match '^(FF0000|C00000|EE0000)$') { $m += '!' }
          if ($rp.SelectSingleNode('w:highlight', $ns)) { $m += '^' }
          if ($rp.SelectSingleNode('w:strike[not(@w:val="0") and not(@w:val="false")]', $ns)) { $m += '~' }
          if ($rp.SelectSingleNode('w:u[not(@w:val="none")]', $ns)) { $s = "_${s}_" }
        }
        $t += $m + $s
      }
      'tab' { if ($n.ParentNode.LocalName -eq 'r') { $t += ' | ' } }
      'br' { $t += ' // ' }
      default { $id = ($n.Attributes | Where-Object { $_.LocalName -in 'embed', 'id' } | Select-Object -First 1).Value; $t += "{IMG $($rel[$id])}" }
    }
  }
  if (-not $t.Trim()) { continue }
  if ($p.SelectSingleNode('w:pPr/w:numPr', $ns)) { $t = '* ' + $t }
  if ($p.SelectSingleNode('ancestor::w:tc', $ns)) { $t = '[c] ' + $t }
  $t
}

$pics = @(Get-ChildItem -LiteralPath $Out -File | Where-Object { $_.Extension -match '^\.(png|jpe?g|gif|bmp)$' } | Sort-Object { [int]('0' + ($_.BaseName -replace '\D', '')) })
$other = @(Get-ChildItem -LiteralPath $Out -File | Where-Object { $_.Extension -notmatch '^\.(png|jpe?g|gif|bmp|xml|rels)$' })
if ($other) { "`nNot drawable here (convert to PNG before use): $($other.Name -join ', ')" }
if ($pics) {
  $b = New-Object Drawing.Bitmap 1500, ([int]([math]::Ceiling($pics.Count / 5) * 260))
  $g = [Drawing.Graphics]::FromImage($b); $g.Clear('White'); $font = New-Object Drawing.Font 'Arial', 14
  for ($i = 0; $i -lt $pics.Count; $i++) {
    $im = [Drawing.Image]::FromFile($pics[$i].FullName)
    $cx = ($i % 5) * 300 + 5; $cy = [int]([math]::Floor($i / 5) * 260)
    $k = [math]::Min(280 / $im.Width, 210 / $im.Height)
    $g.DrawImage($im, $cx, $cy + 35, [int]($im.Width * $k), [int]($im.Height * $k))
    $g.DrawString($pics[$i].Name, $font, [Drawing.Brushes]::Red, $cx, $cy + 5); $im.Dispose()
  }
  $b.Save("$Out\sheet.png"); $g.Dispose(); $b.Dispose()
  "`n$($pics.Count) images. Look at: $Out\sheet.png"
}
