using Microsoft.Extensions.Options;
using TaxDocumentAPI.Configuration;

namespace TaxDocumentAPI.Services;

public class TaxDocumentService : ITaxDocumentService
{
    private readonly string _baseDirectory;

    public TaxDocumentService(IOptions<TaxDocumentSettings> settings)
    {
        _baseDirectory = settings.Value.BaseDirectory;
    }

    public async Task<Stream?> GetDocumentAsync(string year, string taxId)
    {
        // 构建文件路径：taxdata\yyyy\统编.pdf
        var filePath = Path.Combine(_baseDirectory, year, $"{taxId}.pdf");

        // 安全性检查：防止路径遍历攻击
        var fullPath = Path.GetFullPath(filePath);
        var basePath = Path.GetFullPath(_baseDirectory);

        if (!fullPath.StartsWith(basePath, StringComparison.OrdinalIgnoreCase))
        {
            return null;
        }

        // 检查文件是否存在
        if (!File.Exists(fullPath))
        {
            return null;
        }

        // 返回文件流
        return await Task.FromResult(new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.Read));
    }
}
