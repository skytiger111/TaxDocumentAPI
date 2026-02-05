namespace TaxDocumentAPI.Services;

public interface IWhiteListService
{
    Task<bool> IsInWhiteListAsync(string taxId);
}
