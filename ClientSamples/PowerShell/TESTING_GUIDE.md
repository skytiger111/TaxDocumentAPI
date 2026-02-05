# PowerShell 客戶端測試指南

## 快速開始

### 1. 確認 API 服務正在運行
您的 API 應該已經在運行中（在 `http://localhost:5045`）

### 2. 準備測試資料

首先，創建測試用的 PDF 檔案：
```powershell
# 在專案根目錄執行
.\migrate_test_data.ps1
```

這會創建：
- `taxdata/2024/12345678.pdf` (8位統編)
- `taxdata/2024/11111111.pdf` (8位統編)
- `taxdata/2024/9876543210.pdf` (10位統編)

### 3. 執行測試腳本

#### 方法 1：直接執行（使用預設參數）
```powershell
cd ClientSamples\PowerShell
.\TaxDocumentClient.ps1
```

這會自動執行所有測試案例：
- ✅ 健康檢查
- ✅ 成功下載（`2024/12345678/Abc123!@Pass`）
- ❌ 白名單拒絕（無效的 whiteId）
- ❌ 檔案不存在（2023年的檔案）
- ❌ taxId 長度錯誤
- ❌ whiteId 格式錯誤

#### 方法 2：自訂參數
```powershell
# 下載特定文檔
.\TaxDocumentClient.ps1 `
    -Year "2024" `
    -TaxId "12345678" `
    -WhiteId "Abc123!@Pass"

# 指定不同的伺服器
.\TaxDocumentClient.ps1 -BaseUrl "http://localhost:5045"

# 自訂輸出目錄
.\TaxDocumentClient.ps1 -OutputDir "my_downloads"
```

## 詳細測試步驟

### 步驟 1：確認 API 正常運行

```powershell
# 開啟終端機（PowerShell）
cd d:\code\TaxDocumentAPI

# 確認 API 正在運行
# 應該看到 "Now listening on: http://localhost:5045"
```

### 步驟 2：準備測試環境

```powershell
# 確保測試資料存在
.\migrate_test_data.ps1

# 查看創建的檔案
Get-ChildItem -Path taxdata\2024\*.pdf
```

### 步驟 3：執行 PowerShell 測試

```powershell
# 切換到 PowerShell 客戶端目錄
cd ClientSamples\PowerShell

# 執行測試腳本
.\TaxDocumentClient.ps1
```

### 預期輸出

```
==========================================
稅務文檔 API PowerShell 客戶端範例
==========================================

>>> 測試 1: 健康檢查
✅ API 服務正常

>>> 測試 2: 下載文檔（白名單有效，檔案存在）
正在請求：http://localhost:5045/api/taxdocument/2024/12345678/Abc123!@Pass
✅ 成功下載文檔
   檔案路徑：downloads/12345678_2024.pdf
   檔案大小：xxx bytes

>>> 測試 3: 白名單拒絕測試
正在請求：http://localhost:5045/api/taxdocument/2024/12345678/Invalid@123Pass
❌ 請求失敗 (HTTP 403)
   錯誤訊息：拒絕提供
   錯誤代碼：ACCESS_DENIED

>>> 測試 4: 檔案不存在測試
正在請求：http://localhost:5045/api/taxdocument/2023/12345678/Abc123!@Pass
❌ 請求失敗 (HTTP 404)
   錯誤訊息：查無資料
   錯誤代碼：DOCUMENT_NOT_FOUND

>>> 測試 5: taxId 長度錯誤測試
正在請求：http://localhost:5045/api/taxdocument/2024/123/Abc123!@Pass
❌ 請求失敗 (HTTP 400)
   錯誤訊息：統編格式錯誤，長度應為8位或10位
   錯誤代碼：INVALID_TAX_ID

>>> 測試 6: whiteId 格式錯誤測試
正在請求：http://localhost:5045/api/taxdocument/2024/12345678/abc123
❌ 請求失敗 (HTTP 400)
   錯誤訊息：白名單格式錯誤，應為12碼
   錯誤代碼：INVALID_WHITE_ID_LENGTH

==========================================
測試完成！
==========================================
```

## 手動測試特定案例

### 測試您的案例：`2026/G121201791/Test#456Defg`

