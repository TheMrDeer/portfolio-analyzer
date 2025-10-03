Feature: Rebalancing suggestions
  As an investor
  I want to receive rebalancing proposals when my allocation drifts too far from target
  So that I can keep my portfolio aligned with my strategy

  Background:
    Given the user has set target allocation: Equity 70%, Crypto 5%, Cash/Bonds 25%
    And the tolerance threshold is 5 percentage points

  Scenario: Generate rebalancing suggestion when deviation exceeds threshold
    Given the current allocation is Equity 80%, Crypto 10%, Cash/Bonds 10%
    When Analytics evaluates allocation drift
    Then a suggestion should be recorded in the report listing recommended buy/sell quantities to return to target

  Scenario: Do not suggest rebalancing when within threshold
    Given the current allocation is Equity 72%, Crypto 4%, Cash/Bonds 24%
    When Analytics evaluates allocation drift
    Then no rebalancing suggestion should be generated