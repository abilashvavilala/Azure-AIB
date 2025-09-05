param imageTemplateName string
param location string
param publisher string
param offer string
param sku string
param imageDefinitionId string
param identityName string

resource identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: identityName
}

resource imageTemplate 'Microsoft.VirtualMachineImages/imageTemplates@2022-02-14' = {
  name: imageTemplateName
  location: location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${identity.id}': {}
    }
  }
  properties: {
    buildTimeoutInMinutes: 360
    vmProfile: {
      vmSize: 'Standard_D2s_v3'
      osDiskSizeGB: 127
    }
    source: {
      type: 'PlatformImage'
      publisher: publisher
      offer: offer
      sku: sku
      version: 'latest'
 
     
    }
    distribute: [
      {
        type: 'SharedImage'
        galleryImageId: imageDefinitionId
        runOutputName: '${imageTemplateName}-output'
        artifactTags: {
          source: 'bicep-deployment'
          os: sku
        }
        replicationRegions: [
          location
        ]
      }
    ]
  }
}

output imageTemplateId string = imageTemplate.id
