# 创建测试用的简单文本文件（模拟PDF）
# 注意：实际使用时应该使用真实的 PDF 文件

# 创建测试文件
$testContent = @"
税务文档测试文件
Tax Document Test File

统编 (Tax ID): 12345678
年度 (Year): 2024
创建时间 (Created): $(Get-Date)

这是一个测试用文档。
This is a test document.
"@

# 写入文件（使用 .txt 扩展名但命名为 .pdf）
Set-Content -Path "D:\code\TaxDocumentAPI\taxdata\2024\12345678.pdf" -Value $testContent -Encoding UTF8

# 创建更多测试文件
$testContent2 = @"
税务文档测试文件
Tax Document Test File

统编 (Tax ID): 87654321
年度 (Year): 2024
创建时间 (Created): $(Get-Date)

这是第二个测试用文档。
This is the second test document.
"@

Set-Content -Path "D:\code\TaxDocumentAPI\taxdata\2024\87654321.pdf" -Value $testContent2 -Encoding UTF8

Write-Host "✅ 测试数据已创建:" -ForegroundColor Green
Write-Host "  - taxdata\2024\12345678.pdf" -ForegroundColor Gray
Write-Host "  - taxdata\2024\87654321.pdf" -ForegroundColor Gray
Write-Host ""
Write-Host "注意：这些是文本文件，实际生产环境应使用真实的 PDF 文件。" -ForegroundColor Yellow
