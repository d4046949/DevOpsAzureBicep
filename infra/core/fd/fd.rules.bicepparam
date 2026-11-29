using './fd.rules.bicep'


param frontDoorName = 'jr-fd-01'
param ruleSetName = 'maintenancePage'
param endpointName = 'tes-ep-01'

param routes = [
 {
    name: 'default-route'
    originGroupName: 'default-origin-group'
    patternsToMatch: [
      '/profile'
    ]
    supportedProtocols: [
      'Http'
      'Https'
    ]
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
  }
  {
    name: 'test-1'
    originGroupName: 'default-origin-group'
    patternsToMatch: [
      '/sessins'
    ]
    supportedProtocols: [
      'Http'
      'Https'
    ]
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
  }
   {
    name: 'test-2'
    originGroupName: 'default-origin-group'
    patternsToMatch: [
      '/help'
    ]
    supportedProtocols: [
      'Http'
      'Https'
    ]
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
  }
     {
    name: 'test-4'
    originGroupName: 'default-origin-group'
    patternsToMatch: [
      '/interactions'
    ]
    supportedProtocols: [
      'Http'
      'Https'
    ]
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
  }
]
