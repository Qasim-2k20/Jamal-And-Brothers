var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddCors(options => options.AddPolicy("web", policy =>
    policy.WithOrigins("http://localhost:5173", "http://localhost:5174")
          .AllowAnyHeader().AllowAnyMethod()));

var app = builder.Build();

app.UseCors("web");
app.UseSwagger();
app.UseSwaggerUI();
app.MapControllers();
app.MapGet("/api/v1/health", () => new
{
    status = "healthy",
    service = "Jamal & Brothers Accounting API",
    currency = "PKR",
    timestamp = DateTimeOffset.UtcNow
});

app.Run();
