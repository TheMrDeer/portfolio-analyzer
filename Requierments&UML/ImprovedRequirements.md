# Verbesserte Anforderungen und Analyse

## Einführung

Dieses Dokument beschreibt die überarbeiteten Anforderungen an ein System zur **Überwachung eines gemischten Portfolios**, das Depotwerte bei der **Erste Bank & Sparkasse**, **flatex** sowie **Kryptowährungen bei Bitpanda** umfasst. Ziel ist es, sämtliche Vermögenswerte an einem zentralen Ort zu konsolidieren, tägliche Berichte zu erstellen und auf Basis aktueller Daten **fundierte Handlungsempfehlungen** abzuleiten.

## Kontext und externe Schnittstellen

### PSD2 und XS2A

Die **Revised Payment Services Directive (PSD2)** verpflichtet Banken im Europäischen Wirtschaftsraum, ihre Zahlungsschnittstellen für **Drittanbieter** zu öffnen. Banken fungieren als **Account Servicing Payment Service Providers** (ASPSPs) und stellen API‑Endpunkte bereit, während Fintechs als **Third Party Providers** (TPPs) agieren und Finanzdaten aggregieren【29872798570784†L309-L335】. PSD2 fördert nicht nur Innovation und Wettbewerb, sondern schreibt auch **Strong Customer Authentication (SCA)** und **digitale Zustimmung** vor, um die Sicherheit zu erhöhen und Missbrauch zu verhindern【29872798570784†L342-L356】. Diese Rahmenbedingungen sind für die Anbindung der Depots bei der Erste Bank & Sparkasse sowie flatex relevant, da der Zugriff nur mit gültigem Token und expliziter Kund*innen‑Zustimmung zulässig ist.

### Bitpanda API

Bitpanda stellt eine API bereit, mit der **Einzahlungen, Auszahlungen, Trades und Salden** des Kontos automatisch ausgelesen werden können【68304539534073†L45-L49】. Wichtig ist die Wahl der **Scopes**: Für reine Überwachung genügt eine schreibgeschützte Berechtigung (Transaction, Trade & Balance). Die Schlüssel müssen sicher gespeichert und dürfen nach Generierung nur einmal eingesehen werden【68304539534073†L73-L78】, da eine spätere Anzeige nicht möglich ist. Bestimmte Transaktionen (z. B. BEST‑Rewards, Indices oder gebührenpflichtige ETFs) werden nicht vollständig übermittelt und müssen manuell ergänzt werden【68304539534073†L53-L68】.

### Finanznachrichten und Sentiment

Für qualitative Analysen sollen **Finanznachrichten‑APIs** eingebunden werden:

- **Marketaux** liefert weltweite Börsen‑ und Finanzmeldungen zu Aktien, Fonds, Krypto‑Assets und weiteren Anlageklassen sowie eine integrierte **Sentiment‑Analyse**【428461216230760†L22-L25】.
- **News API** erlaubt die Suche in tagesaktuellen News‑Artikeln und Blogbeiträgen aus über 150 000 Quellen und Blogs und stellt die Ergebnisse als JSON bereit【677451699596543†L23-L26】. Diese API wird genutzt, um allgemeine Marktstimmung und Meldungen zu den im Portfolio enthaltenen Werten zu sammeln.

## Verbesserte Systemarchitektur

### Datenintegration

1. **Aggregationsebene**: Eine neue Komponente `DataAggregator` bündelt Anfragen an verschiedene Quellen (PSD2‑Banken, Broker, Krypto‑Börsen). Diese Schicht kapselt die Unterschiede der APIs und koordiniert Token‑Verwaltung, Rate‑Limits sowie Paginierung.
2. **Erweiterbare Konnektoren**: `Connector` dient als abstrakte Basisklasse; spezialisierte Klassen wie `Psd2Connector` für Bank‑Depots und `CryptoExchangeConnector` für Bitpanda implementieren sie. Weitere Adapter (z. B. für WealthAPI oder Parqet) können bei Bedarf ergänzt werden.
3. **NormalizationService** transformiert roh importierte Transaktionen in ein einheitliches Schema (Datum, Asset, Typ, ISIN/Ticker, Stückzahl, Kurs, Marktwert, Quelle), das in einer **zeitreihenoptimierten Datenbank** (PostgreSQL/TimescaleDB) gespeichert wird.

### Analyse und Berichterstellung

