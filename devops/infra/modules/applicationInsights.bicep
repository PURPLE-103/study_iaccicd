// Application Insights 모듈
// 애플리케이션 모니터링 및 로깅

@description('Application Insights 이름')
param appInsightsName string

@description('배포 위치')
param location string = resourceGroup().location

@description('Log Analytics Workspace ID (선택사항)')
param logAnalyticsWorkspaceId string = ''

@description('리소스 태그')
param tags object = {}

// Log Analytics Workspace가 없으면 생성
resource logAnalyticsWorkspace 'Microsoft.OperationalInsights/workspaces@2022-10-01' = if (empty(logAnalyticsWorkspaceId)) {
  name: '${appInsightsName}-law'
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: appInsightsName
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    Request_Source: 'rest'
    WorkspaceResourceId: empty(logAnalyticsWorkspaceId) ? logAnalyticsWorkspace.id : logAnalyticsWorkspaceId
  }
}

@description('Instrumentation Key')
output instrumentationKey string = appInsights.properties.InstrumentationKey

@description('Connection String')
output connectionString string = appInsights.properties.ConnectionString

@description('Application Insights ID')
output appInsightsId string = appInsights.id
