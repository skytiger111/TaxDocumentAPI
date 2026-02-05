using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Options;
using TaxDocumentAPI.Configuration;

namespace TaxDocumentAPI.Services;

public class WhiteListService : IWhiteListService
{
    private readonly IMemoryCache _cache;
    private readonly TaxDocumentSettings _settings;
    private const string CACHE_KEY = "tax_whitelist";
    private const int CACHE_MINUTES = 10;

    public WhiteListService(IMemoryCache cache, IOptions<TaxDocumentSettings> settings)
    {
        _cache = cache;
        _settings = settings.Value;
    }

    public Task<bool> IsInWhiteListAsync(string taxId)
    {
        // 从缓存获取白名单
        if (!_cache.TryGetValue(CACHE_KEY, out HashSet<string>? whiteList))
        {
            whiteList = new HashSet<string>(_settings.WhiteList);
            _cache.Set(CACHE_KEY, whiteList, TimeSpan.FromMinutes(CACHE_MINUTES));
        }

        return Task.FromResult(whiteList?.Contains(taxId) ?? false);
    }
}
