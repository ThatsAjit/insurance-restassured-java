# Insurance API Automation (REST Assured + Java, Cucumber BDD)

REST Assured / Cucumber-JVM / TestNG framework (Java 17, Maven) for a motor insurance REST API:
quotes (base premium, young-driver surcharge, third-party cover), policies issued from quotes,
policy cancellation, claims on active and cancelled policies, validation, expired-quote, not-found
and unauthorised paths.

There is no public demo insurance API, so the API contract is implemented as a **WireMock stub** that
ships inside the repository (`src/test/resources/wiremock/mappings`). The stub starts on a random
port at the beginning of the test run and the suite runs against it, which makes the build
self-contained and deterministic on CI. Point `base.url` at a real deployment to run the same
scenarios against it. The stub uses WireMock scenario states (a cancelled policy refuses claims) and
response templating to echo request values and date arithmetic.

Scenarios are written in Gherkin under `src/test/resources/features`. Step definitions call a service
class (the API equivalent of a page object) and share a per-scenario `ScenarioContext` through
PicoContainer, which also carries values remembered from one response into a later request (the
quote id used to buy a policy). Every scenario's HTTP transcript is attached to the Cucumber report.

Matching UI frameworks for the insurance domain: `insurance-selenium-java` and `insurance-playwright-dotnet`.

## Features and scenarios (24)

| Feature (tag) | Scenario |
|---|---|
| quotes-policies (`@quotes @policies`) | A comprehensive quote for an experienced driver uses the base premium |
| quotes-policies | A young driver pays a surcharge |
| quotes-policies | Third-party cover is cheaper |
| quotes-policies | A quote without a coverage type is rejected |
| quotes-policies | A policy is issued from a fresh quote |
| quotes-policies | A policy cannot be issued from an expired quote |
| quotes-policies | A policy can be fetched by number |
| quotes-policies | Cancelling a policy changes its status |
| quotes-policies | Calls without an API key are rejected |
| claims (`@claims`) | A claim on an active policy is submitted |
| claims | A claim on a cancelled policy is refused |
| claims | A claim on an unknown policy fails |
| claims | A claim without an amount is rejected |
| claims | A claim's status can be followed |
| claims | An unknown claim returns 404 |
| renewals (`@renewals`) | A renewal offer is made for a policy nearing its end |
| renewals | A cancelled policy cannot be renewed |
| renewals | A renewal is not open while more than 60 days remain |
| renewals | Accepting the offer issues the next policy |
| renewals | An offer cannot be accepted twice |
| renewals | A named driver can be added to a policy |
| renewals | A named driver must be at least 18 |
| renewals | The named drivers of a policy are listed |
| renewals | Drivers cannot be added to an unknown policy |

Responses are also validated against JSON schemas in `src/test/resources/schemas`.

## Running

Requirements: JDK 17 or newer and Maven 3.9.

```powershell
mvn test
```

Run one feature by tag:

```powershell
mvn test "-Dcucumber.filter.tags=@claims"
```

| Setting | Property / env var | Default |
|---|---|---|
| Base URL | `-Dbase.url` / `BASE_URL` | `embedded` (start the WireMock stub); any `https://...` targets a deployment |
| API key | `-Dapi.key` / `API_KEY` | `portfolio-demo-key` (what the stub expects in `X-Api-Key`) |
| Timeout | `-Dtimeout.seconds` / `TIMEOUT_SECONDS` | `30` |

Reports: `target/cucumber-reports/cucumber.html` (with the HTTP transcript per scenario) and
`cucumber.json`; TestNG output under `target/surefire-reports`.

## Continuous integration

`.github/workflows/api-tests.yml` runs the suite on every push and pull request to `main` and uploads the reports.

## Layout

```
pom.xml
src/main/java/com/insurance/api/
  config/ConfigReader.java        config.properties + system property / env overrides
  client/ApiClient.java           base request specification (base URL, JSON, API key, log filter)
  client/TrafficLogFilter.java    records requests and responses for the report
  services/InsuranceService.java  quotes, policies, claims
src/test/java/com/insurance/api/bdd/
  hooks/Hooks.java                WireMock lifecycle, state reset, transcript attachment
  steps/                          CommonSteps, InsuranceSteps
  support/ScenarioContext.java    per-scenario state (service, last response, remembered values)
  runners/TestRunner.java         Cucumber + TestNG runner
src/test/resources/
  features/                       quotes-policies, claims
  schemas/                        quote, policy, error
  wiremock/mappings/              the API stub (quotes-policies, claims, unauthorized)
  config.properties
```
