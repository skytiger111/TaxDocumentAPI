# Migration script - Create test data for 8 and 10 digit tax IDs
# This script creates test PDF files matching the new validation rules (8 or 10 digits)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Creating Test Data for New Tax ID Format" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$baseDir = "taxdata"

# Ensure 2024 directory exists
$year2024 = Join-Path $baseDir "2024"
if (-not (Test-Path $year2024)) {
    New-Item -Path $year2024 -ItemType Directory -Force | Out-Null
}

# Create 8-digit tax ID test file #1
$testContent8 = @"
Tax Document Test File

Tax ID: 12345678 (8-digit)
Year: 2024
Created: $(Get-Date)

This is a test document with 8-digit tax ID.
"@

$file8digit = Join-Path $year2024 "12345678.pdf"
Set-Content -Path $file8digit -Value $testContent8 -Encoding UTF8
Write-Host "Created: taxdata\2024\12345678.pdf (8-digit)" -ForegroundColor Green

# Create 8-digit tax ID test file #2
$testContent8_2 = @"
Tax Document Test File

Tax ID: 11111111 (8-digit)
Year: 2024
Created: $(Get-Date)

This is the second test document with 8-digit tax ID.
"@

$file8digit2 = Join-Path $year2024 "11111111.pdf"
Set-Content -Path $file8digit2 -Value $testContent8_2 -Encoding UTF8
Write-Host "Created: taxdata\2024\11111111.pdf (8-digit)" -ForegroundColor Green

# Create 10-digit tax ID test file
$testContent10 = @"
Tax Document Test File

Tax ID: 9876543210 (10-digit)
Year: 2024
Created: $(Get-Date)

This is a test document with 10-digit tax ID.
"@

$file10digit = Join-Path $year2024 "9876543210.pdf"
Set-Content -Path $file10digit -Value $testContent10 -Encoding UTF8
Write-Host "Created: taxdata\2024\9876543210.pdf (10-digit)" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Migration Complete!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Created files:" -ForegroundColor Yellow
Write-Host "  - taxdata\2024\12345678.pdf (8-digit)" -ForegroundColor Gray
Write-Host "  - taxdata\2024\11111111.pdf (8-digit)" -ForegroundColor Gray
Write-Host "  - taxdata\2024\9876543210.pdf (10-digit)" -ForegroundColor Gray
Write-Host ""
Write-Host "These files match the whitelist:" -ForegroundColor Yellow
Write-Host "  - 12345678" -ForegroundColor Gray
Write-Host "  - 11111111" -ForegroundColor Gray
Write-Host "  - 9876543210" -ForegroundColor Gray
Write-Host ""
Write-Host "NOTE: These are text files. In production, use real PDF files." -ForegroundColor Yellow
Write-Host "NOTE: Old 11-digit files (e.g., 12345678901.pdf) will no longer be accepted." -ForegroundColor Yellow
