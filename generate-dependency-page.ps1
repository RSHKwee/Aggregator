# generate-dependency-page.ps1
# Uitvoeren vanuit de root-map (waar de root pom.xml staat)
# Gebruik: powershell -ExecutionPolicy Bypass -File .\generate-dependency-page.ps1

$root = Get-Location

# Dynamisch alle submappen vinden die een pom.xml bevatten (gebruikt werkelijke mapnaam)
$modules = Get-ChildItem -Path $root -Directory |
           Where-Object { Test-Path (Join-Path $_.FullName "pom.xml") } |
           Select-Object -ExpandProperty Name |
           Sort-Object

# Verzamel alle gevonden afbeeldingen: root + elke module
$entries = @()

# Root target (Aggregator)
$rootImg = Join-Path $root "target\dependency-graph.jpg"
if (Test-Path $rootImg) {
    $entries += [PSCustomObject]@{
        Name = "Aggregator (root)"
        Path = "target/dependency-graph.jpg"
    }
} else {
    Write-Warning "Niet gevonden: target\dependency-graph.jpg"
}

# Per module
foreach ($m in $modules) {
    $img = Join-Path $root "$m\target\dependency-graph.jpg"
    if (Test-Path $img) {
        $entries += [PSCustomObject]@{
            Name = $m
            Path = "$m/target/dependency-graph.jpg"
        }
    } else {
        Write-Warning "Niet gevonden: $m\target\dependency-graph.jpg"
    }
}

# HTML genereren
$html = @"
<!DOCTYPE html>
<html lang="nl">
<head>
<meta charset="utf-8">
<title>Dependency Graphs</title>
<style>
  body { font-family: system-ui, sans-serif; margin: 2rem; background: #f5f5f5; }
  h1 { margin-bottom: 1.5rem; }
  .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(420px, 1fr)); gap: 1.5rem; }
  .card { background: #fff; border-radius: 8px; box-shadow: 0 1px 4px rgba(0,0,0,.15); padding: 1rem; }
  .card h2 { font-size: 1rem; margin: 0 0 .75rem; color: #333; }
  .card img { width: 100%; height: auto; display: block; border: 1px solid #eee; }
  .card a { display: inline-block; margin-top: .5rem; font-size: .85rem; color: #0066cc; }
</style>
</head>
<body>
<h1>Dependency Graphs</h1>
<div class="grid">
"@

foreach ($e in $entries) {
    $html += @"
  <div class="card">
    <h2>$($e.Name)</h2>
    <a href="$($e.Path)" target="_blank">
      <img src="$($e.Path)" alt="$($e.Name) dependency graph">
    </a>
    <a href="$($e.Path)" target="_blank">Open afbeelding</a>
  </div>
"@
}

$html += @"
</div>
</body>
</html>
"@

$outFile = Join-Path $root "dependency-graphs.html"
Set-Content -Path $outFile -Value $html -Encoding UTF8
Write-Host "Gegenereerd: $outFile ($($entries.Count) afbeeldingen)"