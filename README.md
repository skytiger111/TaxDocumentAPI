# Tax Document API

## 项目简介

这是一个简易的税务文档查询 API，支持根据年度和统编查询 PDF 文档。

## 功能特性

- ✅ **参数验证**：年度格式（2000-2099）、统编格式（8位或10位数字）
- ✅ **日志记录**：按日期分文件记录（logs/yyyyMMddlog.txt）
- ✅ **安全防护**：路径遍历攻击防护
- ✅ **RESTful API**：标准的 HTTP 状态码和响应格式

## 项目结构

```
TaxDocumentAPI/
├── Controllers/
│   └── TaxDocumentController.cs    # API 控制器
├── Services/
│   ├── FileLogger.cs                # 日志服务
│   ├── WhiteListService.cs          # 白名单服务
│   └── TaxDocumentService.cs        # 文档服务
├── Configuration/
│   └── TaxDocumentSettings.cs       # 配置类
├── Models/
│   └── TaxDocumentResponse.cs       # 响应模型
├── taxdata/                         # PDF 数据目录
│   └── yyyy/
│       └── {统编}.pdf
├── logs/                            # 日志目录
│   └── yyyyMMddlog.txt
└── appsettings.json                 # 配置文件
```

## 配置说明

在 `appsettings.json` 中配置相关设置：

```json
{
  "TaxDocumentSettings": {
    "BaseDirectory": "taxdata",
    "LogDirectory": "logs",
    "AllowedYearRange": {
      "Min": 2000,
      "Max": 2099
    }
  }
}
```

## API 端点

### 獲取稅務文檔

**請求：**
```
GET /api/taxdocument/{year}/{taxId}/{whiteId}
```

**參數：**
- `year` - 年度（4位數字，2000-2099）
- `taxId` - 統編（長度8位或10位，可含文字或數字，如 12345678 或 G121201791）
- `whiteId` - 白名單（12碼密碼，需包含大小寫字母、數字及特殊字符）

**響應：**

| 狀態碼 | 說明 | 響應內容 |
|--------|------|----------|
| 200 OK | 成功返回 PDF | PDF 二進制流 |
| 400 Bad Request | 參數格式錯誤 | `{"success": false, "message": "統編格式錯誤，應為8位或10位數字", "errorCode": "INVALID_TAX_ID"}` |
| 403 Forbidden | 不在白名單中 | `{"success": false, "message": "拒絕提供", "errorCode": "ACCESS_DENIED"}` |
| 404 Not Found | 文件不存在 | `{"success": false, "message": "查無資料", "errorCode": "DOCUMENT_NOT_FOUND"}` |

### 健康检查

**请求：**
```
GET /api/taxdocument/health
```

**响应：**
```json
{
  "status": "healthy",
  "timestamp": "2026-01-29T20:30:00"
}
```

## 快速开始

### 1. 运行项目

```powershell
cd D:\code\TaxDocumentAPI
dotnet run
```

### 2. 访问 Swagger UI

打开浏览器访问：
```
https://localhost:7xxx/swagger
```

### 3. 测试 API

#### 使用 PowerShell 测试

**成功案例（文件存在）：**
```powershell
Invoke-WebRequest -Uri "https://localhost:7xxx/api/taxdocument/2024/12345678" -OutFile "test.pdf"
```

**文件不存在案例：**
```powershell
Invoke-RestMethod -Uri "https://localhost:7xxx/api/taxdocument/2023/12345678"
```

**参数错误案例：**
```powershell
Invoke-RestMethod -Uri "https://localhost:7xxx/api/taxdocument/abcd/123"
```

#### 使用 curl 测试

```bash
# 成功案例
curl -o test.pdf https://localhost:7xxx/api/taxdocument/2024/12345678

# 文件不存在
curl https://localhost:7xxx/api/taxdocument/2023/12345678
```

## 測試場景

### 場景 1：成功獲取文檔 ✅
- **條件**：年度 = 2024，統編 = 12345678，文件存在
- **預期**：返回 200，下載 PDF 文件
- **日誌**：`[SUCCESS] Document returned - Year: 2024, TaxId: 12345678`

### 場景 2：文件不存在 ❌
- **條件**：年度 = 2023，統編 = 12345678，文件不存在
- **預期**：返回 404，訊息 "查無資料"
- **日誌**：`[ERROR] Document not found - Year: 2023, TaxId: 12345678`

### 場景 3：參數格式錯誤 ⚠️
- **條件**：年度 = abcd，統編 = 123
- **預期**：返回 400，訊息 "參數格式錯誤"
- **日誌**：`[ERROR] Invalid parameter - Year: abcd, TaxId: 123`

## 日誌查看

日誌檔案位於 `logs/` 目錄，按日期分檔案：

```powershell
# 查看今天的日誌
Get-Content logs/20260129log.txt

# 實時監控日誌
Get-Content logs/20260129log.txt -Wait
```

## 添加測試資料

手動建立 PDF 檔案：

```powershell
# 建立目錄
New-Item -Path "taxdata/2024" -ItemType Directory -Force

# 複製 PDF 檔案到指定位置
Copy-Item "your.pdf" "taxdata/2024/12345678.pdf"
```

## 修改配置

編輯 `appsettings.json` 來修改年度範圍或其他設置：

```json
"AllowedYearRange": {
  "Min": 2000,
  "Max": 2099
}
```

## 部署指南

### 1. 發布應用程式
使用 .NET CLI 將專案編譯為 Release 版本：
```powershell
dotnet publish -c Release -o ./publish
```

### 2. 選項 A：部署為 Windows 服務（推薦）
這是 Windows 環境下最方便的部署方式，可在開機時自動啟動。
1. 將 `publish` 資料夾內容複製到目標位置（如 `C:\TaxDocumentAPI`）。
2. 以管理員權限執行：
```powershell
# 建立服務
sc.exe create TaxDocumentAPI binPath= "C:\TaxDocumentAPI\TaxDocumentAPI.exe" start= auto
# 啟動服務
sc.exe start TaxDocumentAPI
```

### 3. 選項 B：部署到 IIS
1. 下載並安裝 [.NET Hosting Bundle](https://dotnet.microsoft.com/download/dotnet/8.0)。
2. 在 IIS 管理員中建立新網站，實體路徑指向發布資料夾。
3. 將「應用程式池」的 .NET CLR 版本設定為 **無受控代碼 (No Managed Code)**。

## 安全性說明

- ✅ 輸入驗證：嚴格驗證年度和統編格式（長度 8 或 10 位）
- ✅ 路徑遍歷防護：防止 `../` 等路徑攻擊
- ✅ 日誌審計：記錄所有請求和訪問結果
- ✅ IP 地址記錄：追蹤請求來源

## 技術棧

- ASP.NET Core 8.0
- C# 12
- Minimal API
- Dependency Injection
- Serilog (File Logging)

## 授權協議

MIT License
