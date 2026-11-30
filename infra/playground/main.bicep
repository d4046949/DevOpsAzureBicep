
@description('Azure region for deployment')
param location string = resourceGroup().location

@description('Name of the Key Vault (must be globally unique)')
@minLength(3)
@maxLength(24)
param keyVaultName string = 'jrkvwithmitestkv'

@description('Name of the Storage Account (must be globally unique, 3-24 lowercase characters)')
@minLength(3)
@maxLength(24)
param storageAccountName string = 'jrmyteststorage001'

@description('Name of the App Service')
param appServiceName string = 'jrmy-test-appservice'

@description('App Service plan SKU')
param appServicePlanSku string = 'F1'

@description('Tenant ID for Key Vault')
param tenantId string = subscription().tenantId

// App Service Plan
resource appServicePlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: '${appServiceName}-plan'
  location: location
  sku: {
    name: appServicePlanSku
    tier: 'Basic'
    size: appServicePlanSku
    capacity: 1
  }
  properties: {
    reserved: true
  }
}

// App Service with System Assigned Managed Identity
resource appService 'Microsoft.Web/sites@2023-12-01' = {
  name: appServiceName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOTNETCORE|8.0'
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
    }
  }
}

// Key Vault using Azure RBAC exclusively
resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location
  properties: {
    tenantId: tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 90
    enablePurgeProtection: true
    publicNetworkAccess: 'Enabled'
  }
}

// Storage Account
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
  }
}

// Key Vault role assignment
module keyVaultRoleAssignment './role-assignment.bicep' = {
  name: 'keyVaultRoleAssignment'
  params: {
    keyVaultName: keyVault.name
    principalId: appService.identity.principalId
  }
}

// Storage Blob Data Reader role assignment
module storageBlobReaderRoleAssignment './storage-role-assignment.bicep' = {
  name: 'storageBlobReaderRoleAssignment'
  params: {
    storageAccountName: storageAccount.name
    principalId: appService.identity.principalId
    roleDefinitionId: '2a2b9908-6ea1-4ae2-8e65-a410df84e7d1'
  }
}

// Storage Blob Data Contributor role assignment
module storageBlobContributorRoleAssignment './storage-role-assignment.bicep' = {
  name: 'storageBlobContributorRoleAssignment'
  params: {
    storageAccountName: storageAccount.name
    principalId: appService.identity.principalId
    roleDefinitionId: 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
  }
}

output appServiceName string = appService.name
output appServicePrincipalId string = appService.identity.principalId
output keyVaultName string = keyVault.name
output keyVaultUri string = keyVault.properties.vaultUri
output storageAccountName string = storageAccount.name
output storageAccountId string = storageAccount.id
output storageAccountBlobEndpoint string = storageAccount.properties.primaryEndpoints.blob
