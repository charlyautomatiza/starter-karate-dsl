# AGENTS.md

## 1. Purpose & Scope
Maintain a small, executable Karate starter for REST and GraphQL API testing. This guide applies to any coding agent; it is not an agent registry or a product-specific prompt collection.

## 2. Repository Snapshot
- `pom.xml` and `mvnw`: Karate 2.x, JUnit Jupiter, Java 21+, pinned Maven and plugins.
- `src/test/java/examples/`: default REST, GraphQL and bounded-polling scenarios; `ExamplesTest` runs them in parallel.
- `src/test/java/mocks/`, `fixtures/`, `helpers/`: loopback test double, synthetic fixtures and reusable setup.
- `src/test/java/demos/`: explicit opt-in failing-report example, excluded from the default suite.
- `.github/workflows/`, `README.md`: CI, executable commands and learning guide.

## 3. Operating Principles
### Think Before Coding
- Read current code, open issues/PRs, and the official Karate docs for the pinned release. State assumptions and ask if ambiguity blocks correctness.
- Do not infer behavior from v1 examples or use deprecated compatibility shims just because they compile.
### Simplicity First
- Prefer native Karate Gherkin, fixtures and narrowly scoped helpers over Java glue, unnecessary abstractions or external services.
- Keep setup and teardown explicit. Add dependencies only with a measurable reason.
### Surgical Changes
- Touch only the files required. Preserve working examples, public commands and tags where practical; document intentional changes.
- Avoid copying vendor-specific instructions or creating a skill for basic repository guidance.
### Goal-Driven Execution
- Turn changes into observable criteria. Run `./mvnw -B -ntp clean verify` before calling the default suite passing; exercise changed tag and runner commands.
- Never hide failures with ignored assertions, skip flags, retries without predicates or empty suites.

## 4. Quality & Testing Standards
- Use exact status, schema and business assertions, including negative cases and GraphQL `errors` even on HTTP 200.
- Keep scenarios independent and parallel-safe: request unique test data, inspect returned ids, clean up where appropriate. Do not rely on execution order or fixed sleeps.
- Use explicit Content-Type for request bodies. Prefer native matchers and bounded `retry until` for eventual consistency.
- The mock binds to loopback on an ephemeral port; no real service calls, personal data or secrets in default CI. A GraphQL fixture is not a real resolver.
- Keep demo failures outside the passing suite. For Java changes use native `io.karatelabs` v2 APIs and JUnit 6.

## 5. Commit & Review
- One scoped branch and PR; check existing overlapping changes first, link relevant issues and include actual commands, scenario counts and unverified cases.
- Keep dependencies and actions pinned to verified stable versions; update README for breaking changes. Do not claim security scans or tests that did not run.
- Do not commit `target/`, credentials, generated test reports, IDE settings or personal data. Do not auto-merge.
