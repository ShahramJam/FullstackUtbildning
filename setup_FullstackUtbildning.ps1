$ErrorActionPreference = "Stop"

# 1. Create Solution
dotnet new sln -n FullstackUtbildning

# 2. Create Projects
dotnet new webapi -n MinimalApi --no-openapi
dotnet new webapi -n ControllerApi --use-controllers --no-openapi
dotnet new webapi -n MixedApi --use-controllers --no-openapi
dotnet new grpc -n GrpcApi
dotnet new web -n SignalRApi

# 3. Add Projects to Solution
dotnet sln FullstackUtbildning.sln add MinimalApi/MinimalApi.csproj ControllerApi/ControllerApi.csproj MixedApi/MixedApi.csproj GrpcApi/GrpcApi.csproj SignalRApi/SignalRApi.csproj

# 4. Populate MinimalApi
Set-Content -Path "MinimalApi/Program.cs" -Encoding UTF8 -Value @'
var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapGet("/hello", () => "Hej från Minimal API!");
app.MapGet("/hello/{name}", (string name) => $"Hej {name}!");

app.Run();
'@

# 5. Populate ControllerApi
Remove-Item "ControllerApi/Controllers/WeatherForecastController.cs", "ControllerApi/WeatherForecast.cs" -ErrorAction SilentlyContinue
Set-Content -Path "ControllerApi/Program.cs" -Encoding UTF8 -Value @'
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();

var app = builder.Build();

app.MapControllers();
app.Run();
'@

Set-Content -Path "ControllerApi/Controllers/HelloController.cs" -Encoding UTF8 -Value @'
using Microsoft.AspNetCore.Mvc;

namespace ControllerApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class HelloController : ControllerBase
{
    [HttpGet]
    public IActionResult Get()
    {
        return Ok("Hej från Controller API!");
    }

    [HttpGet("{name}")]
    public IActionResult GetName(string name)
    {
        return Ok($"Hej {name}!");
    }
}
'@

# 6. Populate MixedApi
Remove-Item "MixedApi/Controllers/WeatherForecastController.cs", "MixedApi/WeatherForecast.cs" -ErrorAction SilentlyContinue
Set-Content -Path "MixedApi/Program.cs" -Encoding UTF8 -Value @'
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();

var app = builder.Build();

// Minimal API
app.MapGet("/ping", () => "pong");
app.MapGet("/minimal/test", () => new { message = "Minimal API" });

// Controllers
app.MapControllers();

app.Run();
'@

Set-Content -Path "MixedApi/Controllers/TestController.cs" -Encoding UTF8 -Value @'
using Microsoft.AspNetCore.Mvc;

namespace MixedApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class TestController : ControllerBase
{
    [HttpGet]
    public IActionResult Get()
    {
        return Ok("Controller API!");
    }
}
'@

# 7. Populate GrpcApi
Remove-Item "GrpcApi/Protos/greet.proto" -ErrorAction SilentlyContinue
Set-Content -Path "GrpcApi/Protos/Greeter.proto" -Encoding UTF8 -Value @'
syntax = "proto3";

option csharp_namespace = "GrpcApi";

package greeter;

service Greeter {
  rpc SayHello (HelloRequest) returns (HelloReply);
}

message HelloRequest {
  string name = 1;
}

message HelloReply {
  string message = 1;
}
'@

(Get-Content "GrpcApi/GrpcApi.csproj") -replace 'Protos\\greet.proto', 'Protos\Greeter.proto' | Set-Content "GrpcApi/GrpcApi.csproj" -Encoding UTF8

Set-Content -Path "GrpcApi/Services/GreeterService.cs" -Encoding UTF8 -Value @'
using Grpc.Core;

namespace GrpcApi.Services;

public class GreeterService : Greeter.GreeterBase
{
    public override Task<HelloReply> SayHello(HelloRequest request, ServerCallContext context)
    {
        return Task.FromResult(new HelloReply 
        { 
            Message = $"Hej {request.Name}!" 
        });
    }
}
'@

Set-Content -Path "GrpcApi/Program.cs" -Encoding UTF8 -Value @'
using GrpcApi.Services;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddGrpc();

var app = builder.Build();

app.MapGrpcService<GreeterService>();
app.MapGet("/", () => "Communication with gRPC endpoints must be made through a gRPC client.");

app.Run();
'@

# 8. Populate SignalRApi
New-Item -ItemType Directory -Force -Path "SignalRApi/Hubs", "SignalRApi/wwwroot" | Out-Null

Set-Content -Path "SignalRApi/Hubs/ChatHub.cs" -Encoding UTF8 -Value @'
using Microsoft.AspNetCore.SignalR;

namespace SignalRApi.Hubs;

public class ChatHub : Hub
{
    public async Task SendMessage(string user, string message)
    {
        await Clients.All.SendAsync("ReceiveMessage", user, message);
    }
}
'@

Set-Content -Path "SignalRApi/Program.cs" -Encoding UTF8 -Value @'
using SignalRApi.Hubs;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSignalR();

var app = builder.Build();

app.UseStaticFiles();
app.MapHub<ChatHub>("/chat");

app.Run();
'@

Set-Content -Path "SignalRApi/wwwroot/index.html" -Encoding UTF8 -Value @'
<!DOCTYPE html>
<html>
<head>
    <title>SignalR Test</title>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/microsoft-signalr/8.0.0/signalr.min.js"></script>
</head>
<body>
    <h2>Öppna webbläsarens konsol (F12) för att se meddelanden</h2>
    <script>
        const connection = new signalR.HubConnectionBuilder()
            .withUrl("/chat")
            .build();

        connection.on("ReceiveMessage", (user, message) => {
            console.log(`${user}: ${message}`);
        });

        connection.start().then(() => {
            connection.send("SendMessage", "Michael", "Hej alla!");
        });
    </script>
</body>
</html>
'@

Write-Host "FullstackUtbildning solution created successfully!" -ForegroundColor Green
