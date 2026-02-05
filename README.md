# Tax Document API

## 專案簡介

這是一個簡易的稅務文件查詢 API，支援根據年度、統編及白名單金鑰查詢 PDF 文件。本專案可用於企業內部自動化獲取稅務資料。

## GitHub 儲存庫
[https://github.com/skytiger111/TaxDocumentAPI](https://github.com/skytiger111/TaxDocumentAPI)

## 功能特性

- ✅ **參數驗證**：年度格式（2000-2099）、統編格式（長度 8 或 10 位，不限字元類型）
- ✅ **安全控制**：強制要求 12 碼 `whiteId`（密碼原則：包含大小寫字母、數字及特殊字元）
- ✅ **日誌記錄**：按日期分檔案記錄（`logs/yyyyMMddlog.txt`）
- ✅ **路徑防護**：具備路徑遍歷攻擊防護機制
- ✅ **RESTful API**：標準的 HTTP 狀態碼與 JSON 回傳格式

## 專案結構

```
TaxDocumentAPI/
├── Controllers/
│   └── TaxDocumentController.cs    # API 控制器
├── Services/
│   ├── FileLogger.cs                # 日誌服務
│   ├── WhiteListService.cs          # 白名單服務 (驗證 whiteId)
│   └── TaxDocumentService.cs        # 文件處理服務
├── Configuration/
│   └── TaxDocumentSettings.cs       # 配置類
├── Models/
│   └── TaxDocumentResponse.cs       # 響應模型
├── taxdata/                         # PDF 數據來源目錄
│   └── {yyyy}/
│       └── {統編}.pdf
├── logs/                            # 日誌存放目錄
│   └── yyyyMMddlog.txt
└── appsettings.json                 # 主要設定檔
```

## 配置說明

在 `appsettings.json` 中配置相關設置，包含年度範圍與授權白名單：

```json
{
  "TaxDocumentSettings": {
    "BaseDirectory": "taxdata",
    "LogDirectory": "logs",
    "AllowedYearRange": {
      "Min": 2000,
      "Max": 2099
    },
    "WhiteList": [
      "Abc123!@Pass",
      "Test#456Defg",
      "User$789Wxyz"
    ]
  }
}
```

## API 端點

### 獲取稅務文件

**請求：**
```
GET /api/taxdocument/{year}/{taxId}/{whiteId}
```

**參數說明：**
- `year`: 年度 (4 位數字)
- `taxId`: 統編 (長度 8 或 10 位，例如 `12345678` 或 `G121201791`)
- `whiteId`: 白名單金鑰 (12 碼密碼，需符合安全性原則)

**範例 URL：**
`http://localhost:5045/api/taxdocument/2024/G121201791/Abc123!@Pass`

**響應：**

| 狀態碼 | 說明 | 內容 |
|--------|------|------|
| 200 | 成功 | 返回 PDF 檔案流 |
| 400 | 格式錯誤 | `{"success": false, "message": "...", "errorCode": "..."}` |
| 403 | 拒絕訪問 | `{"success": false, "message": "拒絶提供", "errorCode": "ACCESS_DENIED"}` |
| 404 | 查無檔案 | `{"success": false, "message": "查無資料", "errorCode": "..."}` |

### 健康檢查

**請求：**
```
GET /api/taxdocument/health
```

---

## 快速開始

### 1. 執行專案

```powershell
cd d:\code\TaxDocumentAPI
dotnet run
```

### 2. 測試 API (PowerShell)

```powershell
# 成功案例
$uri = "http://localhost:5045/api/taxdocument/2024/12345678/Abc123!@Pass"
Invoke-WebRequest -Uri $uri -OutFile "downloaded.pdf"

# 查看日誌
Get-Content logs/$(Get-Date -Format 'yyyyMMdd')log.txt -Tail 10
```

---

## 部署指南

### 1. 發布應用程式
使用 .NET CLI 將專案編譯為 Release 版本：
```powershell
dotnet publish -c Release -o ./publish
```

### 2. 部署為 Windows 服務
1. 將 `publish` 資料夾內容複製到目標位置。
2. 以管理員權限執行：
```powershell
sc.exe create TaxDocumentAPI binPath= "C:\TaxDocumentAPI\TaxDocumentAPI.exe" start= auto
sc.exe start TaxDocumentAPI
```

## 技術棧

- ASP.NET Core 8.0 / .NET 10.0
- C# 12
- Minimal API
- Serilog (File Logging)

---
Developed with ❤️ by Skytiger & **Google Deepmind Antigravity Team**
