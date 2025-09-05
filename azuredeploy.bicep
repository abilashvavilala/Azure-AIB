param location string = 'australiaeast'
param computeGalleryName string = 'abilabacg01'
param rgForGallery string = 'abilab-avdimage-rg-01'
param  rgforTemplates string = 'abilab-avdimage-rg-02'
param identityName string = 'imageBuilder-umi'

// Define target scope
targetScope = 'subscription'

// Create a RG for image templates
resource imageTemplateRg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: rgforTemplates
  location: 'australiaeast'
}

// Identity (only need one if you reuse for all templates)
module identity './module/identity.bicep' = {
  scope: resourceGroup(rgforTemplates)
  name: 'umiDeployment'
  params: {
    location: location
    identityName: identityName
  }
  dependsOn: [
    imageTemplateRg
  ]
}

 
// Role assignment for that identity
module roleAssignmentModulegallery './module/rbacrole.bicep' = {
  scope: resourceGroup(rgForGallery)
  name: 'umiRoleAssignment'
  params: {
    principalId: identity.outputs.principalId
  }
 
}


// List of OS versions
var osVersions = [
  {
    name: 'win2019'
    publisher: 'MicrosoftWindowsServer'
    offer: 'WindowsServer'
    sku: '2019-datacenter-gensecond'
  }
  {
    name: 'win2022'
    publisher: 'MicrosoftWindowsServer'
    offer: 'WindowsServer'
    sku: '2022-datacenter-azure-edition'
  }
  {
    name: 'win2025'
    publisher: 'MicrosoftWindowsServer'
    offer: 'WindowsServer'
    sku: '2025-datacenter-azure-edition'
  }
]

// Loop through versions → create image definition + template for each
@batchSize(1) // prevents parallel role issues
module imageDefs './module/imagedefination.bicep' = [for os in osVersions: {
  name: 'imageDef-${os.name}'
  scope: resourceGroup(rgForGallery)
  params: {
    imageDefinitionName: '${os.name}-soe'
    computeGalleryName: computeGalleryName
    location: location
    sourceImagePublisher: os.publisher
    sourceImageOffer: os.offer
    sourceImageSku: os.sku
  }
}]

module imageTemplates './module/imagetemplate.bicep' = [for (os, index) in osVersions: {
  scope: resourceGroup(rgforTemplates)
  name: 'imageTemplate-${os.name}'
  params: {
    imageTemplateName: '${os.name}ImageTemplate01'
    location: location
    identityName: identityName
    imageDefinitionId: imageDefs[index].outputs.imageDefinitionId
    publisher: os.publisher
    offer: os.offer
    sku: os.sku
  }
  dependsOn: [
    imageTemplateRg
    identity
    imageDefs
  ]
}]
