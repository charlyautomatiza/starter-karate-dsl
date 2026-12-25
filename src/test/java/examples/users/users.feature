@run @rest @regression
Feature: REST API assertions and independent data

  Background:
    * url baseUrl

  @get_users @smoke
  Scenario: List users and retrieve a known user by id
    Given path 'users'
    When method get
    Then status 200
    And match each response contains { id: '#number', name: '#string', username: '#string', email: '#regex ^[^@]+@[^@]+$' }
    And match response contains deep { id: 1, username: 'alex' }

    Given path 'users', 1
    When method get
    Then status 200
    And match response contains { id: 1, username: 'alex' }
    And match response.address.geo == { lat: '#string', lng: '#string' }

  @create_user @smoke
  Scenario: Create, retrieve and remove a user in the same scenario
    * def user = read('classpath:fixtures/new-user.json')
    * def created = call read('classpath:helpers/create-user.feature') { user: '#(user)' }

    Given path 'users', created.createdId
    When method get
    Then status 200
    And match response == created.createdUser

    Given path 'users', created.createdId
    When method delete
    Then status 204

    Given path 'users', created.createdId
    When method get
    Then status 404
    And match response == { error: 'USER_NOT_FOUND' }

  @negative
  Scenario Outline: Reject invalid create payload: <caseName>
    Given path 'users'
    And header Content-Type = 'application/json'
    And request <payload>
    When method post
    Then status 400
    And match response == { error: 'INVALID_USER' }

    Given path 'users'
    When method get
    Then status 200
    And match each response contains { id: '#number', name: '#string', username: '#string', email: '#regex ^[^@]+@[^@]+$' }

    Examples:
      | caseName           | payload                                                               |
      | missing name       | { username: 'tester', email: 'tester@example.test' }                  |
      | blank name         | { name: ' ', username: 'tester', email: 'tester@example.test' }       |
      | missing username   | { name: 'Tester', email: 'tester@example.test' }                      |
      | nonstring username | { name: 'Tester', username: 123, email: 'tester@example.test' }       |
      | blank username     | { name: 'Tester', username: ' ', email: 'tester@example.test' }       |
      | missing mail       | { name: 'Tester', username: 'tester' }                                |
      | invalid mail       | { name: 'Tester', username: 'tester', email: 'not-an-email' }         |
      | at sign only       | { name: 'Tester', username: 'tester', email: '@' }                    |
      | multiple at signs  | { name: 'Tester', username: 'tester', email: 'a@@b' }                 |

  @negative
  Scenario: Missing user returns a stable error contract
    Given path 'users', 99999
    When method get
    Then status 404
    And match response == { error: 'USER_NOT_FOUND' }

  @auth @negative
  Scenario: Protected resource rejects missing credentials
    Given path 'profile'
    When method get
    Then status 401
    And match header WWW-Authenticate == 'Bearer'
    And match response == { error: 'UNAUTHORIZED' }

  @auth
  Scenario: Authorized request returns the expected profile
    Given path 'profile'
    And header Authorization = 'Bearer local-demo-token'
    When method get
    Then status 200
    And match response == { username: 'alex', role: 'reader' }
