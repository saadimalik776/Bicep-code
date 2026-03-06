param rgName string
param location string
param planName string
param skuName string

resource appServicePlan 'Microsoft.Web/serverfarms@2022-03-01' = {
  name: planName
  location: location
  sku: {
    name: skuName
    tier: 'Basic'
  }
}

output planId string = appServicePlan.id

