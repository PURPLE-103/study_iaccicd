// ============================================
// 스테이징 환경 파라미터 파일
// ============================================
// 사용법: az deployment group create --template-file main.bicep --parameters main.staging.bicepparam

using 'main.bicep'

// 기본 설정
param projectName = 'myproject'
param environment = 'staging'
param location = 'koreacentral'

// App Service Plan (스테이징은 프로덕션과 유사한 SKU)
param appServicePlanSku = 'S1'

// ============================================
// Web App 환경변수
// ============================================
param webAppApiUrl = ''

param webAppAdditionalSettings = {
  REACT_APP_GA_TRACKING_ID: 'UA-XXXXXXXX-X'
  REACT_APP_FEATURE_FLAG_NEW_UI: 'true'
}

// ============================================
// Function App 1 환경변수
// ============================================
param functionApp1CustomSetting = 'staging-custom-value'

param functionApp1AdditionalSettings = {
  DEBUG_MODE: 'false'
  LOG_LEVEL: 'Information'
  MAX_RETRY_COUNT: '5'
}

// ============================================
// Function App 2 환경변수
// ============================================
// 스테이징: 매 5분마다 실행
param functionApp2TimerSchedule = '0 */5 * * * *'
param functionApp2ServiceBusConnection = ''

param functionApp2AdditionalSettings = {
  BATCH_SIZE: '50'
  PROCESSING_TIMEOUT_SECONDS: '60'
}
