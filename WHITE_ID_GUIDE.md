# whiteId 參數使用說明

## 概述
API 現在需要三個參數：`year`、`taxId` 和 `whiteId`

## API 端點
```
GET /api/taxdocument/{year}/{taxId}/{whiteId}
```

## 參數規則

### 1. year（年度）
- **格式**: 4位數字
- **範圍**: 2000-2099
- **範例**: `2024`

### 2. taxId（統編）
- **格式**: 8位或10位數字
- **範例**: 
  - 8位: `12345678`
  - 10位: `9876543210`

### 3. whiteId（白名單）⭐ **新增**
- **長度**: 必須為12碼
- **規則**: 必須同時包含以下所有類型的字符
  - ✅ 至少1個大寫字母 (A-Z)
  - ✅ 至少1個小寫字母 (a-z)
  - ✅ 至少1個數字 (0-9)
  - ✅ 至少1個特殊字符 (!@#$%^&*()_+-=[]{}等)

## whiteId 範例

### ✅ 有效的 whiteId
```
Abc123!@Pass  ← 包含大寫、小寫、數字、特殊字符，12碼
Test#456Defg  ← 包含大寫、小寫、數字、特殊字符，12碼
User$789Wxyz  ← 包含大寫、小寫、數字、特殊字符，12碼
Pass@123Word  ← 包含大寫、小寫、數字、特殊字符，12碼
```

### ❌ 無效的 whiteId
```
abc123!@pass  ← 缺少大寫字母
ABC123!@PASS  ← 缺少小寫字母
Abcdef!@Pass  ← 缺少數字
Abc123DefGhi  ← 缺少特殊字符
Abc123!@      ← 只有10碼，不足12碼
Abc123!@Password  ← 16碼，超過12碼
```

## 白名單配置

在 `appsettings.json` 中配置允許的 whiteId：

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

## HTTP 狀態碼

| 狀態碼 | 說明 | 原因 |
|--------|------|------|
| 200 OK | 成功 | 所有參數有效且 whiteId 在白名單中 |
| 400 Bad Request | 參數格式錯誤 | year/taxId/whiteId 格式不符合規則 |
| 403 Forbidden | 拒絕訪問 | whiteId 格式正確但不在白名單中 |
| 404 Not Found | 文件不存在 | 參數有效但找不到對應的PDF文件 |

## 測試範例

### PowerShell 測試
```powershell
# ✅ 成功案例（所有參數有效且在白名單中）
Invoke-WebRequest -Uri "https://localhost:7000/api/taxdocument/2024/12345678/Abc123!@Pass" `
    -OutFile "test.pdf" -SkipCertificateCheck

# ❌ 白名單拒絕（格式正確但不在白名單）
Invoke-RestMethod -Uri "https://localhost:7000/api/taxdocument/2024/12345678/Other@123Pass" `
    -SkipCertificateCheck

# ❌ whiteId 格式錯誤（缺少大寫字母）
Invoke-RestMethod -Uri "https://localhost:7000/api/taxdocument/2024/12345678/abc123!@pass" `
    -SkipCertificateCheck

# ❌ whiteId 格式錯誤（長度不足12碼）
Invoke-RestMethod -Uri "https://localhost:7000/api/taxdocument/2024/12345678/Abc123!@" `
    -SkipCertificateCheck
```

### curl 測試
```bash
# 成功案例
curl -o test.pdf "https://localhost:7000/api/taxdocument/2024/12345678/Abc123!@Pass"

# 白名單拒絕
curl "https://localhost:7000/api/taxdocument/2024/12345678/Other@123Pass"

# 格式錯誤
curl "https://localhost:7000/api/taxdocument/2024/12345678/abc123!@pass"
```

## 錯誤訊息範例

### whiteId 長度錯誤
```json
{
  "success": false,
  "message": "白名單格式錯誤，應為12碼",
  "errorCode": "INVALID_WHITE_ID_LENGTH"
}
```

### 缺少大寫字母
```json
{
  "success": false,
  "message": "白名單格式錯誤，需包含至少一個大寫字母",
  "errorCode": "INVALID_WHITE_ID_UPPERCASE"
}
```

### 缺少小寫字母
```json
{
  "success": false,
  "message": "白名單格式錯誤，需包含至少一個小寫字母",
  "errorCode": "INVALID_WHITE_ID_LOWERCASE"
}
```

### 缺少數字
```json
{
  "success": false,
  "message": "白名單格式錯誤，需包含至少一個數字",
  "errorCode": "INVALID_WHITE_ID_DIGIT"
}
```

### 缺少特殊字符
```json
{
  "success": false,
  "message": "白名單格式錯誤，需包含至少一個特殊字符 (!@#$%^&*等)",
  "errorCode": "INVALID_WHITE_ID_SPECIAL"
}
```

### 不在白名單中（格式正確但未授權）
```json
{
  "success": false,
  "message": "拒絕提供",
  "errorCode": "ACCESS_DENIED"
}
```

## 注意事項

1. **大小寫敏感**: whiteId 區分大小寫，`Abc123!@Pass` 和 `abc123!@pass` 是不同的值

2. **特殊字符**: 在 URL 中使用特殊字符時，某些字符可能需要 URL 編碼
   - `!` → `%21`
   - `@` → `%40`
   - `#` → `%23`
   - `$` → `%24`
   - `%` → `%25`

3. **白名單更新**: 修改 `appsettings.json` 中的 WhiteList 後需要重啟應用程式

4. **密碼原則**: 12碼密碼原則確保足夠的安全性，防止暴力破解

## 完整請求流程

```
用戶請求
    ↓
1. 參數格式驗證
   - year: 4位數字，2000-2099
   - taxId: 8或10位數字
   - whiteId: 12碼密碼原則
    ↓
2. 白名單檢查
   - whiteId 是否在 appsettings.json 的 WhiteList 中
    ↓
3. 獲取文檔
   - 根據 year 和 taxId 查找 PDF 文件
    ↓
4. 返回結果
   - 200 OK: 返回 PDF
   - 403 Forbidden: 不在白名單
   - 404 Not Found: 文件不存在
```
