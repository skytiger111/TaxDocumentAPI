namespace TaxDocumentAPI.Services;

public interface IFileLogger
{
    Task LogAsync(string level, string message);
    Task LogRequestAsync(string year, string taxId, string ipAddress, string result);
}
