using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Logging;

namespace FunctionApp2
{
    public class TimerTrigger
    {
        private readonly ILogger _logger;

        public TimerTrigger(ILoggerFactory loggerFactory)
        {
            _logger = loggerFactory.CreateLogger<TimerTrigger>();
        }

        // 환경변수 TIMER_SCHEDULE로 cron 표현식 설정 가능
        // 기본값: 매 5분마다 실행
        [Function("ScheduledTask")]
        public void Run([TimerTrigger("%TIMER_SCHEDULE%")] TimerInfo timerInfo)
        {
            _logger.LogInformation($"Timer trigger function executed at: {DateTime.UtcNow}");

            if (timerInfo.ScheduleStatus is not null)
            {
                _logger.LogInformation($"Next timer schedule at: {timerInfo.ScheduleStatus.Next}");
            }
        }
    }
}
