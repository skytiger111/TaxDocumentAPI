# Tax Document API Deployment Script
# Run this from an Administrator PowerShell prompt

$publishPath = "C:\TaxDocumentAPI_Deploy"
$serviceName = "TaxDocumentAPI"

Write-Host ">>> 1. Publishing application..." -ForegroundColor Cyan
dotnet publish -c Release -o $publishPath

Write-Host "`n>>> 2. Ensuring directories exist..." -ForegroundColor Cyan
if (!(Test-Path "$publishPath\taxdata")) { New-Item -Path "$publishPath\taxdata" -ItemType Directory }
if (!(Test-Path "$publishPath\logs")) { New-Item -Path "$publishPath\logs" -ItemType Directory }

Write-Host "`n>>> 3. Managing Windows Service..." -ForegroundColor Cyan
$service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

if ($service) {
    Write-Host "Stopping existing service..."
    Stop-Service -Name $serviceName
    # Wait for stop
    Start-Sleep -Seconds 2
} else {
    Write-Host "Creating new service..."
    sc.exe create $serviceName binPath= "$publishPath\TaxDocumentAPI.exe" start= auto
}

Write-Host "`n>>> 4. Starting service..." -ForegroundColor Cyan
Start-Service -Name $serviceName

Write-Host "`n==========================================" -ForegroundColor Green
Write-Host "Deployment Complete!" -ForegroundColor Green
Write-Host "Service: $serviceName"
Write-Host "Location: $publishPath"
Write-Host "API Check: http://localhost:5000/api/taxdocument/health"
Write-Host "==========================================" -ForegroundColor Green
