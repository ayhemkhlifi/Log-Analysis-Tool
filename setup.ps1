# Quick Setup Script for Windows
# Run this script to quickly start the ELK Log Analysis System

Write-Host "================================" -ForegroundColor Green
Write-Host "ELK Log Analysis System Setup" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""

# Check if Docker is running
Write-Host "Checking Docker..." -ForegroundColor Yellow
$dockerRunning = $false
try {
    docker info | Out-Null
    $dockerRunning = $true
    Write-Host "✓ Docker is running" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker is not running" -ForegroundColor Red
    Write-Host "Please start Docker Desktop and try again" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Check if .env file exists
if (-not (Test-Path ".env")) {
    Write-Host "Creating .env file..." -ForegroundColor Yellow
    Copy-Item ".env.example" ".env"
    Write-Host "✓ .env file created" -ForegroundColor Green
    Write-Host "  You can edit .env to customize settings" -ForegroundColor Cyan
} else {
    Write-Host "✓ .env file exists" -ForegroundColor Green
}

Write-Host ""

# Check if containers are already running
$containersRunning = docker-compose ps -q
if ($containersRunning) {
    Write-Host "Containers are already running" -ForegroundColor Cyan
    $response = Read-Host "Do you want to restart them? (y/n)"
    if ($response -eq "y") {
        Write-Host "Stopping containers..." -ForegroundColor Yellow
        docker-compose down
        Write-Host ""
    } else {
        Write-Host "Keeping existing containers running" -ForegroundColor Green
        exit 0
    }
}

# Start services
Write-Host "Starting ELK Stack..." -ForegroundColor Yellow
Write-Host "This may take 2-3 minutes on first run (downloading images)..." -ForegroundColor Cyan
Write-Host ""

docker-compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✓ Services started successfully!" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "✗ Failed to start services" -ForegroundColor Red
    Write-Host "Check the error messages above" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "Waiting for services to be ready..." -ForegroundColor Yellow
Write-Host "(This can take 1-2 minutes)" -ForegroundColor Cyan

# Wait for Elasticsearch
Write-Host ""
Write-Host "Waiting for Elasticsearch..." -ForegroundColor Yellow
$maxAttempts = 30
$attempt = 0
$esReady = $false

while (-not $esReady -and $attempt -lt $maxAttempts) {
    $attempt++
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:9200/_cluster/health" -ErrorAction SilentlyContinue
        if ($response.status -in @("yellow", "green")) {
            $esReady = $true
            Write-Host "✓ Elasticsearch is ready!" -ForegroundColor Green
        }
    } catch {
        Write-Host "  Attempt $attempt/$maxAttempts..." -ForegroundColor Cyan
        Start-Sleep -Seconds 5
    }
}

if (-not $esReady) {
    Write-Host "✗ Elasticsearch did not start in time" -ForegroundColor Red
    Write-Host "Run 'docker-compose logs elasticsearch' to see errors" -ForegroundColor Yellow
    exit 1
}

# Wait for Kibana
Write-Host ""
Write-Host "Waiting for Kibana..." -ForegroundColor Yellow
$maxAttempts = 30
$attempt = 0
$kibanaReady = $false

while (-not $kibanaReady -and $attempt -lt $maxAttempts) {
    $attempt++
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:5601/api/status" -ErrorAction SilentlyContinue
        if ($response.status.overall.level -eq "available") {
            $kibanaReady = $true
            Write-Host "✓ Kibana is ready!" -ForegroundColor Green
        }
    } catch {
        Write-Host "  Attempt $attempt/$maxAttempts..." -ForegroundColor Cyan
        Start-Sleep -Seconds 5
    }
}

if (-not $kibanaReady) {
    Write-Host "✗ Kibana did not start in time" -ForegroundColor Red
    Write-Host "Run 'docker-compose logs kibana' to see errors" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "✓ Setup Complete!" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""

# Display service status
Write-Host "Service Status:" -ForegroundColor Cyan
docker-compose ps

Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "================================" -ForegroundColor Green
Write-Host ""
Write-Host "1. Access Kibana: http://localhost:5601" -ForegroundColor Cyan
Write-Host "2. Generate test logs:" -ForegroundColor Cyan
Write-Host "   python scripts/generate-logs.py --duration 60" -ForegroundColor White
Write-Host ""
Write-Host "3. Create index pattern in Kibana:" -ForegroundColor Cyan
Write-Host "   - Go to Stack Management > Index Patterns" -ForegroundColor White
Write-Host "   - Create pattern: logs-*" -ForegroundColor White
Write-Host "   - Select time field: @timestamp" -ForegroundColor White
Write-Host ""
Write-Host "4. View logs in Discover" -ForegroundColor Cyan
Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "Useful Commands:" -ForegroundColor Yellow
Write-Host "================================" -ForegroundColor Green
Write-Host ""
Write-Host "View logs:        docker-compose logs -f" -ForegroundColor White
Write-Host "Stop services:    docker-compose down" -ForegroundColor White
Write-Host "Restart:          docker-compose restart" -ForegroundColor White
Write-Host "Check health:     curl http://localhost:9200/_cluster/health" -ForegroundColor White
Write-Host ""
Write-Host "For more info, see README.md or docs/QUICKSTART.md" -ForegroundColor Cyan
Write-Host ""
