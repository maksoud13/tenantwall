<div align="center">
  <img src="./assets/tenantwalllogo.svg" alt="TenantWall - Integration Agent" width="100%" />
</div>

<br />

> **Zero-code multi-tenant data isolation for any JDBC database.**

[![Maven Central](https://img.shields.io/maven-central/v/io.github.maksoud13/tenantwall-spring-boot-starter.svg?label=Maven%20Central)](https://central.sonatype.com/artifact/io.github.maksoud13/tenantwall-spring-boot-starter)
[![Docker Pulls](https://img.shields.io/docker/pulls/maksoud13/tenantwall-parser.svg?label=Docker%20Hub)](https://hub.docker.com/r/maksoud13/tenantwall-parser)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./docs/13-license.md)
[![Java](https://img.shields.io/badge/Java-21%2B-orange)](https://openjdk.org/)
[![Tests](https://img.shields.io/badge/tests-414-brightgreen)](docs/07-test-results.md)
[![Databases](https://img.shields.io/badge/databases-4-blue)](./docs/05-support-matrix.md)
[![Strategies](https://img.shields.io/badge/strategies-5-purple)](./docs/03-the-solution.md#tenant-resolution-strategies-v11)
[![Benchmark](https://github.com/maksoud13/tenantwall/actions/workflows/benchmark.yml/badge.svg)](https://github.com/maksoud13/tenantwall/actions/workflows/benchmark.yml)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/17512/badge)](https://www.bestpractices.dev/projects/17512)

TenantWall is a Java agent that intercepts every SQL query at the JDBC layer and injects tenant filters — with **zero application code changes**. It works with any framework that uses JDBC (Spring Boot, Quarkus, plain Java) and any database.

**SELECT** — row-level read isolation:

```diff
- SELECT * FROM products;
+ SELECT * FROM products WHERE tenant_id = 'ACME';
```

**CTE with aggregation** — filters are pushed *inside* the `WITH` body, not just the outer query:

```diff
- WITH totals AS (SELECT customer_id, SUM(amount) total FROM orders GROUP BY customer_id)
- SELECT * FROM totals;
+ WITH totals AS (SELECT customer_id, SUM(amount) total FROM orders WHERE orders.tenant_id = 'ACME' GROUP BY customer_id)
+ SELECT * FROM totals;
```

`INSERT`, `UPDATE`, and `DELETE` receive the same treatment (`tenant_id` injected at schema position on insert, `WHERE` clause hardened on update/delete). Worked examples for all four operations — including chained CTEs with JOINs — in [docs/03-the-solution.md](./docs/03-the-solution.md).

Your application code doesn't change. Not one line. Not one annotation.

---

## Why TenantWall?

| Approach | Code Changes | Coverage | Tenant Strategies | DB Lock-in |
|:---|:---|:---|:---|:---|
| **TenantWall** | **Zero** | All JDBC queries | 5 strategies | None |
| Native RLS / VPD | Extensive | DB-specific | Session variable | Full |
| ShardingSphere | Moderate | Sharding rules only | N/A | Moderate |
| Hibernate MultiTenancy | Significant | ORM-tracked only | Single | Hibernate |

---

## Quick Start (2 minutes)

> **Requirements:** Java 21+, Maven 3.9+, Docker. Spring Boot is the fastest path (starter module), but the agent itself works with Quarkus, plain Java, or Tomcat WARs — see [non-Spring launch](#non-spring-launch).

### 1. Add the dependencies (Maven Central)

```xml
<dependency>
    <groupId>io.github.maksoud13</groupId>
    <artifactId>tenantwall-spring-boot-starter</artifactId>
    <version>1.2.2</version>
</dependency>

<dependency>
    <groupId>io.github.maksoud13</groupId>
    <artifactId>agent-module</artifactId>
    <version>1.2.2</version>
    <scope>provided</scope>
</dependency>
```

`tenantwall-spring-boot-starter` handles Spring auto-registration. `agent-module` is the actual `-javaagent:` jar — `provided` so it isn't packaged into your fat jar. Both resolve to `~/.m2/repository/io/github/maksoud13/...` after `mvn dependency:resolve`.

### 2. Start the Python parser (Docker Hub)

```bash
docker run -d --name tenantwall-parser \
  -p 127.0.0.1:8000:8000 \
  -e TENANTWALL_PARSER_SECRET="change-me-to-32-char-secret-minimum" \
  maksoud13/tenantwall-parser:1.2.2
```

> The parser is only invoked for complex queries (CTEs, window functions). Simple `SELECT / INSERT / UPDATE / DELETE` rewrite in-process on the JVM — no Python needed if you never run CTEs. But OLAP-style queries **will fail closed** without it, so the parser is strongly recommended even in dev.

### 3. Create `tenantwall.properties`

The agent reads this file **before Spring starts**, so it's a standalone properties file — not `application.yml`. Minimum viable config:

```properties
# How to extract the tenant from each request. Pick exactly one strategy.
tenantwall.tenant.strategy=header
tenantwall.tenant.headerName=X-Tenant-Id

# Column injected into every query
tenantwall.filter.column=tenant_id

# What happens when no tenant is present in the request.
# FAIL = reject the query (safe default), SKIP = run unfiltered (do NOT use in prod)
tenantwall.filter.onMissing=FAIL

# How tenant_id is set on INSERT.
# APPEND = add tenant_id as the last column (requires explicit column list in INSERT)
tenantwall.insert.strategy=APPEND

# Parser sidecar (required for CTE / window function support)
tenantwall.parser.url=http://localhost:8000
tenantwall.parser.secret=change-me-to-32-char-secret-minimum
```

> The `parser.secret` must match `TENANTWALL_PARSER_SECRET` in the Docker command above. Mismatch produces a **401 from the parser and a fail-closed rejection** on every CTE query — this is intentional (better to reject than leak), not a bug.

### 4. Launch your app with the agent

**`mvn spring-boot:run`** — easiest path, no classpath gymnastics needed:

```bash
mvn spring-boot:run \
  -Dspring-boot.run.jvmArguments="\
    -javaagent:${HOME}/.m2/repository/io/github/maksoud13/agent-module/1.2.2/agent-module-1.2.2.jar \
    -Dtenantwall.config=/absolute/path/to/tenantwall.properties"
```

**`java -jar`** — the agent loads before the app classpath, so SLF4J must be on the boot classpath explicitly:

```bash
AGENT_JAR=~/.m2/repository/io/github/maksoud13/agent-module/1.2.2/agent-module-1.2.2.jar
SLF4J=$(find ~/.m2/repository/org/slf4j/slf4j-api -name "slf4j-api-*.jar" | tail -1)
LOGBACK_C=$(find ~/.m2/repository/ch/qos/logback/logback-classic -name "logback-classic-*.jar" | tail -1)
LOGBACK_CORE=$(find ~/.m2/repository/ch/qos/logback/logback-core -name "logback-core-*.jar" | tail -1)
BOOTCP="${SLF4J}:${LOGBACK_C}:${LOGBACK_CORE}"

java \
  -javaagent:"${AGENT_JAR}" \
  -Xbootclasspath/a:"${BOOTCP}" \
  -Dtenantwall.config=/absolute/path/to/tenantwall.properties \
  -jar your-app.jar
```

> **Windows:** use `;` (semicolon) as the `-Xbootclasspath/a:` separator instead of `:`. Or just use `mvn spring-boot:run` above — the Maven plugin loads SLF4J before the agent so no extra flags are needed.

<a name="non-spring-launch"></a>
**Non-Spring** — same `-javaagent:` + `-Dtenantwall.config=` flags. The `tenantwall-spring-boot-starter` dependency only exists for Spring's auto-registration of the `TenantWallFilter` bean; the agent itself is framework-agnostic.

### 5. Verify it works

```bash
# Cross-tenant read should return 404 (product 1 belongs to TENANT_001)
curl -H "X-Tenant-Id: TENANT_002" http://localhost:8080/api/products/1

# Own-tenant read should return 200
curl -H "X-Tenant-Id: TENANT_001" http://localhost:8080/api/products/1

# No tenant header: 500 with TenantWallParseException
# (because filter.onMissing=FAIL — this is the fail-closed default)
curl http://localhost:8080/api/products/1
```

If cross-tenant returns **200 with data**, the agent isn't attached — check that startup log shows `[AGENT] tenantwall Agent Loaded`.

### Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `ClassNotFoundException: io.github.maksoud13.agent.tenantwallAgent` | v1.2.1 jar (`MANIFEST.MF` bug) | Upgrade to 1.2.2 — v1.2.1 does not load |
| `NoClassDefFoundError: org/slf4j/LoggerFactory` | `-jar` launch without `-Xbootclasspath/a:` | Use `mvn spring-boot:run`, or pass the `-Xbootclasspath/a:` from step 4 |
| `TenantWallParseException: Python service rejected auth (HTTP 401)` | `tenantwall.parser.secret` doesn't match `TENANTWALL_PARSER_SECRET` | Make them match |
| `TenantWallParseException: tenant ID is missing` | No tenant in request (no header/cookie/JWT claim) | Expected with `onMissing=FAIL` — send the tenant, or set `onMissing=SKIP` for tests |
| No `[AGENT] tenantwall Agent Loaded` in startup log | `-javaagent:` not passed, or wrong jar path | Check the jar path exists: `ls -l $(echo $AGENT_JAR)` |

---

## The 5 Tenant Strategies

Pick exactly one strategy per JVM — config validation fails fast on bad values.

| Strategy | Reads tenant from | Best for |
|:---|:---|:---|
| `header` | `X-Tenant-Id` HTTP header | APIs, microservices |
| `fixed` | Hard-coded config value | Single-tenant, tests |
| `session` | `HttpSession` attribute | Traditional web apps |
| `cookie` | HTTP cookie (`tenant_id`) | Legacy apps, SPAs |
| `jwt` | JWT claim (`tenant_id`) | OAuth2/OIDC APIs |

Full details: [The Solution → Tenant Resolution Strategies](./docs/03-the-solution.md#tenant-resolution-strategies-v11).

---

## Test Results

> Full details: [docs/07-test-results.md](./docs/07-test-results.md)

### Summary

| Category | Tests | Status |
|:---|:---:|:---|
| Unit — Java | 256 | ✅ 256 / 256 |
| Unit — Python | 48 | ✅ 48 / 48 |
| Integration — 3 DBs | 88 | ✅ 88 / 88 |
| Strategy tests | 14 | ✅ 14 / 14 |
| Concurrency (1,000 parallel) | 2 | ✅ 2 / 2, 0 leaks |
| JWT E2E | 6 | ✅ 6 / 6 |
| Load test (8,439 requests) | — | ✅ 98.11% success, 0 leaks |

**Total: 414 automated tests** across Java (256) + Python (48) + Integration (88) + Strategy (14) + Concurrency (2) + JWT E2E (6).

### Coverage (JaCoCo)

| Metric | Covered | Total | % |
|:---|---:|---:|---:|
| Line | 950 | 1,297 | **73.3%** |
| Branch | 457 | 701 | **65.2%** |
| Method | 165 | 208 | 79.3% |
| Class | 22 | 29 | 75.9% |

CI gate is 40% (enforced in `pom.xml`). Security-critical classes (handlers, modifier, parser) are at 80–95%. Known per-class gaps are listed in [docs/07-test-results.md](./docs/07-test-results.md#coverage).

### Performance (with agent)

| Endpoint | p50 | p95 | p99 |
|:---|:---:|:---:|:---:|
| lookup | 96 ms | 201 ms | 283 ms |
| SKU | 98 ms | 205 ms | 288 ms |
| cross-tenant (blocked) | 121 ms | 317 ms | 403 ms |
| paginated list | 984 ms | 2.2 s | 2.88 s |

Agent overhead at the JVM level: `process_cpu_usage` = 4.3%, `jvm_gc_overhead` = 0.043%, `hikaricp_connections_timeout` = 0. Latency numbers above are dominated by DB query time on 5M rows; the agent's per-query rewrite cost is in the low single-digit microseconds after cache warm-up.

---

## Security Patch History

| Version | Fix |
|:---|:---|
| **v1.2.2** | **Hotfix: `Premain-Class` corrected.** v1.2.1 shipped to Maven Central with `MANIFEST.MF` setting `Premain-Class` to the Maven groupId (`io.github.maksoud13.agent.tenantwallAgent`) instead of the actual Java class (`com.tenantwall.agent.tenantwallAgent`). Every v1.2.1 user got `ClassNotFoundException` on startup — the jar did not load. Also made `Logger log` fields `public` on 17 classes to avoid `IllegalAccessError` when ByteBuddy-inlined advice accesses them. **v1.2.1 is unusable; upgrade to v1.2.2.** |
| v1.2.1 | `TenantWallStatementInspector.inspect()` now reads the configured `tenantwall.filter.column` instead of a hardcoded `"tenant_id"`. Previously, configuring `-Dtenantwall.filter.column=org_id` had no effect at the Hibernate inspector layer — the inspector still injected `WHERE tenant_id = '...'`, which would fail at the DB layer with a misleading "unknown column" error or, worse, silently run unfiltered if the DB ignored the predicate. |
| v1.2.1 | `TenantWallStatementInspector.inspect()` now lets `TenantWallParseException` propagate instead of catching `Exception` and returning the original SQL. The previous catch-block silently reverted the fail-closed default to fail-open. |

**If you are on v1.2.0 or v1.2.1 and use the Hibernate `TenantWallStatementInspector` (auto-registered by the starter or wired manually), upgrade to v1.2.2.** v1.2.0 has the security fixes missing; v1.2.1 is broken on load.

---

## Verified Databases

| Database | Version | Driver | Tests |
|:---|:---|:---|:---|
| MySQL | 8.0 | mysql-connector-j 8.3.0 | ✅ 30 / 30 |
| SQL Server | 2022 | mssql-jdbc 12.6.1 | ✅ 29 / 29 |
| Oracle | XE 21c | ojdbc11 23.4.0 | ✅ 29 / 29 |

See full [support matrix](./docs/05-support-matrix.md).

---

## Documentation

| Section | Description |
|:---|:---|
| [Executive Summary](./docs/01-executive-summary.md) | What TenantWall is and why it matters |
| [The Problem](./docs/02-the-problem.md) | Silent leaks in multi-tenant SaaS |
| [The Solution](./docs/03-the-solution.md) | Zero-code interception + 5 strategies |
| [Getting Started](./docs/09-getting-started.md) | 2-minute integration guide |
| [Configuration](./docs/10-configuration.md) | All config keys, sources, and strategies |
| [Security Model](./docs/06-security-model.md) | What's guaranteed and what's out of scope |
| [Roadmap](./docs/11-roadmap.md) | Shipped, in progress, deferred |

---

## License

MIT — see [docs/13-license.md](./docs/13-license.md).