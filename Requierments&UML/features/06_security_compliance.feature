Feature: Security and compliance
  As an operator
  I must protect credentials and personal data
  So that the system complies with PSD2, DSGVO and industry best practices

  Scenario: Store secrets securely
    Given connectors require API keys or tokens
    When credentials are saved
    Then they must be encrypted in the SecretsVault
    And access to them must be logged and audited

  Scenario: Rotate API keys
    Given a Bitpanda API key is older than 90 days
    When the user rotates the key
    Then the old key should be disabled
    And the new key should be stored securely without service interruption

  Scenario: User requests deletion under DSGVO
    When the user invokes the right to be forgotten
    Then all personal data, transaction history and generated metrics should be permanently deleted
    And a confirmation of deletion should be provided