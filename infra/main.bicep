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
param location string = resourceGroup().location

module storage './modules/storage.bicep' = {
  name: 'storage-${environment}'
  params: {
    environment: environment
    retentionDays: retentionDays
    location: location
  }
}

output storageAccountName string = storage.outputs.storageAccountName
output containerName string = storage.outputs.containerName
output blobSoftDeleteRetentionDays int = storage.outputs.blobSoftDeleteRetentionDays
