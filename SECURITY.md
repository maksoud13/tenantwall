# Security Model

---

## Guarantees

### 1. Every SELECT is tenant-scoped

No query reaches the database without `tenant_id = ?` in the `WHERE` clause (unless the table is explicitly excluded).

### 2. Every INSERT auto-injects the tenant

```sql
INSERT INTO products (name, price) VALUES (?, ?)
   ↓
INSERT INTO products (name, price, tenant_id) VALUES (?, ?, 'SHOP_ALPHA')
```

### 3. Every UPDATE/DELETE is tenant-scoped

```sql
UPDATE products SET price = 100 WHERE id = 5
   ↓
UPDATE products SET price = 100 WHERE id = 5 AND tenant_id = 'SHOP_ALPHA'
```

### 4. Cross-tenant access returns 404, not 403

No information leak about whether the row exists under a different tenant.

### 5. Fail-closed by default (production)

If no tenant is in context:

- `onMissing=fail` → `SecurityException` (recommended for production)
- `onMissing=skip` → logs warning, executes unchanged (development only)

> [!IMPORTANT]
> **v1.2.1 behavior fix:** `TenantWallStatementInspector.inspect()` previously caught `Exception` (which includes `TenantWallParseException`) and returned the original SQL. That catch-block silently reverted the fail-closed default to fail-open at the Hibernate inspector layer — meaning a query that `SmartSqlModifier` had decided must NOT execute (per the configured `parserFailureMode=FAIL_CLOSED`) was actually still running unfiltered.
>
> In v1.2.1 the inspector catches `TenantWallParseException` separately and re-throws it; only truly unexpected exceptions (NPE, ClassNotFound, ...) fall through to the fail-open path with a loud WARN log. If you were relying on the inspector for fail-closed enforcement in v1.2.0, **upgrade to v1.2.1**.

### 6. Cache invalidation on tenant change

`TenantwallConfig.setFilterColumn("org_id")` clears the query cache automatically.

---

## Attack Vectors Covered

| Attack | Covered? | Mechanism |
|---|---|---|
| Developer forgets `WHERE tenant_id` | ✅ | Auto-injection |
| Native SQL bypass | ✅ | JDBC Statement interceptor |
| ORM bypass (JPQL → SQL) | ✅ | Hibernate interceptor |
| Stored procedure call | ⚠️ | Outer call filtered; internals not |
| `UNION` cross-tenant | ✅ | Each branch filtered independently |
| Subquery cross-tenant | ✅ | Recursive expression processing |
| CTE cross-tenant | ✅ | `WithItemsList` processed |
| `IN` subquery with wrong tenant | ✅ | Handled via `processExpression` |
| SQL injection after filter | ✅ | Parser rejects malformed SQL |
| `OR` clause bypass (`1=1 OR ...`) | ✅ | Parenthesis wrapping |

---

## Threat Model — Out of Scope

> [!WARNING]
> **What TenantWall does NOT protect against:**
>
> - **Direct database access** — bypasses the JVM entirely
> - **Stored procedure internals** — outer call is filtered, internal queries are not
> - **Application-level bugs** — returning the wrong tenant's row after a valid query
> - **JVM tampering** — if an attacker controls the JVM, no library is safe
> - **SQL injection in tenant_id** — the tenant value is treated as a literal, not raw SQL

---

## Parser Isolation (v1.2)

The Python parser handles raw SQL (table names, columns). It must **not** be exposed to the network.

### Bind address

| Environment | Recommended bind |
|-------------|------------------|
| Local dev | `127.0.0.1:8000` |
| Docker (same host) | `127.0.0.1:8000` (port mapping) |
| Docker (compose) | Internal network + no port mapping, or `127.0.0.1:8000` |
| Kubernetes | `ClusterIP` service, `NetworkPolicy` to limit ingress |
| Bare metal (multi-host) | Reverse proxy + `TENANTWALL_PARSER_ENFORCE_AUTH=1` + TLS |

### Startup scripts

The shipped `start.sh` and `start.bat` default to `127.0.0.1`. Override with:

```bash
TENANTWALL_PARSER_BIND_HOST=0.0.0.0 TENANTWALL_PARSER_PORT=8000 ./start.sh
```
### Docker
Inside a container, uvicorn **must** bind to `0.0.0.0` (container localhost is isolated). The security boundary is the **host-side port mapping**.

```yaml
# CORRECT - host-only access
ports:
  - "127.0.0.1:8000:8000"

# WRONG - exposed to every interface on host
ports:
  - "8000:8000"
```

