// Storage Account 모듈
// Function App과 Web App에서 사용할 스토리지 계정

@description('Storage Account 이름 (전역 고유해야 함)')
param storageAccountName string

@description('배포 위치')
param location string = resourceGroup().location

@description('SKU 이름')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
  'Standard_ZRS'
  'Premium_LRS'
])
param skuName string = 'Standard_LRS'

@description('리소스 태그')
param tags object = {}

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  tags: tags
  sku: {
    name: skuName
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    accessTier: 'Hot'
  }
}

// Blob 서비스 설정
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}

@description('Storage Account ID')
output storageAccountId string = storageAccount.id

@description('Storage Account 이름')
output storageAccountName string = storageAccount.name

@description('Primary Connection String')
output connectionString string = 'DefaultEndpointsProtocol=https;AccountName=${storageAccount.name};EndpointSuffix=${environment().suffixes.storage};AccountKey=${storageAccount.listKeys().keys[0].value}'

@description('Primary Blob Endpoint')
output blobEndpoint string = storageAccount.properties.primaryEndpoints.blob
