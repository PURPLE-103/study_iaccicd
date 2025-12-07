using Microsoft.Azure.Functions.Worker;
using Microsoft.Azure.Functions.Worker.Http;
using Microsoft.Extensions.Logging;
using System.Net;

namespace FunctionApp2
{
    public class HealthCheck
    {
        private readonly ILogger _logger;

        public HealthCheck(ILoggerFactory loggerFactory)
        {
            _logger = loggerFactory.CreateLogger<HealthCheck>();
        }

        [Function("HealthCheck")]
        public async Task<HttpResponseData> Run(
            [HttpTrigger(AuthorizationLevel.Anonymous, "get")] HttpRequestData req)
        {
            _logger.LogInformation("Health check request received.");

            // 환경변수에서 설정값 읽기
            var serviceBusConnection = Environment.GetEnvironmentVariable("SERVICEBUS_CONNECTION_STRING");
            var blobStorageConnection = Environment.GetEnvironmentVariable("BLOB_STORAGE_CONNECTION_STRING");
            var environment = Environment.GetEnvironmentVariable("AZURE_FUNCTIONS_ENVIRONMENT") ?? "Development";

            var response = req.CreateResponse(HttpStatusCode.OK);
            response.Headers.Add("Content-Type", "application/json; charset=utf-8");

            await response.WriteStringAsync($@"{{
    ""status"": ""healthy"",
    ""message"": ""Hello World from Function App 2!"",
    ""environment"": ""{environment}"",
    ""serviceBusConfigured"": {(!string.IsNullOrEmpty(serviceBusConnection)).ToString().ToLower()},
    ""blobStorageConfigured"": {(!string.IsNullOrEmpty(blobStorageConnection)).ToString().ToLower()},
    ""timestamp"": ""{DateTime.UtcNow:O}""
}}");

            return response;
        }
    }
}
