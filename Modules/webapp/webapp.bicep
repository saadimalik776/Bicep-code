param rgName string
param location string
param appName string
param planId string

resource webApp 'Microsoft.Web/sites@2022-03-01' = {
  name: appName
  location: location
  properties: {
    serverFarmId: planId
  }
}

output webAppId string = webApp.id
