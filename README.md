# TicketTimestamp (On-Premise) – Projekt- & Aufgabenverwaltung

**Ziel:** Lokal (LAN/offline) selbst-hostbar auf Windows Server, erreichbar per Browser über `IP:PORT`.

## Repo-Struktur

- `backend/` – ASP.NET Core 8 (Clean Architecture: Api/Application/Domain/Infrastructure)
- `frontend/` – React + TypeScript + Vite (UI via Tailwind, State via React Query)
- `deploy/` – Docker Compose, Dockerfiles, nginx config, Backup/Restore-Skripte

## Voraussetzungen (empfohlen)

- **Windows Server** (oder Windows 10/11) mit **Docker Desktop/Engine** (Linux Containers)
- **Git**

> Hinweis: In manchen Umgebungen werden Dateien, die `.env` im Namen tragen, durch Security/Policies blockiert.  
> Deshalb liegt die Vorlage als `deploy/env.example` vor. Du kannst sie nach `deploy/.env` kopieren.

## Quickstart (Variante A – Docker Compose, empfohlen)

### 1) Konfiguration

In PowerShell:

```powershell
cd "C:\pfad\zu\TicketTImestamp\deploy"
Copy-Item .\env.example .\.env
notepad .\.env
```

**Wichtige Variablen in `deploy/.env`:**

- `API_HTTP_PORT` (Standard: `8080`)
- `WEB_HTTP_PORT` (Standard: `8081`)
- `POSTGRES_PASSWORD` (ändern!)
- `JWT_SECRET` (ändern! mindestens 32 Zeichen)
- `SEED_ADMIN_PASSWORD` (ändern! initial)
- `ALLOWED_ORIGINS` (für CORS, z.B. `http://localhost:8081,http://192.168.0.10:8081`)

### 2) Start

```powershell
cd "C:\pfad\zu\TicketTImestamp\deploy"
docker compose up -d --build
```

### 3) Zugriff

- **Web UI:** `http://<server-ip>:WEB_HTTP_PORT` (Standard `http://<server-ip>:8081`)
- **API/Swagger:** `http://<server-ip>:API_HTTP_PORT/swagger` (Standard `http://<server-ip>:8080/swagger`)

### 4) Datenpersistenz (Volumes)

`docker compose` legt zwei Volumes an:

- `db-data` – PostgreSQL Daten
- `app-data` – App-Daten unter `/data` (Uploads/Logs)

## Backup / Restore (Docker Compose)

### Backup

```powershell
cd "C:\pfad\zu\TicketTImestamp\deploy"
.\scripts\backup.ps1 -OutputDir .\backups
```

Erzeugt:
- SQL Dump (`tickettimestamp-*.sql`)
- Kopie von `/data` (Uploads/Logs)

### Restore

```powershell
cd "C:\pfad\zu\TicketTImestamp\deploy"
.\scripts\restore.ps1 -DumpFile .\backups\tickettimestamp-YYYYMMDD-HHMMSS.sql
```

> Uploads/Logs werden aktuell nicht automatisch zurückkopiert (du kannst den `/data` Ordner aus dem Backup wieder in das Volume übernehmen).

## Betrieb im LAN / Firewall

- Stelle sicher, dass die Ports **`WEB_HTTP_PORT`** und **`API_HTTP_PORT`** in der Windows-Firewall freigegeben sind.
- Standardmäßig bindet die API in Docker auf **`0.0.0.0`**.

## Alternative (Variante B – ohne Docker, Windows Service)

> Diese Variante ist für „Bare-Metal“-Betrieb gedacht. Sie ist sinnvoll, wenn Docker nicht genutzt werden darf.

### Backend publish + NSSM

1) Backend publish:

```powershell
cd "C:\pfad\zu\TicketTImestamp\backend"
dotnet publish .\src\Api\Api.csproj -c Release -o .\publish
```

2) NSSM installieren (z.B. entpacken nach `C:\Tools\nssm\`)

3) Service anlegen (Beispiel):

```powershell
C:\Tools\nssm\nssm.exe install TicketTimestampApi "C:\Program Files\dotnet\dotnet.exe" "C:\pfad\zu\TicketTImestamp\backend\publish\Api.dll"
```

4) Environment Variablen setzen (z.B. über NSSM GUI → „Environment“), u.a.:

- `ASPNETCORE_URLS=http://0.0.0.0:8080`
- `ConnectionStrings__Default=Host=...;Database=...;Username=...;Password=...`
- `Jwt__Secret=...`
- `App__AllowedOrigins=http://<server-ip>:8081`

5) Service starten:

```powershell
net start TicketTimestampApi
```

### Frontend (statisch)

Optionen:
- **IIS Static Files** (empfohlen ohne Docker), oder
- **Backend static files** (wenn so konfiguriert), oder
- ein eigener Webserver.

## GitHub: Repo erstellen & pushen

1) Repo auf GitHub anlegen (leer, ohne README/.gitignore/Lizenz)
2) Remote setzen (HTTPS):

```bash
git remote add origin https://github.com/<user-oder-org>/<repo>.git
git push -u origin main
```

## Status

Dieses Repo enthält aktuell ein **Deploy- und Backend-Skeleton** (Compose/Dockerfiles/Logs/Backup-Skripte + Solution/Projektstruktur).  
Die vollständige Feature-Implementierung (API + Frontend + Tests) folgt in den nächsten Commits.


