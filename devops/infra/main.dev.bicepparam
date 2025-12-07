// ============================================
// 개발 환경 파라미터 파일
// ============================================
// 사용법: az deployment group create --template-file main.bicep --parameters main.dev.bicepparam

using 'main.bicep'

// 기본 설정
param projectName = 'myproject'
param environment = 'dev'
param location = 'koreacentral'

// App Service Plan (개발 환경은 저렴한 SKU 사용)
param appServicePlanSku = 'B1'

// ============================================
// Web App 환경변수
// ============================================
// API URL은 비워두면 자동으로 Function App 1 URL 사용
param webAppApiUrl = ''

// 추가 환경변수 예시
param webAppAdditionalSettings = {
  // Google Analytics 같은 추가 설정
  REACT_APP_GA_TRACKING_ID: 'UA-XXXXXXXX-X'
  REACT_APP_FEATURE_FLAG_NEW_UI: 'true'
}

// ============================================
// Function App 1 환경변수
// ============================================
param functionApp1CustomSetting = 'dev-custom-value'

param functionApp1AdditionalSettings = {
  // 개발 환경 전용 설정
  DEBUG_MODE: 'true'
  LOG_LEVEL: 'Debug'
  MAX_RETRY_COUNT: '3'
}

// ============================================
// Function App 2 환경변수
// ============================================
// 개발 환경: 매 1분마다 실행
param functionApp2TimerSchedule = '0 */1 * * * *'

// Service Bus 연결 (실제 값은 Azure Pipeline에서 변수로 주입)
param functionApp2ServiceBusConnection = ''

param functionApp2AdditionalSettings = {
  // 배치 처리 설정
  BATCH_SIZE: '10'
  PROCESSING_TIMEOUT_SECONDS: '30'
}
