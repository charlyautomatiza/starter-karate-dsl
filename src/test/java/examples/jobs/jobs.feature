@run @rest @regression @async
Feature: Bounded polling for eventual consistency
  Scenario: Poll until a newly accepted job is ready
    Given url baseUrl
    And path 'jobs'
    And header Content-Type = 'application/json'
    And request { operation: 'demo' }
    When method post
    Then status 202
    And match response == { id: '#number', status: 'PENDING' }
    * def jobId = response.id
    * configure retry = { count: 4, interval: 50 }

    Given url baseUrl
    And path 'jobs', jobId
    And retry until responseStatus == 200 && response.status == 'READY'
    When method get
    Then status 200
    And match response == { id: '#(jobId)', status: 'READY', attempts: 2 }
