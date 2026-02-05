using TaxDocumentAPI.Configuration;
using TaxDocumentAPI.Services;

var builder = WebApplication.CreateBuilder(args);

// 添加服务到容器
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// 添加内存缓存
builder.Services.AddMemoryCache();

// 配置绑定
builder.Services.Configure<TaxDocumentSettings>(
    builder.Configuration.GetSection("TaxDocumentSettings"));

// 注册自定义服务
builder.Services.AddSingleton<IFileLogger, FileLogger>();
builder.Services.AddSingleton<IWhiteListService, WhiteListService>();
builder.Services.AddScoped<ITaxDocumentService, TaxDocumentService>();

// 添加 CORS（如果需要）
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

var app = builder.Build();

// 配置 HTTP 请求管道
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();

app.UseCors("AllowAll");

app.UseAuthorization();

app.MapControllers();

app.Run();
