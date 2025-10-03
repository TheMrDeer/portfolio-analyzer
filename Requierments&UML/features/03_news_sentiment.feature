Feature: News and sentiment analysis
  As an investor
  I want relevant news and sentiment scores for my holdings
  So that I can assess qualitative risks and act accordingly

  Background:
    Given a portfolio with assets "VWCE" and "BTC"
    And user preferences specify news languages "de" and "en"

  Scenario: Ingest multilingual news and compute sentiment
    When the News Connector pulls top headlines for each symbol
    Then NewsItems should be stored with their source, title and publishedAt
    And SentimentScores between -1 and +1 should be computed using the configured method

  Scenario: Filter news by language
    When the News Connector retrieves articles
    Then only articles in the languages configured by the user should be processed

  Scenario: Trigger alert on strongly negative sentiment
    Given a SentimentScore of less than -0.7 for a held asset
    When the daily report is generated
    Then an alert with type "NewsRisk" and severity "Warning" should be included in the report