param(
  [string]$OutputDir = ".\backups"
)

$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $OutputDir "tickettimestamp-$timestamp.sql"

Write-Host "Erstelle DB-Dump nach $file"

docker compose -f .\docker-compose.yml exec -T db pg_dump -U $env:POSTGRES_USER -d $env:POSTGRES_DB > $file

Write-Host "Kopiere app-data (uploads/logs) nach $OutputDir\app-data-$timestamp"
docker cp tickettimestamp-api:/data (Join-Path $OutputDir "app-data-$timestamp") | Out-Null

Write-Host "Fertig."


