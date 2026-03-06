targetScope = 'subscription'

param RGName string 
param location string 

resource rg 'Microsoft.Resources/resourceGroups@2020-10-01' = {
  name:  RGName
  location: location
}


output rgId string = rg.id
output rgName string = rg.name
