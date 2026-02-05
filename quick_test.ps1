# Quick API Test Script
# Tests the Tax Document API with the new 3-parameter endpoint

$baseUrl = "http://localhost:5045"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Quick API Test" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Test 1: Health Check
Write-Host "[Test 1] Health Check..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/api/taxdocument/health"
    Write-Host "SUCCESS: API is healthy" -ForegroundColor Green
    Write-Host "Status: $($health.status)" -ForegroundColor Gray
} catch {
    Write-Host "FAILED: API not responding" -ForegroundColor Red
    exit 1
}

# Test 2: Simple valid request (2024/12345678/Abc123!@Pass)
Write-Host "`n[Test 2] Simple Request (2024/12345678/Abc123!@Pass)..." -ForegroundColor Yellow
try {
    $encoded = [System.Web.HttpUtility]::UrlEncode("Abc123!@Pass")
    $url = "$baseUrl/api/taxdocument/2024/12345678/$encoded"
    Write-Host "URL: $url" -ForegroundColor Gray
    Invoke-WebRequest -Uri $url -OutFile "test_2024.pdf" -ErrorAction Stop
    $file = Get-Item "test_2024.pdf"
    Write-Host "SUCCESS: Downloaded ($($file.Length) bytes)" -ForegroundColor Green
    Remove-Item "test_2024.pdf" -Force
} catch {
    $status = $_.Exception.Response.StatusCode.value__
    Write-Host "FAILED: HTTP $status" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        $error = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host "Error: $($error.message)" -ForegroundColor Gray
    }
}

# Test 3: Your case (2026/G121201791/Abc123!@Pass)  
Write-Host "`n[Test 3] Your Case (2026/G121201791/Abc123!@Pass)..." -ForegroundColor Yellow
try {
    $encoded = [System.Web.HttpUtility]::UrlEncode("Abc123!@Pass")
    $url = "$baseUrl/api/taxdocument/2026/G121201791/$encoded"
    Write-Host "URL: $url" -ForegroundColor Gray
    Invoke-WebRequest -Uri $url -OutFile "test_2026.pdf" -ErrorAction Stop
    $file = Get-Item "test_2026.pdf"
    Write-Host "SUCCESS: Downloaded ($($file.Length) bytes)" -ForegroundColor Green
    Remove-Item "test_2026.pdf" -Force
} catch {
    $status = $_.Exception.Response.StatusCode.value__
    Write-Host "FAILED: HTTP $status" -ForegroundColor Red
   if ($_.ErrorDetails.Message) {
        $error = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host "Error: $($error.message)" -ForegroundColor Gray
    }
}

# Test 4: With special char (2026/G121201791/Test#456Defg)
Write-Host "`n[Test 4] Special Chars (2026/G121201791/Test#456Defg)..." -ForegroundColor Yellow
try {
    $encoded = [System.Web.HttpUtility]::UrlEncode("Test#456Defg")
    $url = "$baseUrl/api/taxdocument/2026/G121201791/$encoded"
    Write-Host "URL: $url" -ForegroundColor Gray
    Invoke-WebRequest -Uri $url -OutFile "test_hash.pdf" -ErrorAction Stop
    $file = Get-Item "test_hash.pdf"
    Write-Host "SUCCESS: Downloaded ($($file.Length) bytes)" -ForegroundColor Green
    Remove-Item "test_hash.pdf" -Force
} catch {
    $status = $_.Exception.Response.StatusCode.value__
    Write-Host "FAILED: HTTP $status" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        $error = $_.ErrorDetails.Message | ConvertFrom-Json
        Write-Host "Error: $($error.message)" -ForegroundColor Gray
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Test Complete" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan
