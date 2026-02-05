# 稅務文檔 API 客戶端範例

此目錄包含多種程式語言的客戶端範例代碼，供開發者參考和測試使用。

## 📁 目錄結構

```
ClientSamples/
├── CSharp/                    # C# 客戶端範例
│   ├── TaxDocumentClient.cs
│   └── TaxDocumentClient.csproj
├── PowerShell/                # PowerShell 客戶端範例
│   └── TaxDocumentClient.ps1
├── Python/                    # Python 客戶端範例
│   ├── tax_document_client.py
│   └── requirements.txt
└── README.md                  # 本文件
```

---

## 🔧 使用方式

### 1. C# 客戶端

**前置需求：**
- .NET 8.0 或更新版本

**執行步驟：**

```powershell
# 進入 C# 目錄
cd ClientSamples/CSharp

# 執行程式
dotnet run
```

**自訂使用：**

```csharp
var client = new TaxDocumentApiClient("http://localhost:5045");

// 下載文檔
var result = await client.DownloadDocumentAsync(
    year: "2024",
    taxId: "12345678901",
    outputPath: "document.pdf"
);

if (result.Success)
{
    Console.WriteLine($"下載成功：{result.FilePath}");
}
else
{
    Console.WriteLine($"下載失敗：{result.Message}");
}
```

---

### 2. PowerShell 客戶端

**前置需求：**
- PowerShell 5.1 或更新版本

**執行步驟：**

```powershell
# 進入 PowerShell 目錄
cd ClientSamples/PowerShell

# 執行基本測試
.\TaxDocumentClient.ps1

# 自訂參數下載
.\TaxDocumentClient.ps1 -Year 2024 -TaxId 12345678901

# 指定伺服器位址
.\TaxDocumentClient.ps1 -BaseUrl "http://yourserver:8080"
```

**參數說明：**
- `-BaseUrl`：API 伺服器位址（預設：http://localhost:5045）
- `-Year`：年度（預設：2024）
- `-TaxId`：統編（11位數字）
- `-OutputDir`：輸出目錄（預設：downloads）

---

### 3. Python 客戶端

**前置需求：**
- Python 3.7 或更新版本

**執行步驟：**

```bash
# 進入 Python 目錄
cd ClientSamples/Python

# 安裝依賴套件
pip install -r requirements.txt

# 執行程式
python tax_document_client.py
```

**自訂使用：**

```python
from tax_document_client import TaxDocumentApiClient

# 建立客戶端
client = TaxDocumentApiClient("http://localhost:5045")

# 下載文檔
success, message = client.download_document(
    year="2024",
    tax_id="12345678901",
    output_path="document.pdf"
)

if success:
    print(f"下載成功：{message}")
else:
    print(f"下載失敗：{message}")
```

---

## 📊 API 端點說明

### 下載文檔

**請求：**
```
GET /api/taxdocument/{year}/{taxId}
```

**參數：**
- `year`：年度（4位數字，2000-2099）
- `taxId`：統編（11位數字）

**回應：**

| 狀態碼 | 說明 | 回應內容 |
|--------|------|----------|
| 200 OK | 成功 | PDF 二進位串流 |
| 400 Bad Request | 參數錯誤 | `{"success": false, "message": "統編格式錯誤，應為11位數字", "errorCode": "INVALID_TAX_ID"}` |
| 403 Forbidden | 白名單拒絕 | `{"success": false, "message": "拒絕提供", "errorCode": "ACCESS_DENIED"}` |
| 404 Not Found | 檔案不存在 | `{"success": false, "message": "查無資料", "errorCode": "DOCUMENT_NOT_FOUND"}` |

---

## 🧪 測試場景

每個客戶端範例都包含以下測試場景：

### ✅ 測試 1：健康檢查
- **目的**：確認 API 服務是否正常運行
- **預期**：返回 200 OK

### ✅ 測試 2：成功下載文檔
- **條件**：統編在白名單中，檔案存在
- **預期**：返回 200 OK，下載 PDF 檔案

### ⚠️ 測試 3：白名單拒絕
- **條件**：統編不在白名單中
- **預期**：返回 403 Forbidden，訊息「拒絕提供」

### ⚠️ 測試 4：檔案不存在
- **條件**：統編在白名單中，但檔案不存在
- **預期**：返回 404 Not Found，訊息「查無資料」

### ⚠️ 測試 5：參數格式錯誤
- **條件**：統編格式錯誤（例如：只有8位）
- **預期**：返回 400 Bad Request，訊息「統編格式錯誤，應為11位數字」

---

## 🔒 白名單設定

預設的白名單統編（可在 API 的 `appsettings.json` 中修改）：

```json
"WhiteList": [
  "12345678901",
  "98765432109",
  "11111111111"
]
```

---

## 📝 注意事項

1. **API 位址**：請根據實際部署環境修改 `BaseUrl`
2. **統編格式**：必須為 11 位數字
3. **年度範圍**：2000-2099
4. **白名單**：只有在白名單中的統編才能下載文檔
5. **錯誤處理**：所有範例都包含完整的錯誤處理邏輯

---

## 💡 整合建議

### API 呼叫流程

```
1. 健康檢查 (可選) → 確認服務可用
2. 呼叫下載 API
3. 檢查 HTTP 狀態碼
   ├─ 200: 儲存 PDF 檔案
   ├─ 400: 參數格式錯誤
   ├─ 403: 白名單拒絕
   └─ 404: 檔案不存在
4. 記錄日誌（建議）
```

### 錯誤處理建議

- **網路錯誤**：實作重試機制（建議最多3次）
- **逾時設定**：建議設定 30 秒逾時
- **大檔案**：考慮使用串流方式下載
- **並發控制**：避免同時大量請求

---

## 🆘 常見問題

**Q1: 連接被拒絕**
```
A: 請確認 API 服務已啟動，且位址正確
   檢查指令：curl http://localhost:5045/api/taxdocument/health
```

**Q2: 403 Forbidden**
```
A: 統編不在白名單中
   解決方式：聯繫管理員將統編加入白名單
```

**Q3: 400 Bad Request**
```
A: 參數格式錯誤
   檢查項目：
   - 統編是否為 11 位數字
   - 年度是否為 2000-2099 之間
```

**Q4: 下載的 PDF 無法開啟**
```
A: 請確認：
   - 檔案完整下載（檢查檔案大小）
   - 網路傳輸無中斷
```

---

## 📞 技術支持

如有問題，請：
1. 查看主專案的 [README.md](../../README.md)
2. 檢查 API 日誌檔案：`logs/yyyyMMddlog.txt`
3. 確認 API 設定檔：`appsettings.json`

---

**祝開發順利！** 🚀
