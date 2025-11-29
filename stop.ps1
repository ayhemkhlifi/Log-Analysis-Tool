# Stop Script for Windows
# Run this script to stop all ELK services

Write-Host "================================" -ForegroundColor Green
Write-Host "Stopping ELK Log Analysis System" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""

# Check if Docker is running
Write-Host "Checking Docker..." -ForegroundColor Yellow
try {
    docker info | Out-Null
    Write-Host "✓ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker is not running" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Check if containers are running
$containersRunning = docker-compose ps -q
if (-not $containersRunning) {
    Write-Host "No containers are running" -ForegroundColor Cyan
    exit 0
}

Write-Host "Current services:" -ForegroundColor Yellow
docker-compose ps
Write-Host ""

# Ask for confirmation
$response = Read-Host "Do you want to stop all services? (y/n)"
if ($response -ne "y") {
    Write-Host "Cancelled" -ForegroundColor Yellow
    exit 0
}

Write-Host ""

# Ask about volumes
$removeVolumes = Read-Host "Remove data volumes (this will delete all logs)? (y/n)"

Write-Host ""
Write-Host "Stopping services..." -ForegroundColor Yellow

if ($removeVolumes -eq "y") {
    docker-compose down -v
    Write-Host "✓ Services stopped and volumes removed" -ForegroundColor Green
    Write-Host "⚠  All log data has been deleted" -ForegroundColor Yellow
} else {
    docker-compose down
    Write-Host "✓ Services stopped (data preserved)" -ForegroundColor Green
}

Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "Services Stopped" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""
Write-Host "To start again, run: .\setup.ps1" -ForegroundColor Cyan
Write-Host ""