1. **AnalyticsService** berechnet Kennzahlen wie Volatilität, Value‑at‑Risk, Sharpe‑Ratio und führt **Anomalie‑Erkennung** durch (z. B. bei Kursausschlägen). Außerdem integriert er Sentiment‑Scores aus den News‑APIs.
2. **ReportingService** generiert täglich strukturierte Berichte (HTML/PDF) mit Vermögensaufstellung, Performance, Risiken, Nachrichtenüberblick und Handlungsempfehlungen. Ein **UserSettings**‑Modul speichert Präferenzen (Alarm‑Schwellen, Berichtsformat, Benachrichtigungszeit).
3. **NotificationService** verschickt Alerts via Push/E‑Mail, wenn Anomalien oder schlechte Sentiments ermittelt werden.
4. **Machine‑Learning‑Pipeline** (optional in späteren Phasen) nutzt historische Daten zur Prognose (z. B. LSTM/Transformer‑Modelle) und erstellt personalisierte Rebalancing‑Vorschläge.

### Sicherheit

1. **SecretsVault** speichert API‑Keys verschlüsselt und stellt sie den Connectors nur für die Dauer einer Anfrage zur Verfügung.
2. **OAuth/SCA‑Handling**: Die Anwendung muss Token‑Erneuerungen durchführen und Benutzer*innen ggf. zur erneuten Authentifizierung auffordern, wenn PSD2‑Tokens ablaufen oder deaktiviert werden.
3. **Rechtskonformität**: Das System beachtet die DSGVO (Datenminimierung, Recht auf Löschung) und verwendet ausschließlich **read‑only APIs**, um unautorisierte Transaktionen auszuschließen.

## Verbesserte UML‑Diagramme

Um die Anforderungen klar abzubilden und die Architektur nachvollziehbar zu gestalten, wurden die folgenden UML‑Diagramme überarbeitet und in separaten Dateien definiert:

1. **Klassendiagramm** – enthält nun zusätzliche Klassen (u. a. `DataAggregator`, `Connector`, `UserSettings`) und Enumerationen (z. B. `AssetType`, `AccountStatus`). Die Beziehungen wurden präzisiert, und Kompositionen/Aggregationen sind klar ausgewiesen.
2. **Komponentendiagramm** – zeigt neben den Grundkomponenten nun auch die Machine‑Learning‑Pipeline sowie die Secrets‑Verwaltung. Externe APIs (PSD2, Bitpanda, Marketaux, NewsAPI) sind als eigenständige Komponenten modelliert.
3. **Objektdiagramm** – demonstriert ein konkretes Beispielportfolio mit unterschiedlichen Kontoarten (Bank, Broker, Krypto) sowie offenen Positionen.
4. **Paketdiagramm** – gruppiert Klassen und Dienste in logische Schichten (Presentation, Application, Domain, Adapters, Infrastructure, MachineLearning), um Modularität und klare Verantwortlichkeiten zu gewährleisten.
5. **Use‑Case‑Diagramm** – erweitert um Use‑Cases wie „Alarm‑Schwellen anpassen“ und „Benachrichtigung abonnieren“. Es werden unterschiedliche Akteure (Investor*in, Admin, Scheduler) berücksichtigt.
6. **Kommunikationsdiagramm** – konkretisiert den Ablauf einer tagesaktuellen Synchronisation und enthält nun auch Fehlerszenarien (z. B. Token‑Ablauf, Rate‑Limit). Nummerierte Nachrichten erleichtern die Zuordnung.
7. **Zeitverlaufsdiagramm** – verfeinert den Scheduler‑Zyklus, zeigt parallele Abläufe (Ingestion, Analytics, Reporting) und weist auf potenzielle Verzögerungen hin.
8. **Zustandsdiagramm** – erweitert um weitere Zustände wie `LinkingFailed` und `Revoked`, um Account‑Probleme (z. B. Widerruf der Einwilligung oder fehlgeschlagene Verknüpfung) abzubilden.

## Verbesserte Gherkin‑Anforderungen

Die Gherkin‑Features wurden um zusätzliche Szenarien ergänzt, um Randfälle und negative Pfade abzudecken:

1. **Portfolio‑Aggregation**: Szenarien für fehlgeschlagene Verbindung (z. B. falscher Token, abgelaufene Einwilligung) und erneute Authentifizierung.
2. **Marktdaten und News**: Definition von Rate‑Limit‑Handling und Fallback‑Strategien bei API‑Ausfällen. Die Gültigkeit von Quotes wird geprüft (Zeitstempel darf nicht älter als 15 Minuten sein).
3. **Sentiment‑Analyse**: Festlegung eines Schwellenwerts für Alarmmeldungen und Berücksichtigung von Sprache/Region bei News.
4. **Security & Compliance**: Szenarien zu Schlüsselrotation, DSGVO‑Datenauszug und Löschanforderungen.
5. **Rebalancing**: Ergänzt um eine Schwellenwert‑Logik, die nur bei signifikanten Abweichungen Empfehlungen generiert.

Diese Verbesserungen schärfen die Spezifikation und erleichtern die Umsetzung in einer robusten und skalierbaren Lösung.