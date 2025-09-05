param imageDefinitionName string
param location string
param computeGalleryName string
param sourceImagePublisher string
param sourceImageOffer string
param sourceImageSku string

// Reference existing gallery (scope is applied at module level, not here)
resource acg 'Microsoft.Compute/galleries@2022-03-03' existing = {
  name: computeGalleryName
}

resource imageDefinition 'Microsoft.Compute/galleries/images@2022-03-03' = {
  name: imageDefinitionName
  parent: acg
  location: location
  properties: {
    architecture: 'x64'
    hyperVGeneration: 'V2'
    identifier: {
      publisher: sourceImagePublisher
      offer: sourceImageOffer
      sku: sourceImageSku
    }
    osState: 'Generalized'
    osType: 'Windows'
  }
}


output imageDefinitionId string = imageDefinition.id
output imageDefinitionName string = imageDefinition.name
