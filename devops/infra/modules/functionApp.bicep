// Function App 모듈
// C# Azure Functions를 호스팅하는 Function App

@description('Function App 이름')
param functionAppName string

@description('배포 위치')
param location string = resourceGroup().location

@description('App Service Plan ID')
param appServicePlanId string

@description('Storage Account 연결 문자열')
@secure()
param storageConnectionString string

@description('Application Insights Instrumentation Key')
param appInsightsInstrumentationKey string = ''

@description('Application Insights Connection String')
param appInsightsConnectionString string = ''

@description('리소스 태그')
param tags object = {}

// ============================================
// 환경변수 설정 (중요!)
// ============================================
@description('환경 이름')
param environmentName string = 'Development'

@description('커스텀 환경변수들')
param customAppSettings object = {}

// 기본 Function App 설정
var defaultAppSettings = {
  // 필수 Azure Functions 설정
  AzureWebJobsStorage: storageConnectionString
  WEBSITE_CONTENTAZUREFILECONNECTIONSTRING: storageConnectionString
  WEBSITE_CONTENTSHARE: toLower(functionAppName)
  FUNCTIONS_EXTENSION_VERSION: '~4'
  FUNCTIONS_WORKER_RUNTIME: 'dotnet-isolated'

  // 환경 설정
  AZURE_FUNCTIONS_ENVIRONMENT: environmentName

  // Application Insights 설정
  APPINSIGHTS_INSTRUMENTATIONKEY: appInsightsInstrumentationKey
  APPLICATIONINSIGHTS_CONNECTION_STRING: appInsightsConnectionString
}

// 기본 설정과 커스텀 설정 병합
var mergedSettings = union(defaultAppSettings, customAppSettings)
var appSettingsArray = [for item in items(mergedSettings): {
  name: item.key
  value: item.value
}]

resource functionApp 'Microsoft.Web/sites@2023-01-01' = {
  name: functionAppName
  location: location
  tags: tags
  kind: 'functionapp,linux'
  properties: {
    serverFarmId: appServicePlanId
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOTNET-ISOLATED|8.0'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      cors: {
        allowedOrigins: [
          'https://portal.azure.com'
        ]
        supportCredentials: false
      }
      appSettings: appSettingsArray
    }
  }
}

// 스테이징 슬롯
resource stagingSlot 'Microsoft.Web/sites/slots@2023-01-01' = {
  parent: functionApp
  name: 'staging'
  location: location
  tags: tags
  kind: 'functionapp,linux'
  properties: {
    serverFarmId: appServicePlanId
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOTNET-ISOLATED|8.0'
      alwaysOn: false
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: appSettingsArray
    }
  }
}

@description('Function App 호스트 이름')
output hostname string = functionApp.properties.defaultHostName

@description('Function App URL')
output url string = 'https://${functionApp.properties.defaultHostName}'

@description('Function App 리소스 ID')
output functionAppId string = functionApp.id

@description('Function App 이름')
output functionAppName string = functionApp.name
