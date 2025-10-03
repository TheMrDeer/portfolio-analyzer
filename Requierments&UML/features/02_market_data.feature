Feature: Market data enrichment
  As a system
  I need to fetch reliable and timely market data
  So that asset valuations and risk metrics are accurate

  Background:
    Given the portfolio contains assets "VWCE" and "BTC"

  Scenario: Fetch a fresh quote for each asset
    When the Market Data Connector requests the latest price for "VWCE" in EUR
    Then a PriceQuote should be stored with a timestamp less than 15 minutes old
    And the valuation should be updated accordingly

  Scenario: Handle rate limit gracefully
    Given the API rate limit is reached
    When the Market Data Connector requests additional quotes
    Then the system should retry with exponential backoff
    And persist partial results without duplications

  Scenario: Stale quote triggers warning
    Given the latest quote for "BTC" is older than one day
    When analytics runs
    Then a warning should be logged and an alert with type "Anomaly" should be created