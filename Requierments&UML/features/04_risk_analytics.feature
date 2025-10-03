Feature: Risk analytics and anomalies
  As an investor
  I want to understand the risk profile of my portfolio
  So that I can make informed decisions and react to unusual events

  Background:
    Given historical PriceQuotes exist for each held asset over at least 252 trading days

  Scenario: Calculate standard risk metrics
    When the Analytics Service runs
    Then it should compute Volatility, SharpeRatio, ValueAtRisk and MaxDrawdown for the portfolio
    And store these as RiskMetrics with the current asOf timestamp

  Scenario: Customize risk threshold
    Given the user sets a riskThreshold of 95% confidence for ValueAtRisk
    When risk calculations are performed
    Then the system should use the user’s configured threshold
    And include the threshold in the report summary

  Scenario: Detect price anomaly
    Given the intraday change of any position exceeds three standard deviations
    When Analytics evaluates anomalies
    Then an Alert with type "Anomaly" and severity "Critical" should be created