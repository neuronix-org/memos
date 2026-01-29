# Simple MySQL start script - no password prompt
# Usage: .\start-mysql-simple.ps1 -Password 'yourpassword'
# Or: .\start-mysql-simple.ps1 (uses empty password)

param(
    [string]$Password = "rgi"
)

Write-Host ""
Write-Host "=== Start Memos with MySQL ===" -ForegroundColor Cyan
Write-Host ""

$MySQLHost = "localhost"
$MySQLPort = "3306"
$MySQLUser = "root"
$MySQLDatabase = "memos"

# Build DSN
if ([string]::IsNullOrEmpty($Password)) {
    $dsn = "${MySQLUser}@tcp(${MySQLHost}:${MySQLPort})/${MySQLDatabase}?multiStatements=true&charset=utf8mb4"
    Write-Host "Using MySQL with empty password" -ForegroundColor Yellow
} else {
    $dsn = "${MySQLUser}:${Password}@tcp(${MySQLHost}:${MySQLPort})/${MySQLDatabase}?multiStatements=true&charset=utf8mb4"
    Write-Host "Using MySQL with password" -ForegroundColor Green
}

Write-Host "  Database: $MySQLDatabase on ${MySQLHost}:${MySQLPort}" -ForegroundColor Cyan
Write-Host ""

# Stop existing servers
Write-Host "Stopping existing servers..." -ForegroundColor Yellow
Get-Process | Where-Object {$_.ProcessName -eq "go" -or $_.ProcessName -eq "node"} | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

# Start backend with MySQL
Write-Host "Starting backend with MySQL..." -ForegroundColor Green
Write-Host ""

$backendScript = @"
Set-Location '$PSScriptRoot'
Write-Host 'Backend Server (MySQL) - Port 8081' -ForegroundColor Cyan
go run ./cmd/memos --mode dev --port 8081 --driver mysql --dsn '$dsn'
"@

Start-Process powershell -ArgumentList "-NoExit", "-Command", $backendScript

Start-Sleep -Seconds 5

# Start frontend
Write-Host "Starting frontend..." -ForegroundColor Green
Write-Host ""

$frontendScript = @"
Set-Location '$PSScriptRoot\web'
Write-Host 'Frontend Server - Port 3001' -ForegroundColor Cyan
pnpm dev
"@

Start-Process powershell -ArgumentList "-NoExit", "-Command", $frontendScript

Start-Sleep -Seconds 5

Write-Host ""
Write-Host "=== Servers Started ===" -ForegroundColor Green
Write-Host ""
Write-Host "Backend: http://localhost:8081 (MySQL)" -ForegroundColor Cyan
Write-Host "Frontend: http://localhost:3001" -ForegroundColor Cyan
Write-Host ""
Write-Host "Access: http://localhost:3001" -ForegroundColor Yellow
Write-Host ""
Write-Host "Note: The backend will automatically:" -ForegroundColor Yellow
Write-Host "  - Connect to MySQL" -ForegroundColor Gray
Write-Host "  - Create database if needed" -ForegroundColor Gray
Write-Host "  - Run migrations" -ForegroundColor Gray
Write-Host "  - Initialize schema" -ForegroundColor Gray
Write-Host ""
