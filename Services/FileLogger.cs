using Microsoft.Extensions.Options;
using TaxDocumentAPI.Configuration;

namespace TaxDocumentAPI.Services;

public class FileLogger : IFileLogger
{
    private readonly string _logDirectory;
    private static readonly SemaphoreSlim _semaphore = new(1, 1);

    public FileLogger(IOptions<TaxDocumentSettings> settings)
    {
        _logDirectory = settings.Value.LogDirectory;
        
        // 确保日志目录存在
        if (!Directory.Exists(_logDirectory))
        {
            Directory.CreateDirectory(_logDirectory);
        }
    }

    public async Task LogAsync(string level, string message)
    {
        var logFileName = $"{DateTime.Now:yyyyMMdd}log.txt";
        var logFilePath = Path.Combine(_logDirectory, logFileName);

        var logEntry = $"[{DateTime.Now:yyyy-MM-dd HH:mm:ss}] [{level}] {message}";

        // 使用信号量确保线程安全
        await _semaphore.WaitAsync();
        try
        {
            await File.AppendAllTextAsync(logFilePath, logEntry + Environment.NewLine);
        }
        finally
        {
            _semaphore.Release();
        }
    }

    public async Task LogRequestAsync(string year, string taxId, string ipAddress, string result)
    {
        var message = $"Year: {year}, TaxId: {taxId}, IP: {ipAddress}, Result: {result}";
        await LogAsync("INFO", message);
    }
}
