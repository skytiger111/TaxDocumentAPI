# Tax ID Validation Update Summary

## Overview
Updated the Tax Document API to accept 8 or 10 digit tax IDs instead of the previous 11 digit requirement.

## Changes Made

### 1. Controller Validation (`Controllers/TaxDocumentController.cs`)
- **Line 114**: Updated regex pattern from `^\d{11}$` to `^\d{8}$|^\d{10}$`
- **Line 119**: Updated error message from "统编格式错误,应为11位数字" to "统编格式错误,应为8位或10位数字"
- **Line 35**: Updated XML documentation comment from "统编 (11位数字)" to "统编 (8位或10位数字)"

### 2. Configuration (`appsettings.json`)
Updated whitelist to use 8 and 10 digit tax IDs:
- `12345678` (8 digits)
- `9876543210` (10 digits)
- `11111111` (8 digits)

Previous values were all 11 digits.

### 3. Documentation (`README.md`)
Updated all references to tax ID format:
- Feature description (line 9)
- API parameter documentation (line 64)
- Error message examples (line 71)
- Test scenarios and examples (lines 110-155)
- Security documentation (line 203)
- All code examples throughout the document

### 4. Test Script (`test_api.ps1`)
Updated all test cases to use 8 or 10 digit tax IDs:
- Test 2: Uses `12345678` (8 digits) - Success case
- Test 3: Uses `9999999999` (10 digits) - Whitelist rejection case
- Test 4: Uses `12345678` (8 digits) - File not found case
- Test 5: Uses `12345678` in invalid year case

### 5. Test Data
Created `migrate_test_data.ps1` script that generates:
- `taxdata/2024/12345678.pdf` (8 digits)
- `taxdata/2024/11111111.pdf` (8 digits)
- `taxdata/2024/9876543210.pdf` (10 digits)

These files match the whitelist in `appsettings.json`.

## Testing

### Valid Tax IDs
- 8 digits: `12345678`, `11111111`
- 10 digits: `9876543210`

### Invalid Tax IDs (will return 400 Bad Request)
- 7 digits: `1234567`
- 9 digits: `123456789`
- 11 digits: `12345678901` (no longer accepted)
- Alphabetic or special characters

### Test the Changes
1. The API is already running (`dotnet run`)
2. Run the test script: `.\test_api.ps1`
3. Or test manually:
   ```powershell
   # Should succeed (8 digits, in whitelist, file exists)
   Invoke-WebRequest -Uri "https://localhost:7000/api/taxdocument/2024/12345678" -OutFile "test.pdf" -SkipCertificateCheck
   
   # Should fail with 400 (11 digits - no longer valid)
   Invoke-RestMethod -Uri "https://localhost:7000/api/taxdocument/2024/12345678901" -SkipCertificateCheck
   
   # Should fail with 403 (10 digits but not in whitelist)
   Invoke-RestMethod -Uri "https://localhost:7000/api/taxdocument/2024/9999999999" -SkipCertificateCheck
   ```

## Important Notes

1. **Breaking Change**: This is a breaking change. Any client using 11-digit tax IDs will need to update.

2. **Old Files**: The old 11-digit PDF files in `taxdata/2024/` (e.g., `12345678901.pdf`, `98765432109.pdf`) can no longer be accessed through the API.

3. **Application Restart**: Since the application is already running, you may want to restart it to ensure the configuration changes are loaded (though the whitelist uses memory caching with 10-minute refresh).

## Files Modified
- `Controllers/TaxDocumentController.cs`
- `appsettings.json`
- `README.md`
- `test_api.ps1`

## Files Created
- `migrate_test_data.ps1` (test data generation script)
- `CHANGES_SUMMARY.md` (this file)
