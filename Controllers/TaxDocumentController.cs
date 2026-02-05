using Microsoft.AspNetCore.Mvc;
using System.Text.RegularExpressions;
using TaxDocumentAPI.Models;
using TaxDocumentAPI.Services;
using Microsoft.Extensions.Options;
using TaxDocumentAPI.Configuration;

namespace TaxDocumentAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public class TaxDocumentController : ControllerBase
{
    private readonly ITaxDocumentService _documentService;
    private readonly IWhiteListService _whiteListService;
    private readonly IFileLogger _logger;
    private readonly TaxDocumentSettings _settings;

    public TaxDocumentController(
        ITaxDocumentService documentService,
        IWhiteListService whiteListService,
        IFileLogger logger,
        IOptions<TaxDocumentSettings> settings)
    {
        _documentService = documentService;
        _whiteListService = whiteListService;
        _logger = logger;
        _settings = settings.Value;
    }

    /// <summary>
    /// 獲取稅務文檔
    /// </summary>
    /// <param name="year">年度 (例如: 2024)</param>
    /// <param name="taxId">統編 (8位或10位，如 12345678 或 G121201791)</param>
    /// <param name="whiteId">白名單 (12碼密碼，需包含大小寫字母、數字及特殊字符)</param>
    /// <returns>PDF文檔或錯誤信息</returns>
    [HttpGet("{year}/{taxId}/{whiteId}")]
    [ProducesResponseType(typeof(FileStreamResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(TaxDocumentResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(TaxDocumentResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(TaxDocumentResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetDocument(string year, string taxId, string whiteId)
    {
        var ipAddress = HttpContext.Connection.RemoteIpAddress?.ToString() ?? "Unknown";

        // 1. 記錄請求
        await _logger.LogAsync("INFO", 
            $"Request received - Year: {year}, TaxId: {taxId}, WhiteId: {whiteId}, IP: {ipAddress}");

        // 2. 參數驗證
        var validationError = ValidateParameters(year, taxId, whiteId);
        if (validationError != null)
        {
            await _logger.LogAsync("ERROR", 
                $"Invalid parameter - Year: {year}, TaxId: {taxId}, WhiteId: {whiteId}, IP: {ipAddress}");
            return BadRequest(validationError);
        }

        // 3. 白名單驗證
        if (!await _whiteListService.IsInWhiteListAsync(whiteId))
        {
            await _logger.LogAsync("WARNING", 
                $"Access denied - WhiteId: {whiteId} not in whitelist, IP: {ipAddress}");
            return StatusCode(StatusCodes.Status403Forbidden, new TaxDocumentResponse
            {
                Success = false,
                Message = "拒絕提供",
                ErrorCode = "ACCESS_DENIED"
            });
        }

        // 4. 獲取文檔
        var stream = await _documentService.GetDocumentAsync(year, taxId);

        if (stream == null)
        {
            await _logger.LogAsync("ERROR", 
                $"Document not found - Year: {year}, TaxId: {taxId}, IP: {ipAddress}");
            return NotFound(new TaxDocumentResponse
            {
                Success = false,
                Message = "查無資料",
                ErrorCode = "DOCUMENT_NOT_FOUND"
            });
        }

        // 5. 成功返回
        await _logger.LogAsync("SUCCESS", 
            $"Document returned - Year: {year}, TaxId: {taxId}, WhiteId: {whiteId}, IP: {ipAddress}");

        return File(stream, "application/pdf", $"{taxId}_{year}.pdf");
    }

    /// <summary>
    /// 驗證參數格式
    /// </summary>
    private TaxDocumentResponse? ValidateParameters(string year, string taxId, string whiteId)
    {
        // 年度驗證：4位數字，在允許範圍內
        if (!Regex.IsMatch(year, @"^\d{4}$") || 
            !int.TryParse(year, out int yearInt) ||
            yearInt < _settings.AllowedYearRange.Min || 
            yearInt > _settings.AllowedYearRange.Max)
        {
            return new TaxDocumentResponse
            {
                Success = false,
                Message = $"年度格式錯誤，應為 {_settings.AllowedYearRange.Min}-{_settings.AllowedYearRange.Max} 之間的四位數字",
                ErrorCode = "INVALID_YEAR"
            };
        }

        // 統編驗證：長度為8位或10位
        if (string.IsNullOrEmpty(taxId) || (taxId.Length != 8 && taxId.Length != 10))
        {
            return new TaxDocumentResponse
            {
                Success = false,
                Message = "統編格式錯誤，長度應為8位或10位",
                ErrorCode = "INVALID_TAX_ID"
            };
        }

        // 白名單驗證：12碼密碼原則（必須包含大小寫字母、數字、特殊字符）
        if (string.IsNullOrEmpty(whiteId) || whiteId.Length != 12)
        {
            return new TaxDocumentResponse
            {
                Success = false,
                Message = "白名單格式錯誤，應為12碼",
                ErrorCode = "INVALID_WHITE_ID_LENGTH"
            };
        }

        // 檢查是否包含至少一個大寫字母
        if (!Regex.IsMatch(whiteId, @"[A-Z]"))
        {
            return new TaxDocumentResponse
            {
                Success = false,
                Message = "白名單格式錯誤，需包含至少一個大寫字母",
                ErrorCode = "INVALID_WHITE_ID_UPPERCASE"
            };
        }

        // 檢查是否包含至少一個小寫字母
        if (!Regex.IsMatch(whiteId, @"[a-z]"))
        {
            return new TaxDocumentResponse
            {
                Success = false,
                Message = "白名單格式錯誤，需包含至少一個小寫字母",
                ErrorCode = "INVALID_WHITE_ID_LOWERCASE"
            };
        }

        // 檢查是否包含至少一個數字
        if (!Regex.IsMatch(whiteId, @"\d"))
        {
            return new TaxDocumentResponse
            {
                Success = false,
                Message = "白名單格式錯誤，需包含至少一個數字",
                ErrorCode = "INVALID_WHITE_ID_DIGIT"
            };
        }

        // 檢查是否包含至少一個特殊字符
        if (!Regex.IsMatch(whiteId, @"[!@#$%^&*()_+\-=\[\]{};':""\\|,.<>/?]"))
        {
            return new TaxDocumentResponse
            {
                Success = false,
                Message = "白名單格式錯誤，需包含至少一個特殊字符 (!@#$%^&*等)",
                ErrorCode = "INVALID_WHITE_ID_SPECIAL"
            };
        }

        return null;
    }

    /// <summary>
    /// 健康檢查端點
    /// </summary>
    [HttpGet("health")]
    public IActionResult Health()
    {
        return Ok(new { status = "healthy", timestamp = DateTime.Now });
    }
}
