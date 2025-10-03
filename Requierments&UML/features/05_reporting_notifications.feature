Feature: Reporting and notifications
  As an investor
  I want regular reports and timely alerts
  So that I stay informed without constantly checking the dashboard

  Background:
    Given ingestion and analytics have completed successfully for the day

  Scenario: Receive daily report at preferred time
    Given the user sets reportTime to 07:00
    When the Reporting Service generates the report
    Then a PDF/HTML report should be produced and stored in the chosen format
    And a notification should be sent at 07:00 with a link to the report

  Scenario: Unsubscribe from alerts
    Given the user disables all alerts in the UserSettings
    When the Notification Service runs
    Then no alert messages should be sent to the user

  Scenario: Export portfolio data on request
    When the user requests a data export
    Then the system should provide a downloadable file containing all transactions, positions and metrics in a machine readable format