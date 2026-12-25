@ignore
Feature: Reusable API test-data setup
  Scenario: Create an independent user
    Given url baseUrl
    And path 'users'
    And header Content-Type = 'application/json'
    And request user
    When method post
    Then status 201
    And match response contains user
    And match response.id == '#number'
    And match header Location == '/users/' + response.id
    * def createdId = response.id
    * def createdUser = response
