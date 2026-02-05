namespace TaxDocumentAPI.Services;

public interface ITaxDocumentService
{
    Task<Stream?> GetDocumentAsync(string year, string taxId);
}
