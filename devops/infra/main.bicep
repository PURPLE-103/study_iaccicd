// ============================================
// Azure 인프라 메인 템플릿
// ============================================
// 이 템플릿은 다음 리소스를 배포합니다:
// - Storage Account (공유 스토리지)
// - App Service Plan (Web App, Function App 공유)
// - Application Insights (모니터링)
// - Web App (React 프론트엔드)
// - Function App 1 (백엔드 API)
// - Function App 2 (백그라운드 작업)

targetScope = 'resourceGroup'

// ============================================
// 기본 파라미터
// ============================================
@description('프로젝트 이름 (리소스 명명에 사용)')
param projectName string

@description('환경 이름')
@allowed([
  'dev'
  'staging'
  'prod'
])
param environment string = 'dev'

@description('배포 위치')
param location string = resourceGroup().location

// ============================================
// App Service Plan 설정
// ============================================
@description('App Service Plan SKU')
param appServicePlanSku string = 'B1'

// ============================================
// Web App 환경변수
// ============================================
@description('Web App - API URL')
param webAppApiUrl string = ''

@description('Web App - 추가 환경변수')
param webAppAdditionalSettings object = {}

// ============================================
// Function App 1 환경변수
// ============================================
@description('Function App 1 - 커스텀 설정값')
param functionApp1CustomSetting string = ''

@description('Function App 1 - 추가 환경변수')
param functionApp1AdditionalSettings object = {}

// ============================================
// Function App 2 환경변수
// ============================================
@description('Function App 2 - 타이머 스케줄 (cron 표현식)')
param functionApp2TimerSchedule string = '0 */5 * * * *'

@description('Function App 2 - Service Bus 연결 문자열')
@secure()
param functionApp2ServiceBusConnection string = ''

@description('Function App 2 - 추가 환경변수')
param functionApp2AdditionalSettings object = {}

// ============================================
// 공통 태그
// ============================================
var commonTags = {
  Project: projectName
  Environment: environment
  ManagedBy: 'Bicep'
  DeployedAt: utcNow('yyyy-MM-dd')
}

// 리소스 명명 규칙
var nameSuffix = '${projectName}-${environment}'
var storageAccountName = replace('st${projectName}${environment}', '-', '')
var appServicePlanName = 'asp-${nameSuffix}'
var appInsightsName = 'appi-${nameSuffix}'
var webAppName = 'app-web-${nameSuffix}'
var functionApp1Name = 'func-api-${nameSuffix}'
var functionApp2Name = 'func-worker-${nameSuffix}'

// ============================================
// Storage Account
// ============================================
module storageAccount 'modules/storageAccount.bicep' = {
  name: 'storageAccountDeployment'
  params: {
    storageAccountName: take(storageAccountName, 24) // Storage Account 이름은 24자 제한
    location: location
    skuName: 'Standard_LRS'
    tags: commonTags
  }
}

// ============================================
// App Service Plan
// ============================================
module appServicePlan 'modules/appServicePlan.bicep' = {
  name: 'appServicePlanDeployment'
  params: {
    appServicePlanName: appServicePlanName
    location: location
    skuName: appServicePlanSku
    osType: 'Linux'
    tags: commonTags
  }
}

// ============================================
// Application Insights
// ============================================
module appInsights 'modules/applicationInsights.bicep' = {
  name: 'appInsightsDeployment'
  params: {
    appInsightsName: appInsightsName
    location: location
    tags: commonTags
  }
}

// ============================================
// Web App
// ============================================
module webApp 'modules/webApp.bicep' = {
  name: 'webAppDeployment'
  params: {
    webAppName: webAppName
    location: location
    appServicePlanId: appServicePlan.outputs.appServicePlanId
    tags: commonTags

    // 환경변수 설정
    apiUrl: empty(webAppApiUrl) ? 'https://${functionApp1Name}.azurewebsites.net' : webAppApiUrl
    environmentName: environment

    // 추가 환경변수
    additionalAppSettings: webAppAdditionalSettings
  }
}

// ============================================
// Function App 1 (API)
// ============================================
module functionApp1 'modules/functionApp.bicep' = {
  name: 'functionApp1Deployment'
  params: {
    functionAppName: functionApp1Name
    location: location
    appServicePlanId: appServicePlan.outputs.appServicePlanId
    storageConnectionString: storageAccount.outputs.connectionString
    appInsightsInstrumentationKey: appInsights.outputs.instrumentationKey
    appInsightsConnectionString: appInsights.outputs.connectionString
    tags: commonTags

    // 환경변수 설정
    environmentName: environment == 'prod' ? 'Production' : (environment == 'staging' ? 'Staging' : 'Development')

    // 커스텀 환경변수
    customAppSettings: union({
      STORAGE_CONNECTION_STRING: storageAccount.outputs.connectionString
      CUSTOM_SETTING: functionApp1CustomSetting
      ALLOWED_ORIGINS: webApp.outputs.url
    }, functionApp1AdditionalSettings)
  }
}

// ============================================
// Function App 2 (Worker)
// ============================================
module functionApp2 'modules/functionApp.bicep' = {
  name: 'functionApp2Deployment'
  params: {
    functionAppName: functionApp2Name
    location: location
    appServicePlanId: appServicePlan.outputs.appServicePlanId
    storageConnectionString: storageAccount.outputs.connectionString
    appInsightsInstrumentationKey: appInsights.outputs.instrumentationKey
    appInsightsConnectionString: appInsights.outputs.connectionString
    tags: commonTags

    // 환경변수 설정
    environmentName: environment == 'prod' ? 'Production' : (environment == 'staging' ? 'Staging' : 'Development')

    // 커스텀 환경변수
    customAppSettings: union({
      BLOB_STORAGE_CONNECTION_STRING: storageAccount.outputs.connectionString
      SERVICEBUS_CONNECTION_STRING: functionApp2ServiceBusConnection
      TIMER_SCHEDULE: functionApp2TimerSchedule
    }, functionApp2AdditionalSettings)
  }
}

// ============================================
// 출력값
// ============================================
@description('Web App URL')
output webAppUrl string = webApp.outputs.url

@description('Function App 1 (API) URL')
output functionApp1Url string = functionApp1.outputs.url

@description('Function App 2 (Worker) URL')
output functionApp2Url string = functionApp2.outputs.url

@description('Storage Account 이름')
output storageAccountName string = storageAccount.outputs.storageAccountName

@description('Web App 이름')
output webAppName string = webApp.outputs.webAppName

@description('Function App 1 이름')
output functionApp1Name string = functionApp1.outputs.functionAppName

@description('Function App 2 이름')
output functionApp2Name string = functionApp2.outputs.functionAppName
