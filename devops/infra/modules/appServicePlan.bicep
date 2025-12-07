// App Service Plan 모듈
// Web App과 Function App이 공유하는 호스팅 플랜

@description('App Service Plan 이름')
param appServicePlanName string

@description('배포 위치')
param location string = resourceGroup().location

@description('SKU 이름')
@allowed([
  'F1'      // Free
  'B1'      // Basic
  'B2'
  'B3'
  'S1'      // Standard
  'S2'
  'S3'
  'P1v2'    // Premium v2
  'P2v2'
  'P3v2'
  'P1v3'    // Premium v3
  'P2v3'
  'P3v3'
  'Y1'      // Consumption (Function App 전용)
  'EP1'     // Elastic Premium
  'EP2'
  'EP3'
])
param skuName string = 'B1'

@description('운영 체제')
@allowed([
  'Windows'
  'Linux'
])
param osType string = 'Linux'

@description('리소스 태그')
param tags object = {}

var isConsumptionPlan = skuName == 'Y1'
var isElasticPremium = startsWith(skuName, 'EP')

resource appServicePlan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: appServicePlanName
  location: location
  tags: tags
  kind: osType == 'Linux' ? 'linux' : 'app'
  sku: {
    name: skuName
    tier: isConsumptionPlan ? 'Dynamic' : (isElasticPremium ? 'ElasticPremium' : (startsWith(skuName, 'P') ? 'PremiumV2' : (startsWith(skuName, 'S') ? 'Standard' : (startsWith(skuName, 'B') ? 'Basic' : 'Free'))))
  }
  properties: {
    reserved: osType == 'Linux'
  }
}

@description('App Service Plan ID')
output appServicePlanId string = appServicePlan.id

@description('App Service Plan 이름')
output appServicePlanName string = appServicePlan.name
