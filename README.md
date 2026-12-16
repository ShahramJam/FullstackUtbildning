# FullstackUtbildning – ASP.NET Core Web API Lab

This repository contains five sample projects demonstrating the different ways to build APIs and real-time services in **ASP.NET Core**, created as part of the *ASP.NET Core Web API* lecture assignment.

## Solution Structure

```text
FullstackUtbildning/
├── FullstackUtbildning.slnx
├── MinimalApi/             # Lightweight endpoints mapped directly in Program.cs
├── ControllerApi/          # Traditional MVC/API controllers using ControllerBase
├── MixedApi/               # Hybrid setup combining Minimal APIs and Controllers
├── GrpcApi/                # High-performance, contract-based RPC using Protocol Buffers
└── SignalRApi/             # Real-time, bidirectional WebSocket communication via Hubs
```

---

## Projects Overview & Endpoints

### 1. `MinimalApi`
Demonstrates compact endpoint routing directly inside `Program.cs` without controller classes.
* `GET /hello` → Returns `"Hej från Minimal API!"`
* `GET /hello/{name}` → Returns `"Hej {name}!"`

### 2. `ControllerApi`
Demonstrates structured routing using `[ApiController]`, `ControllerBase`, and HTTP method attributes (`Controllers/HelloController.cs`).
* `GET /api/hello` → Returns `"Hej från Controller API!"`
* `GET /api/hello/{name}` → Returns `"Hej {name}!"`

### 3. `MixedApi`
Demonstrates how Minimal APIs and Controllers can coexist within the same ASP.NET Core application.
* `GET /ping` → Minimal API (`"pong"`)
* `GET /minimal/test` → Minimal API (`{ "message": "Minimal API" }`)
* `GET /api/test` → Controller (`Controllers/TestController.cs` → `"Controller API!"`)

### 4. `GrpcApi`
Demonstrates contract-first service-to-service communication using `Protos/Greeter.proto` and `Services/GreeterService.cs`.
* **Service:** `greeter.Greeter`
* **RPC Method:** `SayHello(HelloRequest)` → Returns `HelloReply` (`"Hej {name}!"`)

### 5. `SignalRApi`
Demonstrates real-time server-push communication using `Hubs/ChatHub.cs` and a browser test client (`wwwroot/index.html`).
* **Hub Endpoint:** `/chat`
* **Server Method:** `SendMessage(string user, string message)`
* **Client Event:** `ReceiveMessage`

---

## Getting Started

### Prerequisites
* [.NET SDK](https://dotnet.microsoft.com/download) (NET 9 / .NET 10+)
* Visual Studio 2022/2026 or VS Code with C# Dev Kit

### Running a Project via CLI
Navigate to any project folder and start the application:

```bash
cd MinimalApi
dotnet run
```

*(Check the terminal output for the assigned `localhost` port, e.g., `http://localhost:5000` or `http://localhost:5123`.)*

### Testing the Endpoints

* **HTTP APIs (`MinimalApi`, `ControllerApi`, `MixedApi`):**
  ```bash
  curl http://localhost:<PORT>/hello
  curl http://localhost:<PORT>/api/hello/Michael
  curl http://localhost:<PORT>/ping
  ```
* **gRPC (`GrpcApi`):**
  Test using a .NET gRPC client, Visual Studio HTTP/gRPC client, or [`grpcurl`](https://github.com/fullstorydev/grpcurl):
  ```bash
  grpcurl -plaintext -d '{"name": "Michael"}' localhost:<PORT> greeter.Greeter/SayHello
  ```
* **SignalR (`SignalRApi`):**
  Run the `SignalRApi` project, open `http://localhost:<PORT>/index.html` in a browser, and press **F12** to view live messages in the developer console.

---

## Comparison Summary

| Approach | Best Suited For | Key Advantage |
| :--- | :--- | :--- |
| **Minimal API** | Microservices, small APIs, demos | Minimal boilerplate, fast setup |
| **Controllers** | Large, enterprise APIs | Clear separation of concerns, testability |
| **Mixed API** | Evolving applications | Flexibility to mix simple and structured routes |
| **gRPC** | Internal service-to-service calls | High performance, strict `.proto` contracts |
| **SignalR** | Chat, live dashboards, notifications | Instant two-way server-push communication |
