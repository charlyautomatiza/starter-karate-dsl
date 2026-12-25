Feature: Intentional report failure (opt in)
  Scenario: An assertion failure identifies the actual and expected values
    * match { status: 'PENDING' } == { status: 'READY' }
