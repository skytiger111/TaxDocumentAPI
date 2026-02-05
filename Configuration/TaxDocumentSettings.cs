namespace TaxDocumentAPI.Configuration;

public class TaxDocumentSettings
{
    public string BaseDirectory { get; set; } = "taxdata";
    public string LogDirectory { get; set; } = "logs";
    public int LogRetentionDays { get; set; } = 30;
    public List<string> WhiteList { get; set; } = new();
    public YearRange AllowedYearRange { get; set; } = new();
}

public class YearRange
{
    public int Min { get; set; } = 2000;
    public int Max { get; set; } = 2099;
}
