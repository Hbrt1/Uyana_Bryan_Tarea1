@description('Environment name used to generate a deterministic, environment-specific storage account name.')
@allowed([
  'dev'
  'test'
])
param environment string

@description('Number of days that deleted blobs are retained.')
@minValue(1)
@maxValue(365)
param retentionDays int

@description('Azure region for the storage account.')
param location string

var storageAccountName = 'st${uniqueString(resourceGroup().id, environment)}'

resource storageAccount 'Microsoft.Storage/storageAccounts@2026-09-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    allowBlobPublicAccess: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2026-09-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: retentionDays
    }
  }
}

resource privateContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-09-01' = {
  parent: blobService
  name: 'private-data'
  properties: {
    publicAccess: 'None'
  }
}

output storageAccountName string = storageAccount.name
output containerName string = privateContainer.name
output blobSoftDeleteRetentionDays int = retentionDays
