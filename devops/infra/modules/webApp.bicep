// Web App 모듈
// React 정적 웹앱을 호스팅하는 Azure Web App
//
// [참고] React 환경변수에 대해:
// REACT_APP_* 환경변수는 빌드 타임에 코드에 하드코딩됩니다.
// 따라서 Azure App Settings에 설정해도 런타임에 적용되지 않습니다.
// React 환경변수는 CI/CD 파이프라인에서 빌드 시 주입해야 합니다.

@description('Web App 이름')
param webAppName string

@description('배포 위치')
param location string = resourceGroup().location

@description('App Service Plan ID')
param appServicePlanId string

@description('리소스 태그')
param tags object = {}

// ============================================
// 런타임 환경변수 (서버 측에서 사용하는 설정)
// ============================================
@description('추가 앱 설정 (환경변수)')
param additionalAppSettings object = {}

// 기본 앱 설정 (런타임에 필요한 설정만)
var defaultAppSettings = {
  // Node.js 런타임 설정
  WEBSITE_NODE_DEFAULT_VERSION: '~18'

  // 배포 설정
  SCM_DO_BUILD_DURING_DEPLOYMENT: 'false'

  // 예: 서버 사이드에서 필요한 설정들 (SSR 사용 시)
  // NODE_ENV: 'production'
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
      appCommandLine: 'pm2 serve /home/site/wwwroot --no-daemon --spa'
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
