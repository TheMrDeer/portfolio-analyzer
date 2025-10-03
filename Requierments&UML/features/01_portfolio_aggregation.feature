Feature: Portfolio data aggregation
  As an investor
  I want to connect and synchronize my bank, broker and crypto accounts
  So that my consolidated portfolio is always up to date and errors are handled gracefully

  Background:
    Given the user has no connected accounts

  Scenario: Connect a PSD2 bank account successfully
    When the user initiates linking for provider "Erste Bank & Sparkasse"
    And completes the PSD2 consent flow
    Then the account status should be "Active"
    And daily ingestion should be scheduled

  Scenario: Fail to connect due to invalid credentials
    When the user initiates linking for provider "flatex"
    And provides an invalid token
    Then the account status should be "LinkingFailed"
    And the system should prompt the user to retry linking

  Scenario: Connect a Bitpanda wallet with read‑only API key
    When the user adds a Bitpanda API key with scopes "Transaction, Trade & Balance"
    Then the account "Bitpanda" status should be "Active"
    And wallet balances and trades should be synchronized

  Scenario: Token expires during synchronization
    Given an active account with provider "Erste Bank & Sparkasse"
    And the PSD2 token is expired
    When ingestion runs
    Then the account status should become "TokenExpired"
    And the user should receive a re‑authentication request

  Scenario: Delete a connected account
    Given an active account "flatex"
    When the user deletes the connection
    Then the account should be removed from the portfolio
    And all associated data should be purged in compliance with DSGVO