# Tax Document API 測試腋本
# 使用方法：.\test_api.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tax Document API 測試腋本" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# API 基礎 URL（需要根據實際運行的埠號修改）
$baseUrl = "https://localhost:7000/api/taxdocument"

Write-Host "請先確認 API 已啟動，並確認埠號號碼..." -ForegroundColor Yellow
Write-Host "如果埠號不是 7000，請修改腋本中的 `$baseUrl 變量" -ForegroundColor Yellow
Write-Host ""
Read-Host "按 Enter 繼續測試"

Write-Host ""
Write-Host "測試場景 1: 健康檢查" -ForegroundColor Green
Write-Host "----------------------------------------"
try {
    $response = Invoke-RestMethod -Uri "$baseUrl/health" -SkipCertificateCheck
    Write-Host "✅ 健康檢查通過" -ForegroundColor Green
    Write-Host "回應: $($response | ConvertTo-Json)" -ForegroundColor Gray
} catch {
    Write-Host "❌ 健康檢查失敗: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "測試場景 2: 成功獲取文檔（8位統編）" -ForegroundColor Green
Write-Host "----------------------------------------"
Write-Host "請求: GET /api/taxdocument/2024/12345678"
try {
    Invoke-WebRequest -Uri "$baseUrl/2024/12345678" -OutFile "downloaded_test.pdf" -SkipCertificateCheck
    Write-Host "✅ 成功下載文檔到 downloaded_test.pdf" -ForegroundColor Green
} catch {
    $statusCode = $_.Exception.Response.StatusCode.Value__
    Write-Host "❌ 請求失敗 (HTTP $statusCode)" -ForegroundColor Red
    if ($_.ErrorDetails) {
        Write-Host "回應: $($_.ErrorDetails.Message)" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "測試場景 3: 檔案不存在" -ForegroundColor Yellow
Write-Host "----------------------------------------"
Write-Host "請求: GET /api/taxdocument/2023/12345678"
try {
    $response = Invoke-RestMethod -Uri "$baseUrl/2023/12345678" -SkipCertificateCheck
    Write-Host "❌ 應該返回 404 但沒有" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.Value__ -eq 404) {
        Write-Host "✅ 正確返回 404 Not Found" -ForegroundColor Green
        if ($_.ErrorDetails) {
            $error = $_.ErrorDetails.Message | ConvertFrom-Json
            Write-Host "訊息: $($error.message)" -ForegroundColor Gray
        }
    } else {
        Write-Host "❌ 狀態碼錯誤: $($_.Exception.Response.StatusCode.Value__)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "測試場景 4: 參數格式錯誤（年度格式錯誤）" -ForegroundColor Yellow
Write-Host "----------------------------------------"
Write-Host "請求: GET /api/taxdocument/abcd/12345678"
try {
    $response = Invoke-RestMethod -Uri "$baseUrl/abcd/12345678" -SkipCertificateCheck
    Write-Host "❌ 應該返回 400 但沒有" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.Value__ -eq 400) {
        Write-Host "✅ 正確返回 400 Bad Request" -ForegroundColor Green
        if ($_.ErrorDetails) {
            $error = $_.ErrorDetails.Message | ConvertFrom-Json
            Write-Host "訊息: $($error.message)" -ForegroundColor Gray
        }
    } else {
        Write-Host "❌ 狀態碼錯誤: $($_.Exception.Response.StatusCode.Value__)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "測試場景 5: 參數格式錯誤（統編格式錯誤）" -ForegroundColor Yellow
Write-Host "----------------------------------------"
Write-Host "請求: GET /api/taxdocument/2024/123"
try {
    $response = Invoke-RestMethod -Uri "$baseUrl/2024/123" -SkipCertificateCheck
    Write-Host "❌ 應該返回 400 但沒有" -ForegroundColor Red
} catch {
    if ($_.Exception.Response.StatusCode.Value__ -eq 400) {
        Write-Host "✅ 正確返回 400 Bad Request" -ForegroundColor Green
        if ($_.ErrorDetails) {
            $error = $_.ErrorDetails.Message | ConvertFrom-Json
            Write-Host "訊息: $($error.message)" -ForegroundColor Gray
        }
    } else {
        Write-Host "❌ 狀態碼錯誤: $($_.Exception.Response.StatusCode.Value__)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "測試完成！" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "請檢查日誌檔案: logs\$(Get-Date -Format 'yyyyMMdd')log.txt" -ForegroundColor Yellow
Write-Host ""
