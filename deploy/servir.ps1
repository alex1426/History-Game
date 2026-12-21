# Sirve la carpeta build/web en http://127.0.0.1:8080
# Uso:  powershell -File deploy/servir.ps1

$root = Split-Path -Parent $PSScriptRoot
$dir = Join-Path $root "build\web"
if (-not (Test-Path (Join-Path $dir "index.html"))) {
    Write-Host "Primero exporta el juego desde Godot: Proyecto > Exportar > Web > Exportar proyecto"
    Write-Host "Debe quedar el archivo: build\web\index.html"
    exit 1
}
Set-Location $dir
Write-Host "Abre el navegador en  http://127.0.0.1:8080"
python -m http.server 8080