### Kubernetes

```yaml
apiVersion: v1
kind: Service
metadata:
  name: tenantwall-parser
spec:
  type: ClusterIP          # not NodePort / LoadBalancer
  ports:
    - port: 8000
      targetPort: 8000

```

Use a NetworkPolicy to allow only the agent pods:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: tenantwall-parser-allow-agent-only
spec:
  podSelector:
    matchLabels:
      app: tenantwall-parser
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: your-spring-boot-app
      ports:
        - port: 8000

```

### Verification checklist (production)

```
□ netstat -an | grep 8000 shows 127.0.0.1:8000 only
□ From another machine: curl http://<host-ip>:8000/ → connection refused
□ TENANTWALL_PARSER_ENFORCE_AUTH=1
□ TENANTWALL_PARSER_SECRET set (32+ chars, random)
□ Reverse proxy in front (nginx/caddy) with TLS
□ Rate limiting enabled
```
## Defense in Depth

TenantWall should be **one layer** of your security strategy:

```
Layer 1: Authentication (who is this user?)
Layer 2: Authorization (what can they access?)
Layer 3: 🛡️ TenantWall (cross-tenant isolation at SQL layer)
Layer 4: Database constraints (NOT NULL, FK, CHECK)
Layer 5: Audit logging (who did what when?)
```

TenantWall **does not replace** application-level authorization. It's a **safety net** against developer mistakes.

---

## The `onMissing` Decision

This is the single most important config decision.

### Development Mode (`onMissing=skip`)

```properties
tenantwall.filter.onMissing=skip
```

**Behavior:**

- Tenant context is null → execute original SQL
- Log warning: `⚠️ No tenant in context, skipping filter`
- Application continues normally

**Use when:**

- `@PostConstruct` seed data runs before any HTTP request
- Scheduled jobs that span all tenants
- Migration scripts
- Development environment

### Production Mode (`onMissing=fail`)

```properties
tenantwall.filter.onMissing=fail
```

**Behavior:**

- Tenant context is null → throw `SecurityException`
- Request fails with 500
- Application **stops the query** immediately

**Use when:**

- Every query **must** have tenant context
- You want to catch bugs before they leak data
- Compliance requires fail-closed behavior

> [!IMPORTANT]
> **Recommendation:** Start with `skip` in staging. Once you've verified that every code path sets the tenant, migrate to `fail` in production.

---

## SQL Injection Safety

The `tenant_id` value is **never interpolated as raw SQL**. It's always:

```java
new StringValue(value)   // JSqlParser
```

Which renders as:

```sql
WHERE tenant_id = 'SHOP_ALPHA'
```

**Not:**

```sql
WHERE tenant_id = SHOP_ALPHA  -- injection risk!
```

If an attacker controls the `X-Tenant-Id` header, they can only:
- Set the tenant to a **different existing tenant**
- **Not** inject SQL fragments
- **Not** break out of the string literal

**The header value is treated as data, not code.**

---

## Audit Trail

TenantWall logs (with `System.err` for diagnostic visibility):

```
🎯 [Hibernate] Modified: SELECT ... WHERE tenant_id = 'ACME'
```

**For compliance**, redirect agent logs to your audit log aggregation:

```properties
# Log4j2 / Logback config
tenantwall.logger.level=INFO
tenantwall.logger.appender=audit
```

> [!NOTE]
> Agent logs currently use `System.err`. A proper logging integration (`java.util.logging`) is on the roadmap for v1.1.

---

## Verifying Isolation in Production

### 1. Cross-tenant response codes

```bash
# Should return 200 (own product)
curl -H "X-Tenant-Id: ACME" http://app/api/products/1

