
param frontDoorName string = 'jr-fd-01'
param ruleSetName string = 'maintenancePage'
param routes array
param endpointName string = 'tes-ep-01-a3eeasbkbjfef7bx.z03.azurefd.net'

resource frontDoor 'Microsoft.Cdn/profiles@2024-09-01' existing = {
  name: frontDoorName
}

resource ruleSet 'Microsoft.Cdn/profiles/ruleSets@2024-09-01' = {
  parent: frontDoor
  name: ruleSetName
}


resource responseHeaderRule 'Microsoft.Cdn/profiles/ruleSets/rules@2024-09-01' = {
  parent: ruleSet
  name: 'AddSecurityHeader'
  properties: {
    order: 1
     conditions: [
    {
      name: 'RemoteAddress'
      parameters: {
        operator: 'IPMatch'
        negateCondition: false
        matchValues: [
          '127.0.0.1/32'
        ]
        typeName: 'DeliveryRuleRemoteAddressConditionParameters'
      }
    }
  ]

    actions: [
      {
        name: 'ModifyResponseHeader'
        parameters: {
          headerAction: 'Overwrite'
          headerName: 'X-Content-Type-Options'
          value: 'nosniff'
          typeName: 'DeliveryRuleHeaderActionParameters'
        }
      }
    ]
    matchProcessingBehavior: 'Continue'
  }
}
resource endpoint 'Microsoft.Cdn/profiles/afdEndpoints@2024-09-01' existing = {
  parent: frontDoor
  name: endpointName
}

resource routeResources 'Microsoft.Cdn/profiles/afdEndpoints/routes@2024-09-01' = [
  for route in routes: {
    parent: endpoint
    name: route.name
    properties: {
      originGroup: {
        id: resourceId(
          'Microsoft.Cdn/profiles/originGroups',
          frontDoorName,
          route.originGroupName
        )
      }

      patternsToMatch: route.patternsToMatch
      supportedProtocols: route.supportedProtocols
      forwardingProtocol: route.forwardingProtocol
      httpsRedirect: route.httpsRedirect
      linkToDefaultDomain: route.linkToDefaultDomain

      ruleSets: [
        {
          id: ruleSet.id
        }
      ]
    }
  }
]
