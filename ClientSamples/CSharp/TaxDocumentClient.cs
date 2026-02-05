using System;
using System.IO;
using System.Net.Http;
using System.Text.Json;
using System.Threading.Tasks;

namespace TaxDocumentClient
{
    /// <summary>
    /// 稅務文檔 API 客戶端範例
    /// </summary>
    public class TaxDocumentApiClient
    {
        private readonly HttpClient _httpClient;
        private readonly string _baseUrl;

        public TaxDocumentApiClient(string baseUrl)
        {
            _baseUrl = baseUrl.TrimEnd('/');
            _httpClient = new HttpClient();
        }

        /// <summary>
        /// 下載稅務文檔
        /// </summary>
        /// <param name="year">年度（例如：2024）</param>
        /// <param name="taxId">統編（8位或10位，可含文字或數字）</param>
        /// <param name="whiteId">白名單（12碼密碼）</param>
        /// <param name="outputPath">輸出檔案路徑</param>
        /// <returns>下載結果</returns>
        public async Task<DownloadResult> DownloadDocumentAsync(string year, string taxId, string whiteId, string outputPath)
        {
            try
            {
                var url = $"{_baseUrl}/api/taxdocument/{year}/{taxId}/{whiteId}";
                Console.WriteLine($"正在請求：{url}");

                var response = await _httpClient.GetAsync(url);

                if (response.IsSuccessStatusCode)
                {
                    // 成功：儲存 PDF 檔案
                    var content = await response.Content.ReadAsByteArrayAsync();
                    await File.WriteAllBytesAsync(outputPath, content);

                    Console.WriteLine($"✅ 成功下載文檔到：{outputPath}");
                    Console.WriteLine($"   檔案大小：{content.Length} bytes");

                    return new DownloadResult
                    {
                        Success = true,
                        Message = "文檔下載成功",
                        FilePath = outputPath,
                        FileSize = content.Length
                    };
                }
                else
                {
                    // 失敗：解析錯誤訊息
                    var errorContent = await response.Content.ReadAsStringAsync();
                    var errorResponse = JsonSerializer.Deserialize<ErrorResponse>(errorContent);

                    Console.WriteLine($"❌ 請求失敗 (HTTP {(int)response.StatusCode})");
                    Console.WriteLine($"   錯誤訊息：{errorResponse?.Message ?? errorContent}");

                    return new DownloadResult
                    {
                        Success = false,
                        Message = errorResponse?.Message ?? "未知錯誤",
                        ErrorCode = errorResponse?.ErrorCode,
                        StatusCode = (int)response.StatusCode
                    };
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ 發生異常：{ex.Message}");
                return new DownloadResult
                {
                    Success = false,
                    Message = ex.Message,
                    ErrorCode = "EXCEPTION"
                };
            }
        }

        /// <summary>
        /// 健康檢查
        /// </summary>
        public async Task<bool> HealthCheckAsync()
        {
            try
            {
                var url = $"{_baseUrl}/api/taxdocument/health";
                var response = await _httpClient.GetAsync(url);
                return response.IsSuccessStatusCode;
            }
            catch
            {
                return false;
            }
        }
    }

    // 下載結果類別
    public class DownloadResult
    {
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;
        public string? ErrorCode { get; set; }
        public int? StatusCode { get; set; }
        public string? FilePath { get; set; }
        public long? FileSize { get; set; }
    }

    // API 錯誤響應類別
    public class ErrorResponse
    {
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;
        public string? ErrorCode { get; set; }
    }

    // 主程式範例
    class Program
    {
        static async Task Main(string[] args)
        {
            Console.WriteLine("===========================================");
            Console.WriteLine("稅務文檔 API 客戶端範例");
            Console.WriteLine("===========================================");
            Console.WriteLine();

            // 建立客戶端（請修改為實際的 API 位址）
            var client = new TaxDocumentApiClient("http://localhost:5045");

            // 1. 健康檢查
            Console.WriteLine(">>> 測試 1: 健康檢查");
            bool isHealthy = await client.HealthCheckAsync();
            Console.WriteLine(isHealthy ? "✅ API 服務正常\n" : "❌ API 服務異常\n");

            if (!isHealthy)
            {
                Console.WriteLine("API 服務無法連接，請檢查服務是否啟動。");
                return;
            }

            // 2. 成功案例：下載存在的文檔
            Console.WriteLine(">>> 測試 2: 下載文檔（白名單有效，檔案存在）");
            var result1 = await client.DownloadDocumentAsync(
                year: "2024",
                taxId: "12345678",
                whiteId: "Abc123!@Pass",
                outputPath: "downloads/12345678_2024.pdf"
            );
            Console.WriteLine();

            // 3. 白名單拒絕案例
            Console.WriteLine(">>> 測試 3: 白名單拒絕測試");
            var result2 = await client.DownloadDocumentAsync(
                year: "2024",
                taxId: "12345678",
                whiteId: "Invalid@123Pass",  // 不在白名單中
                outputPath: "downloads/test_denied.pdf"
            );
            Console.WriteLine();

            // 4. 檔案不存在案例
            Console.WriteLine(">>> 測試 4: 檔案不存在測試");
            var result3 = await client.DownloadDocumentAsync(
                year: "2023",
                taxId: "12345678",
                whiteId: "Abc123!@Pass",
                outputPath: "downloads/12345678_2023.pdf"
            );
            Console.WriteLine();

            // 5. 參數錯誤案例 - taxId 長度錯誤
            Console.WriteLine(">>> 測試 5: taxId 長度錯誤測試");
            var result4 = await client.DownloadDocumentAsync(
                year: "2024",
                taxId: "123",  // 長度錯誤，應為8或10位
                whiteId: "Abc123!@Pass",
                outputPath: "downloads/invalid.pdf"
            );
            Console.WriteLine();

            // 6. whiteId 格式錯誤案例
            Console.WriteLine(">>> 測試 6: whiteId 格式錯誤測試");
            var result5 = await client.DownloadDocumentAsync(
                year: "2024",
                taxId: "12345678",
                whiteId: "abc123",  // 缺少大寫、特殊字符，且長度不足
                outputPath: "downloads/invalid2.pdf"
            );
            Console.WriteLine();

            Console.WriteLine("===========================================");
            Console.WriteLine("測試完成！");
            Console.WriteLine("===========================================");
        }
    }
}