```powershell
cd ClientSamples\PowerShell

# 首先確保測試檔案存在
New-Item -Path "..\..\taxdata\2026" -ItemType Directory -Force
Copy-Item "..\..\taxdata\2024\12345678.pdf" "..\..\taxdata\2026\G121201791.pdf"

# 執行測試
.\TaxDocumentClient.ps1 `
    -Year "2026" `
    -TaxId "G121201791" `
    -WhiteId "Test#456Defg"
```

### 其他測試案例

#### 測試 1：8位純數字
```powershell
.\TaxDocumentClient.ps1 -Year "2024" -TaxId "12345678" -WhiteId "Abc123!@Pass"
```

#### 測試 2：10位混合
```powershell
.\TaxDocumentClient.ps1 -Year "2026" -TaxId "G121201791" -WhiteId "Test#456Defg"
```

#### 測試 3：無效的 whiteId（應該失敗）
```powershell
.\TaxDocumentClient.ps1 -Year "2024" -TaxId "12345678" -WhiteId "wrongpass"
```

## 疑難排解

### 問題 1：API 無法連接
```powershell
# 檢查 API 是否運行
curl http://localhost:5045/api/taxdocument/health

# 或使用 PowerShell
Invoke-RestMethod -Uri "http://localhost:5045/api/taxdocument/health"
```

### 問題 2：測試檔案不存在
```powershell
# 重新生成測試資料
cd d:\code\TaxDocumentAPI
.\migrate_test_data.ps1

# 查看所有測試檔案
Get-ChildItem -Path taxdata -Recurse -Filter "*.pdf"
```

### 問題 3：白名單拒絕
確認 `appsettings.json` 中的白名單包含您使用的 whiteId：
```json
{
  "TaxDocumentSettings": {
    "WhiteList": [
      "Abc123!@Pass",
      "Test#456Defg",
      "User$789Wxyz"
    ]
  }
}
```

### 問題 4：執行策略錯誤
```powershell
# 臨時允許執行腳本
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

# 或使用
powershell -ExecutionPolicy Bypass -File .\TaxDocumentClient.ps1
```

## 進階用法

### 只執行主要測試函數

您可以在 PowerShell 中載入函數後手動調用：

```powershell
# 載入腳本（不自動執行）
. .\TaxDocumentClient.ps1

# 使用函數
Get-TaxDocument `
    -Url "http://localhost:5045" `
    -Year "2024" `
    -TaxId "12345678" `
    -WhiteId "Abc123!@Pass" `
    -OutputPath "my_file.pdf"
```

### 批次下載多個檔案

```powershell
# 下載多個檔案
$documents = @(
    @{Year="2024"; TaxId="12345678"; WhiteId="Abc123!@Pass"},
    @{Year="2024"; TaxId="11111111"; WhiteId="Test#456Defg"},
    @{Year="2024"; TaxId="9876543210"; WhiteId="User$789Wxyz"}
)

foreach ($doc in $documents) {
    $outputFile = "downloads/$($doc.TaxId)_$($doc.Year).pdf"
    Get-TaxDocument `
        -Url "http://localhost:5045" `
        -Year $doc.Year `
        -TaxId $doc.TaxId `
        -WhiteId $doc.WhiteId `
        -OutputPath $outputFile
}
```

## 檔案輸出

測試完成後，下載的檔案會儲存在：
```
ClientSamples/PowerShell/downloads/
├── 12345678_2024.pdf       # 成功下載
├── test_denied.pdf         # 可能不存在（白名單拒絕）
└── ...
```

## 快速命令參考

```powershell
# 基本測試
.\TaxDocumentClient.ps1

# 自訂參數
.\TaxDocumentClient.ps1 -Year 2024 -TaxId "G121201791" -WhiteId "Test#456Defg"

# 指定伺服器
.\TaxDocumentClient.ps1 -BaseUrl "http://yourserver:8080"

# 自訂輸出目錄
.\TaxDocumentClient.ps1 -OutputDir "my_downloads"

# 完整參數
.\TaxDocumentClient.ps1 `
    -BaseUrl "http://localhost:5045" `
    -Year "2026" `
    -TaxId "G121201791" `
    -WhiteId "Test#456Defg" `
    -OutputDir "downloads"
```

---

**準備好了嗎？** 現在就試試執行：
```powershell
cd d:\code\TaxDocumentAPI\ClientSamples\PowerShell
.\TaxDocumentClient.ps1
```
