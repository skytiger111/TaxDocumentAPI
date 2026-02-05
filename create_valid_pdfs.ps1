# Create Real PDF Test Files
# This script creates minimal but valid PDF files for testing

$year = "2024"
$taxIds = @("12345678", "11111111", "9876543210")

# Ensure directory exists
$targetDir = "taxdata\$year"
if (-not (Test-Path $targetDir)) {
    New-Item -Path $targetDir -ItemType Directory -Force | Out-Null
}

# Minimal valid PDF content
$pdfHeader = @"
%PDF-1.4
1 0 obj
<<
/Type /Catalog
/Pages 2 0 R
>>
endobj
2 0 obj
<<
/Type /Pages
/Kids [3 0 R]
/Count 1
>>
endobj
3 0 obj
<<
/Type /Page
/Parent 2 0 R
/Resources <<
/Font <<
/F1 <<
/Type /Font
/Subtype /Type1
/BaseFont /Helvetica
>>
>>
>>
/MediaBox [0 0 612 792]
/Contents 4 0 R
>>
endobj
4 0 obj
<<
/Length 85
>>
stream
BT
/F1 24 Tf
100 700 Td
(Tax Document - TaxID: TAXID_PLACEHOLDER) Tj
ET
endstream
endobj
xref
0 5
0000000000 65535 f
0000000009 00000 n
0000000058 00000 n
0000000115 00000 n
0000000317 00000 n
trailer
<<
/Size 5
/Root 1 0 R
>>
startxref
452
%%EOF
"@

# Create PDFs for each tax ID
foreach ($taxId in $taxIds) {
    $filePath = Join-Path $targetDir "$taxId.pdf"
    $content = $pdfHeader -replace "TAXID_PLACEHOLDER", $taxId
    
    # Write as bytes to ensure proper encoding
    [System.IO.File]::WriteAllText($filePath, $content, [System.Text.Encoding]::ASCII)
    
    Write-Host "Created: $filePath" -ForegroundColor Green
}

# Create 2026 directory and files
$year2026 = "2026"
$taxIds2026 = @("G121201791")

$targetDir2026 = "taxdata\$year2026"
if (-not (Test-Path $targetDir2026)) {
    New-Item -Path $targetDir2026 -ItemType Directory -Force | Out-Null
}

foreach ($taxId in $taxIds2026) {
    $filePath = Join-Path $targetDir2026 "$taxId.pdf"
    $content = $pdfHeader -replace "TAXID_PLACEHOLDER", $taxId
    
    [System.IO.File]::WriteAllText($filePath, $content, [System.Text.Encoding]::ASCII)
    
    Write-Host "Created: $filePath" -ForegroundColor Green
}

Write-Host "`nAll PDF files created successfully!" -ForegroundColor Cyan
Write-Host "You can now download and open these files." -ForegroundColor Cyan
