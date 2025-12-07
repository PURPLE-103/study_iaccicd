// ============================================
// 프로덕션 환경 파라미터 파일
// ============================================
// 사용법: az deployment group create --template-file main.bicep --parameters main.prod.bicepparam
// 주의: 프로덕션 배포 전 반드시 검토 필요!

using 'main.bicep'

// 기본 설정
param projectName = 'myproject'
param environment = 'prod'
param location = 'koreacentral'

// App Service Plan (프로덕션은 Premium SKU 권장)
param appServicePlanSku = 'P1v3'

// ============================================
// Web App 환경변수
// ============================================
param webAppApiUrl = ''

param webAppAdditionalSettings = {
  REACT_APP_GA_TRACKING_ID: 'UA-YYYYYYYY-Y'
  REACT_APP_FEATURE_FLAG_NEW_UI: 'true'
  // 프로덕션 전용 설정
  REACT_APP_SENTRY_DSN: 'https://xxx@sentry.io/yyy'
}

// ============================================
// Function App 1 환경변수
// ============================================
param functionApp1CustomSetting = 'prod-custom-value'

param functionApp1AdditionalSettings = {
  DEBUG_MODE: 'false'
  LOG_LEVEL: 'Warning'
  MAX_RETRY_COUNT: '10'
  // 프로덕션 보안 설정
  REQUIRE_HTTPS: 'true'
}

// ============================================
// Function App 2 환경변수
// ============================================
// 프로덕션: 매 10분마다 실행
param functionApp2TimerSchedule = '0 */10 * * * *'
param functionApp2ServiceBusConnection = ''

param functionApp2AdditionalSettings = {
  BATCH_SIZE: '100'
  PROCESSING_TIMEOUT_SECONDS: '120'
  // 프로덕션 안정성 설정
  ENABLE_DEAD_LETTER_QUEUE: 'true'
}