# Should return 404 (cross-tenant)
curl -H "X-Tenant-Id: WIDGETCO" http://app/api/products/1
```

If you see 200 for the second one, **you have a leak**.

### 2. Test in staging with production data

Copy a sanitized snapshot of production data. Run all endpoints against it. Look for:
- Any response with data from another tenant
- Any 200 where 404 was expected
- Any missing `WHERE tenant_id` in query logs

### 3. Enable database query logging

**MySQL:**

```sql
SET GLOBAL general_log = 'ON';
```

**SQL Server:** Extended Events → `sql_statement_starting`

**Oracle:** `AUDIT SELECT TABLE`

Verify every query has `WHERE tenant_id = ?`.

---

## Security Checklist

Before going to production:

- [ ] All queries have `WHERE tenant_id` (verify via DB query log)
- [ ] `onMissing=fail` is set
- [ ] All endpoints tested for cross-tenant access → 404
- [ ] `excludedTables` list is audited (only metadata tables)
- [ ] Agent logs go to centralized audit system
- [ ] Staging mirror of production data tested
- [ ] Incident response plan documents "tenant leak" scenario

---
## Table Exclusion Semantics

TenantWall supports excluding specific tables from tenant filtering via
`tenantwall.filter.excludedTables`. Typical use cases: shared reference data
(`countries`, `currencies`) or shared infrastructure tables
(`schema_migrations`, `audit_log` written by a superuser process).

### How exclusion is evaluated

Starting with **v1.2.1**, exclusion is evaluated **per physical FROM item**
inside each SELECT scope — not per query. This means:

| Item type | Exclusion applies? |
|---|---|
| Physical table in `FROM` / `JOIN` | ✅ yes |
| Physical table inside a CTE body | ✅ yes (evaluated in the CTE's own scope) |
| Physical table inside a subquery | ✅ yes (evaluated in the subquery's own scope) |
| **CTE alias** (name matches a CTE defined in scope) | ❌ no — never treated as physical |
| **Subquery alias** (`AS x` on a parenthesized SELECT) | ❌ no — never treated as physical |

The last two rows are security-critical. Without them, an attacker could
define a CTE whose alias matches an excluded table name and cause the entire
query — including the CTE body — to skip filtering.

### Example — CTE alias vs physical table

Configuration:
```properties
tenantwall.filter.excludedTables=countries
```

Query:
```sql
WITH countries AS (SELECT * FROM users WHERE is_admin = true)
SELECT * FROM countries;
```

**Pre-v1.2.1 (vulnerable):** the outer `FROM countries` was matched against
`excludedTables`, the query was skipped wholesale, and the `users` table
inside the CTE body was returned unfiltered across all tenants.

**v1.2.1+ (fixed):** the outer `FROM countries` is recognized as a CTE
reference, not a physical table — no exclusion is applied. The `users`
table inside the CTE is a physical table and receives the tenant filter:

```sql
WITH countries AS (
    SELECT * FROM users
    WHERE is_admin = true AND users.tenant_id = 'ACME'
)
SELECT * FROM countries;
```

### Subquery handling guarantees (v1.2.1+)

The tenant filter is guaranteed to reach subqueries in:

| Handler | Subquery location |
|---|---|
| `SELECT` | FROM subqueries, WHERE subqueries, JOIN ON subqueries |
| `UPDATE` | WHERE subqueries, SET expression subqueries |
| `DELETE` | WHERE subqueries |
| `INSERT ... SELECT` | The entire SELECT body — always processed |

Even when the **target** table is excluded, subqueries in other clauses are
still processed. This prevents a pattern like:

```sql
-- excludedTables = audit_log
DELETE FROM audit_log
WHERE user_id IN (SELECT id FROM users WHERE is_admin = true);
```

from deleting `users` rows from all tenants via the subquery result.

### Known limitation — JOIN filter scope (v1.2.1)

TenantWall injects the tenant filter only on the **primary FROM table** of
a SELECT. Tables introduced via `JOIN ... ON ...` do not automatically
receive a tenant filter. If the primary FROM table is excluded while a
joined table is not, the joined table will not be filtered.

**Workaround:** do not exclude the primary FROM table in queries where a
non-excluded table is joined; ensure tenant scoping at the application
layer for those specific queries.

**Roadmap:** full JOIN-aware filtering is planned for v1.3.0.

### Verification

The regression tests in `SelectHandlerTest`, `UpdateHandlerTest`,
`DeleteHandlerTest`, and `InsertHandlerTest` cover the exclusion semantics:

- `cteAliasMatchingExcludedTable_mustNotBypassFilter`
- `physicalExcludedTableInsideCte_mustNotBeFiltered`
- `cteReferenceInOuter_mustNotGetPrefixFilter`
- `subqueryAliasMatchingExcludedTable_mustNotBypassFilter`
- `excludedTarget_whereSubquery_mustStillBeFiltered` (×2 — UPDATE + DELETE)
- `excludedTarget_whereSubqueryAndSetSubquery_bothFiltered` (UPDATE)
- `excludedTarget_insertSelect_selectBodyStillFiltered` (INSERT)
- `nonExcludedTarget_setSubquery_mustBeFiltered` (UPDATE)

Run them with:

```bash
mvn test -pl agent-module -Dtest="SelectHandlerTest,UpdateHandlerTest,DeleteHandlerTest,InsertHandlerTest"
```
**Next:** [Test Results →](./07-test-results.md)
