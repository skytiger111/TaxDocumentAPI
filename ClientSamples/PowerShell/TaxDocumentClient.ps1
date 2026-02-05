#!/usr/bin/env pwsh
# Tax Document API PowerShell Client Sample

# Parameters
param(
    [string]$BaseUrl = "http://localhost:5045",
    [string]$Year = "2024",
    [string]$TaxId = "12345678",
    [string]$WhiteId = "Abc123!@Pass",
    [string]$OutputDir = "downloads"
)

# Create output directory if not exists
if (-not (Test-Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Tax Document API PowerShell Client" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Function: Health Check
function Test-ApiHealth {
    param([string]$Url)
    
    try {
        $response = Invoke-RestMethod -Uri "$Url/api/taxdocument/health" -Method Get -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

# Function: Download Document
function Get-TaxDocument {
    param(
        [string]$Url,
        [string]$Year,
        [string]$TaxId,
        [string]$WhiteId,
        [string]$OutputPath
    )
    
    # URL encode the WhiteId to handle special characters
    $encodedWhiteId = [System.Web.HttpUtility]::UrlEncode($WhiteId)
    
    $apiUrl = "$Url/api/taxdocument/$Year/$TaxId/$encodedWhiteId"
    Write-Host "Requesting: $apiUrl" -ForegroundColor Gray
    
    try {
        # Send request
        Invoke-WebRequest -Uri $apiUrl -OutFile $OutputPath -ErrorAction Stop
        
        # Check file
        $fileInfo = Get-Item $OutputPath
        Write-Host "SUCCESS: Document downloaded" -ForegroundColor Green
        Write-Host "   File Path: $OutputPath" -ForegroundColor Gray
        Write-Host "   File Size: $($fileInfo.Length) bytes" -ForegroundColor Gray
        return $true
        
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.Value__
        
        # Parse error message
        if ($_.ErrorDetails) {
            $error = $_.ErrorDetails.Message | ConvertFrom-Json
            Write-Host "FAILED: Request failed (HTTP $statusCode)" -ForegroundColor Red
            Write-Host "   Error Message: $($error.message)" -ForegroundColor Gray
            Write-Host "   Error Code: $($error.errorCode)" -ForegroundColor Gray
        } else {
            Write-Host "FAILED: Request failed - $($_.Exception.Message)" -ForegroundColor Red
        }
        return $false
    }
}

# 1. Health Check
Write-Host ">>> Test 1: Health Check" -ForegroundColor Yellow
$isHealthy = Test-ApiHealth -Url $BaseUrl
if ($isHealthy) {
    Write-Host "SUCCESS: API service is healthy" -ForegroundColor Green
} else {
    Write-Host "FAILED: API service is not responding" -ForegroundColor Red
    Write-Host "Please check if API is running at $BaseUrl" -ForegroundColor Yellow
    exit 1
}
Write-Host ""

# 2. Success Case
Write-Host ">>> Test 2: Download Document (Valid WhiteId)" -ForegroundColor Yellow
Get-TaxDocument -Url $BaseUrl -Year "2024" -TaxId "12345678" -WhiteId "Abc123!@Pass" -OutputPath "$OutputDir/12345678_2024.pdf"
Write-Host ""

# 3. WhiteList Denied
Write-Host ">>> Test 3: WhiteList Denied Test" -ForegroundColor Yellow
Get-TaxDocument -Url $BaseUrl -Year "2024" -TaxId "12345678" -WhiteId "Invalid@123Pass" -OutputPath "$OutputDir/test_denied.pdf"
Write-Host ""

# 4. File Not Found
Write-Host ">>> Test 4: File Not Found Test" -ForegroundColor Yellow
Get-TaxDocument -Url $BaseUrl -Year "2023" -TaxId "12345678" -WhiteId "Abc123!@Pass" -OutputPath "$OutputDir/12345678_2023.pdf"
Write-Host ""

# 5. TaxId Length Error
Write-Host ">>> Test 5: TaxId Length Error Test" -ForegroundColor Yellow
Get-TaxDocument -Url $BaseUrl -Year "2024" -TaxId "123" -WhiteId "Abc123!@Pass" -OutputPath "$OutputDir/invalid.pdf"
Write-Host ""

# 6. WhiteId Format Error
Write-Host ">>> Test 6: WhiteId Format Error Test" -ForegroundColor Yellow
Get-TaxDocument -Url $BaseUrl -Year "2024" -TaxId "12345678" -WhiteId "abc123" -OutputPath "$OutputDir/invalid2.pdf"
Write-Host ""

# 7. Custom Download
if ($PSBoundParameters.ContainsKey('TaxId')) {
    Write-Host ">>> Custom Download" -ForegroundColor Yellow
    $outputFile = "$OutputDir/${TaxId}_${Year}.pdf"
    Get-TaxDocument -Url $BaseUrl -Year $Year -TaxId $TaxId -WhiteId $WhiteId -OutputPath $outputFile
    Write-Host ""
}

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Testing Complete!" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Usage Examples:" -ForegroundColor Yellow
Write-Host "  Basic Test:" -ForegroundColor Gray
Write-Host "    .\TaxDocumentClient.ps1" -ForegroundColor Gray
Write-Host ""
Write-Host "  Custom Parameters:" -ForegroundColor Gray
Write-Host "    .\TaxDocumentClient.ps1 -Year 2024 -TaxId '12345678' -WhiteId 'Abc123!@Pass'" -ForegroundColor Gray
Write-Host ""
Write-Host "  Custom Server:" -ForegroundColor Gray
Write-Host "    .\TaxDocumentClient.ps1 -BaseUrl 'http://yourserver:8080'" -ForegroundColor Gray
Write-Host ""
