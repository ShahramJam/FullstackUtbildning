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
