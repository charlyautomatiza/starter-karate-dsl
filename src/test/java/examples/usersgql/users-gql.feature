@graphql_examples @run @graphql @regression
Feature: GraphQL client contract assertions

  Background:
    * url baseUrl
    * path 'graphql'
    * header Content-Type = 'application/json'

  @smoke
  Scenario: Inline query with nested response assertions
    * text query =
      """
      query UserPosts {
        user(id: 1) {
          posts { data { id title } }
        }
      }
      """
    Given request { operationName: 'UserPosts', query: '#(query)' }
    When method post
    Then status 200
    And match response.errors == '#notpresent'
    And match each response.data.user.posts.data == { id: '#string', title: '#string' }
    And match response.data.user.posts.data contains { id: '2', title: 'Second post' }

  Scenario Outline: Named query from file and typed variables: <username>
    * def query = read('./queries/user-by-id.graphql')
    Given request { operationName: 'UserById', query: '#(query)', variables: { id: '#(id)' } }
    When method post
    Then status 200
    And match response.errors == '#notpresent'
    And match response.data.user contains { id: '#(id)', username: '#(username)', email: '#string' }
    And match response.data.user.address.geo == { lat: '#(lat)', lng: '#(lng)' }

    Examples:
      | id! | username | lat      | lng      |
      | '1' | alex     | -37.3159 | 81.1496  |
      | '2' | casey    | -43.9509 | -34.4618 |
      | '3' | jordan   | -68.6102 | -47.0653 |

  @negative
  Scenario: HTTP 200 can still carry a GraphQL operation error
    * def query = read('./queries/user-by-id.graphql')
    Given request { operationName: 'UserById', query: '#(query)', variables: { id: '99999' } }
    When method post
    Then status 200
    And match response.data.user == '#null'
    And match response.errors[0] contains { message: '#string', path: ['user'] }
    And match response.errors[0].extensions.code == 'NOT_FOUND'
