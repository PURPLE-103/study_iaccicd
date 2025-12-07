using Microsoft.Azure.Functions.Worker;
using Microsoft.Azure.Functions.Worker.Http;
using Microsoft.Extensions.Logging;
using System.Net;

namespace FunctionApp1
{
    public class HelloWorld
    {
        private readonly ILogger _logger;

        public HelloWorld(ILoggerFactory loggerFactory)
        {
            _logger = loggerFactory.CreateLogger<HelloWorld>();
        }

        [Function("HelloWorld")]
        public async Task<HttpResponseData> Run(
            [HttpTrigger(AuthorizationLevel.Function, "get", "post")] HttpRequestData req)
        {
            _logger.LogInformation("C# HTTP trigger function processed a request.");

            // 환경변수에서 설정값 읽기 (Azure Function App에서 설정됨)
            var storageConnectionString = Environment.GetEnvironmentVariable("STORAGE_CONNECTION_STRING");
            var customSetting = Environment.GetEnvironmentVariable("CUSTOM_SETTING") ?? "default-value";
            var environment = Environment.GetEnvironmentVariable("AZURE_FUNCTIONS_ENVIRONMENT") ?? "Development";

            var response = req.CreateResponse(HttpStatusCode.OK);
            response.Headers.Add("Content-Type", "application/json; charset=utf-8");

            await response.WriteStringAsync($@"{{
    ""message"": ""Hello World from Function App 1!"",
    ""environment"": ""{environment}"",
    ""customSetting"": ""{customSetting}"",
    ""storageConfigured"": {(!string.IsNullOrEmpty(storageConnectionString)).ToString().ToLower()}
}}");

            return response;
        }
    }
}
