// ============================================
// 개발 환경 파라미터 파일
// ============================================
// 사용법: az deployment group create --template-file main.bicep --parameters main.dev.bicepparam
//
// [참고] React 환경변수(REACT_APP_*)는 빌드 타임에 주입되므로
// 여기서 설정하지 않습니다. CI/CD 파이프라인의 빌드 스텝에서 설정하세요.

using 'main.bicep'

// 기본 설정
param projectName = 'myproject'
param environment = 'dev'
param location = 'koreacentral'

// App Service Plan (개발 환경은 저렴한 SKU 사용)
param appServicePlanSku = 'B1'

// ============================================
// Web App 런타임 설정 (선택사항)
// ============================================
// React 환경변수가 아닌, 런타임에 필요한 설정만 여기서 지정
param webAppAdditionalSettings = {}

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
