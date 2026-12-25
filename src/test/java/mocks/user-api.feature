Feature: Local REST and GraphQL test double
  # Trusted, loopback-only learning fixture. Not a real GraphQL resolver or production API.

  Background:
    * def users = read('classpath:fixtures/users.json')
    * def state = { nextUserId: 100, nextJobId: 1, jobs: {} }
    * def validUser = function(u){ return u && typeof u.name === 'string' && u.name.trim().length > 0 && typeof u.username === 'string' && u.username.trim().length > 0 && typeof u.email === 'string' && /^[^@]+@[^@]+$/.test(u.email) }

  Scenario: pathMatches('/users') && methodIs('get')
    * def response = Object.values(users)

  Scenario: pathMatches('/users/{id}') && methodIs('get')
    * def found = users[pathParams.id]
    * def responseStatus = found ? 200 : 404
    * def response = found || { error: 'USER_NOT_FOUND' }

  Scenario: pathMatches('/users') && methodIs('post') && !validUser(request)
    * def responseStatus = 400
    * def response = { error: 'INVALID_USER' }

  Scenario: pathMatches('/users') && methodIs('post')
    * def id = state.nextUserId
    * eval state.nextUserId = id + 1
    * def created = ({ ...request, id: id })
    * eval users[id] = created
    * def responseStatus = 201
    * def responseHeaders = ({ Location: '/users/' + id })
    * def response = created

  Scenario: pathMatches('/users/{id}') && methodIs('delete')
    * def found = users[pathParams.id]
    * if (found && found.id >= 100) delete users[pathParams.id]
    * def responseStatus = found && found.id >= 100 ? 204 : 404

  Scenario: pathMatches('/profile') && methodIs('get') && headerValue('Authorization') == 'Bearer local-demo-token'
    * def response = { username: 'alex', role: 'reader' }

  Scenario: pathMatches('/profile') && methodIs('get')
    * def responseStatus = 401
    * def responseHeaders = { 'WWW-Authenticate': 'Bearer' }
    * def response = { error: 'UNAUTHORIZED' }

  Scenario: pathMatches('/jobs') && methodIs('post')
    * def id = state.nextJobId
    * eval state.nextJobId = id + 1
    * eval state.jobs[id] = 0
    * def responseStatus = 202
    * def response = ({ id: id, status: 'PENDING' })

  Scenario: pathMatches('/jobs/{id}') && methodIs('get') && state.jobs[pathParams.id] !== undefined
    * def attempt = state.jobs[pathParams.id] + 1
    * eval state.jobs[pathParams.id] = attempt
    * def response = ({ id: Number(pathParams.id), status: attempt >= 2 ? 'READY' : 'PENDING', attempts: attempt })

  Scenario: pathMatches('/jobs/{id}') && methodIs('get')
    * def responseStatus = 404
    * def response = { error: 'JOB_NOT_FOUND' }

  Scenario: pathMatches('/graphql') && methodIs('post') && request.operationName == 'UserPosts' && typeof request.query === 'string' && request.query.includes('posts')
    * def response = { data: { user: { posts: { data: [{ id: '1', title: 'First post' }, { id: '2', title: 'Second post' }] } } } }

  Scenario: pathMatches('/graphql') && methodIs('post') && request.operationName == 'UserById' && typeof request.query === 'string' && request.query.includes('user(id: $id)')
    * def found = request.variables && users[request.variables.id]
    * def response = found ? ({ data: { user: { id: String(found.id), username: found.username, email: found.email, address: found.address } } }) : ({ data: { user: null }, errors: [{ message: 'User not found', path: ['user'], extensions: { code: 'NOT_FOUND' } }] })

  Scenario: pathMatches('/graphql') && methodIs('post')
    * def response = { errors: [{ message: 'Unknown operation', extensions: { code: 'BAD_REQUEST' } }] }

  Scenario:
    * def responseStatus = 404
    * def response = { error: 'ROUTE_NOT_FOUND' }
