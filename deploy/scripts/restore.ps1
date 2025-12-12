param(
  [Parameter(Mandatory=$true)][string]$DumpFile
)

$ErrorActionPreference = "Stop"

if (!(Test-Path $DumpFile)) {
  throw "DumpFile nicht gefunden: $DumpFile"
}

Write-Host "Stelle DB wieder her aus $DumpFile"

Get-Content $DumpFile | docker compose -f .\docker-compose.yml exec -T db psql -U $env:POSTGRES_USER -d $env:POSTGRES_DB

Write-Host "Fertig."


