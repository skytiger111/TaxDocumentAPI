namespace TaxDocumentAPI.Models;

public class TaxDocumentResponse
{
    public bool Success { get; set; }
    public string Message { get; set; } = string.Empty;
    public string? ErrorCode { get; set; }
}
