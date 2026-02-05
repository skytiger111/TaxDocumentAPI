# ClientSamples 更新說明

## 概述
所有客戶端範例已更新以支持新的 3 參數 API 端點。

## API 端點變更
```
舊: GET /api/taxdocument/{year}/{taxId}
新: GET /api/taxdocument/{year}/{taxId}/{whiteId}
```

## 參數說明

### year（年度）
- 格式：4位數字
- 範圍：2000-2099
- 範例：`2024`

### taxId（統編）
- 格式：長度8位或10位（不限字符類型）
- 範例：
  - `12345678` （8位純數字）
  - `G121201791` （10位混合）
  - `ABCD123456` （10位字母數字）

### whiteId（白名單）⭐ **新增**
- 長度：12碼
- 規則：必須包含大小寫字母、數字、特殊字符
- 範例：`Abc123!@Pass`

## 已更新的客戶端範例

### 1. C# 客戶端 (`ClientSamples/CSharp/TaxDocumentClient.cs`)

#### 方法簽名
```csharp
public async Task<DownloadResult> DownloadDocumentAsync(
    string year,
    string taxId,
    string whiteId,    // 新增
    string outputPath
)
```

#### 使用範例
```csharp
var client = new TaxDocumentApiClient("http://localhost:5045");

// 下載文檔
var result = await client.DownloadDocumentAsync(
    year: "2024",
    taxId: "12345678",
    whiteId: "Abc123!@Pass",
    outputPath: "downloads/document.pdf"
);
```

#### 測試案例
1. ✅ 成功下載（有效白名單）
2. ❌ 白名單拒絕（不在白名單中）
3. ❌ 檔案不存在
4. ❌ taxId 長度錯誤
5. ❌ whiteId 格式錯誤

---

### 2. PowerShell 客戶端 (`ClientSamples/PowerShell/TaxDocumentClient.ps1`)

#### 函數簽名
```powershell
function Get-TaxDocument {
    param(
        [string]$Url,
        [string]$Year,
        [string]$TaxId,
        [string]$WhiteId,   # 新增
        [string]$OutputPath
    )
}
```

#### 使用範例
```powershell
# 基本用法
.\TaxDocumentClient.ps1

# 自訂參數
.\TaxDocumentClient.ps1 -Year 2024 -TaxId "12345678" -WhiteId "Abc123!@Pass"

# 指定伺服器
.\TaxDocumentClient.ps1 -BaseUrl "http://yourserver:8080"
```

#### 測試案例
1. ✅ 健康檢查
2. ✅ 成功下載（有效白名單）
3. ❌ 白名單拒絕（不在白名單中）
4. ❌ 檔案不存在
5. ❌ taxId 長度錯誤
6. ❌ whiteId 格式錯誤
7. 📝 自訂參數下載

---

## 變更摘要

### C# 客戶端變更
- ✅ 添加 `whiteId` 參數到 `DownloadDocumentAsync` 方法
- ✅ 更新 API URL 從 `{year}/{taxId}` 到 `{year}/{taxId}/{whiteId}`
- ✅ 更新所有測試案例
- ✅ 添加新的測試案例測試 whiteId 格式驗證
- ✅ 更新 XML 文檔註釋

### PowerShell 客戶端變更
- ✅ 添加 `$WhiteId` 參數到腳本和函數
- ✅ 預設值設為 `"Abc123!@Pass"`
- ✅ 更新 API URL 構建邏輯
- ✅ 更新所有測試案例
- ✅ 添加新的測試案例測試 whiteId 格式驗證
- ✅ 更新使用說明

## 測試建議

### 1. 準備測試資料
```powershell
# 運行測試資料生成腳本
.\migrate_test_data.ps1
```

這會創建：
- `taxdata/2024/12345678.pdf`
- `taxdata/2024/11111111.pdf`
- `taxdata/2024/9876543210.pdf`

### 2. 配置白名單
在 `appsettings.json` 中：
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

### 3. 運行測試

#### C# 客戶端
```bash
cd ClientSamples/CSharp
dotnet run
```

#### PowerShell 客戶端
```powershell
cd ClientSamples/PowerShell
.\TaxDocumentClient.ps1
```

## 錯誤處理

所有客戶端都已更新以正確處理新的錯誤響應：

### 400 Bad Request - taxId 長度錯誤
```json
{
  "success": false,
  "message": "統編格式錯誤，長度應為8位或10位",
  "errorCode": "INVALID_TAX_ID"
}
```

### 400 Bad Request - whiteId 格式錯誤
```json
{
  "success": false,
  "message": "白名單格式錯誤，應為12碼",
  "errorCode": "INVALID_WHITE_ID_LENGTH"
}
```

### 403 Forbidden - 不在白名單中
```json
{
  "success": false,
  "message": "拒絕提供",
  "errorCode": "ACCESS_DENIED"
}
```

### 404 Not Found - 文件不存在
```json
{
  "success": false,
  "message": "查無資料",
  "errorCode": "DOCUMENT_NOT_FOUND"
}
```

## 注意事項

1. **向後不兼容**：所有客戶端都需要更新以包含 whiteId 參數
2. **URL 編碼**：whiteId 中的特殊字符可能需要 URL 編碼
3. **大小寫敏感**：whiteId 區分大小寫
4. **密碼安全**：請勿在代碼中硬編碼實際的白名單密碼

## 快速開始

1. 確保 API 服務正在運行
2. 查看並修改 `appsettings.json` 中的白名單
3. 運行 `migrate_test_data.ps1` 創建測試檔案
4. 運行任一客戶端範例進行測試

---

**完成日期**：2026-01-29  
**API 版本**：支持 3 參數端點（year, taxId, whiteId）
