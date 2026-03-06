 targetScope = 'subscription'

@description('Azure region for all resources')
param location string = 'uaenorth'

@description('Target resource group name')
param resourceGroupName string = 'RG-SaadMalik'

@description('Create the resource group within this deployment')
param createRG bool = true

@description('Prefix for resources')
param prefix string = 'dev'

@description('Local admin username for VM')
param adminUsername string = 'azureuser'

@secure()
@description('Local admin password for VM')
param adminPassword string


// Deployment Flags

param deployVnet bool = true
param deployPublicIp bool = true
param deployNic bool = true
param deployVm bool = true
param deployPlan bool = true
param deployWebApp bool = true
param deployFunctionApp bool = true



/*
RESOURCE GROUP
*/

module rgModule 'modules/resourcegroup/resourceGroup.bicep' = if (createRG) {
  name: resourceGroupName
  scope: subscription()
  params: {
    RGName: resourceGroupName
    location: location
  }
}

var targetRg = resourceGroup(resourceGroupName)
var rgDepends = createRG ? [rgModule] : []



/*
VNET
*/

module vnetModule 'modules/vnet/vnet.bicep' = if (deployVnet) {
  name: '${prefix}-vnet-deploy'
  scope: targetRg
  params: {
    rgName: resourceGroupName
    location: location
    vnetName: '${prefix}-vnet'
    addressPrefix: '10.0.0.0/16'
    subnetName: '${prefix}-snet-web'
    subnetPrefix: '10.0.1.0/24'
  }
  dependsOn: rgDepends
}



/*
PUBLIC IP
*/

module publicIpModule 'modules/public-ip/publicip.bicep' = if (deployPublicIp) {
  name: '${prefix}-pip-deploy'
  scope: targetRg
  params: {
    rgName: resourceGroupName
    location: location
    publicIpName: '${prefix}-pip'
  }
}



/*
NIC
*/

module nicModule 'modules/nic/nic.bicep' = if (deployNic) {
  name: '${prefix}-nic-deploy'
  scope: targetRg
  params: {
    rgName: resourceGroupName
    location: location
    nicName: '${prefix}-nic'
    subnetId: deployVnet ? vnetModule.outputs.subnetId : ''
    publicIpId: deployPublicIp ? publicIpModule.outputs.publicIpId : ''
  }
}



/*
VIRTUAL MACHINE
*/

module vmModule 'modules/vm/vm.bicep' = if (deployVm) {
  name: '${prefix}-vm-deploy'
  scope: targetRg
  params: {
    location: location
    vmName: '${prefix}-vm'
    nicId: deployNic ? nicModule.outputs.nicId : ''
    adminUsername: adminUsername
    adminPassword: adminPassword
  }
}



/*
APP SERVICE PLANS
2 Plans Created
*/
// Plan names

var planNames = [
  '${prefix}-asp-1'
  '${prefix}-asp-2'
]

// Deploy plans
module planModules './Modules/Webappplan/webbappplan.bicep' = [for i in range(0, 2): {
  name: '${prefix}-plan-${i}'
  scope: targetRg
  params: {
    rgName: resourceGroupName
    location: location
    planName: planNames[i]
    skuName: 'B1'
  }
}]

// Plan 1 web apps
var plan1Apps = ['webapp1', 'webapp2', 'webapp3']

module webappsPlan1 './modules/webapp/webapp.bicep' = [for app in plan1Apps: {
  name: '${prefix}-${app}-deploy'
  scope: targetRg
  params: {
    rgName: resourceGroupName
    location: location
    appName: toLower('${prefix}-${app}-${uniqueString(subscription().id, resourceGroupName)}')
    planId: planModules[0].outputs.planId   // directly index here
  }
}]

// Plan 2 web apps
var plan2Apps = ['webapp4', 'webapp5']

module webappsPlan2 './modules/webapp/webapp.bicep' = [for app in plan2Apps: {
  name: '${prefix}-${app}-deploy'
  scope: targetRg
  params: {
    rgName: resourceGroupName
    location: location
    appName: toLower('${prefix}-${app}-${uniqueString(subscription().id, resourceGroupName)}')
    planId: planModules[1].outputs.planId   // directly index here
  }
}]


/*
FUNCTION APP
*/

module functionAppModule 'modules/functionapp/functionapp.bicep' = if (deployFunctionApp) {
  name: '${prefix}-funcapp-deploy'
  scope: targetRg
  params: {
    rgName: resourceGroupName
    location: location
    functionAppName: toLower('${prefix}-func-${uniqueString(subscription().id, resourceGroupName)}')
  }
}
