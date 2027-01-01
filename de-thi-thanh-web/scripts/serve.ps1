# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File serve.ps1 -Root <web folder> [-Port 8123]
param([Parameter(Mandatory)][string]$Root, [int]$Port = 8123)
$Root = (Resolve-Path -LiteralPath $Root).Path.TrimEnd('\') + '\'
$l=New-Object Net.HttpListener; $l.Prefixes.Add("http://localhost:$Port/"); $l.Start(); 'ready'
$mt=@{'.html'='text/html; charset=utf-8';'.png'='image/png';'.mp3'='audio/mpeg';'.js'='text/javascript; charset=utf-8';'.jpg'='image/jpeg';'.jpeg'='image/jpeg'}
while($l.IsListening){ $c=$l.GetContext(); try{ $p=$c.Request.Url.AbsolutePath.TrimStart('/'); if(!$p){$p='index.html'}
 $f=[IO.Path]::GetFullPath((Join-Path $root $p))
 if($f.StartsWith($root) -and (Test-Path -LiteralPath $f -PathType Leaf)){ $b=[IO.File]::ReadAllBytes($f); $c.Response.ContentType=$mt[[IO.Path]::GetExtension($f)]; $c.Response.ContentLength64=$b.Length; $c.Response.OutputStream.Write($b,0,$b.Length)}else{$c.Response.StatusCode=404} }catch{}; try{$c.Response.Close()}catch{} }
