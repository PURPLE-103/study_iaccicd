// Web App 모듈
// React 정적 웹앱을 호스팅하는 Azure Web App

@description('Web App 이름')
param webAppName string

@description('배포 위치')
param location string = resourceGroup().location

@description('App Service Plan ID')
param appServicePlanId string

@description('리소스 태그')
param tags object = {}

// ============================================
// 환경변수 설정 (중요!)
// ============================================
@description('API URL (Function App 엔드포인트)')
param apiUrl string = ''

@description('환경 이름 (development, staging, production)')
param environmentName string = 'development'

@description('추가 앱 설정 (환경변수)')
param additionalAppSettings object = {}

// 기본 앱 설정 + 추가 설정 병합
var defaultAppSettings = {
  // React 빌드 시 사용되는 환경변수
  REACT_APP_API_URL: apiUrl
  REACT_APP_ENVIRONMENT: environmentName

  // Node.js 런타임 설정
  WEBSITE_NODE_DEFAULT_VERSION: '~18'

  // 정적 파일 서빙 설정
  SCM_DO_BUILD_DURING_DEPLOYMENT: 'false'
}

// 앱 설정 배열로 변환
var mergedSettings = union(defaultAppSettings, additionalAppSettings)
var appSettingsArray = [for item in items(mergedSettings): {
  name: item.key
  value: item.value
}]

resource webApp 'Microsoft.Web/sites@2023-01-01' = {
  name: webAppName
  location: location
  tags: tags
  kind: 'app,linux'
  properties: {
    serverFarmId: appServicePlanId
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|18-lts'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: appSettingsArray
      // SPA 라우팅을 위한 설정
      appCommandLine: 'pm2 serve /home/site/wwwroot/build --no-daemon --spa'
    }
  }
}

// 슬롯 설정 (스테이징 슬롯)
resource stagingSlot 'Microsoft.Web/sites/slots@2023-01-01' = {
  parent: webApp
  name: 'staging'
  location: location
  tags: tags
  kind: 'app,linux'
  properties: {
    serverFarmId: appServicePlanId
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|18-lts'
      alwaysOn: false
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: appSettingsArray
    }
  }
}

@description('Web App 호스트 이름')
output hostname string = webApp.properties.defaultHostName

@description('Web App URL')
output url string = 'https://${webApp.properties.defaultHostName}'

@description('Web App 리소스 ID')
output webAppId string = webApp.id

@description('Web App 이름')
output webAppName string = webApp.name
