# Benchmark Data Sizing Guide

Run the TenantWall benchmark at any data size, from a 2-minute smoke test to a 5M-row stress test.

> **Default size:** the benchmark ships with **20 tenants × 5,000 products = 100,000 product rows**.
> Use this guide to make it smaller (CI, slow laptops) or larger (stress testing).

**Reading time:** 5 minutes. **Resizing:** 3 commands + 1 seeder edit.

---

## Prerequisites

- Docker (the MySQL container is named `mega-mysql`, root password `root`)
- Maven and a JDK matching the project's `pom.xml`
- [k6](https://k6.io/docs/get-started/installation/)
- A bash shell. On Windows use **Git Bash** or **WSL2**; the scripts are not PowerShell.

All commands below run from the `megaexample` project root unless noted.

---

## Quick start

```bash
# 1. Edit the 5 constants in DataSeeder.java (see Step 1)

# 2. Empty the database
./benchmark/reset-db.sh

# 3. Reseed with the new size
mvn spring-boot:run -Dspring-boot.run.profiles=seed

# 4. Sync the test scripts with the new size: <TENANTS> <PRODUCTS_PER_TENANT>
./benchmark/apply-datasize.sh 20 5000

# 5. Run the benchmark
bash benchmark/run-all-tests.sh
```

---

## Step 1: Choose your size

Edit `src/main/java/com/megaexample/seed/DataSeeder.java` and change these five constants:

```java
private static final int TENANTS = 20;                  // number of tenants
private static final int PRODUCTS_PER_TENANT = 5_000;   // products per tenant
private static final int VARIANTS_PER_TENANT = 5_000;   // MUST equal PRODUCTS_PER_TENANT
private static final int CUSTOMERS_PER_TENANT = 50;     // customers per tenant
private static final int ORDERS_PER_TENANT = 50;        // orders per tenant
```

### Presets

| Preset  | TENANTS | PRODUCTS_PER_TENANT | CUSTOMERS / ORDERS per tenant | Product rows | Seed time (est.) | Min RAM | Use case |
|---------|--------:|--------------------:|------------------------------:|-------------:|-----------------:|--------:|----------|
| Smoke   | 5  | 1,000   | 10 / 10   | 5,000     | ~2 s     | 2 GB | CI, first run, sanity check |
| Default | 20 | 5,000   | 50 / 50   | 100,000   | ~10–20 s | 2 GB | Recommended for demos and GitHub |
| Medium  | 50 | 20,000  | 100 / 100 | 1,000,000 | ~2 min   | 3 GB | Local dev machine |
| Large   | 50 | 100,000 | 500 / 500 | 5,000,000 | ~15 min  | 8 GB (32 GB recommended) | Stress test |

"Product rows" counts only the `products` table. Other tables add more rows on top.

**Rules of thumb**

- `VARIANTS_PER_TENANT` must equal `PRODUCTS_PER_TENANT`. The seeder maps variants 1:1 to products, and a mismatch breaks foreign keys.
- Total product rows = `TENANTS × PRODUCTS_PER_TENANT`.
- Database size is roughly 500 bytes per row (5M rows ≈ 2.5 GB on disk). The MySQL container and the Java app both need memory, which is why the minimum RAM above is higher than the data size alone.

### Full-run time

On the reference machine (i7-9850H, 16 GB RAM, Docker Desktop), the **Default** preset takes about **15 minutes** for the full suite (see [Reference run](#reference-run-default-preset)). Use `--quick` for a faster pass (about 2 minutes on the Smoke preset). Medium and Large take longer; they have not been timed on the reference machine.

---

## Step 2: Empty the database

The seeder skips when data already exists (`SELECT COUNT(*) > 0` means skip), so you must empty the tables first.

### Option A: helper script (recommended)

Create `benchmark/reset-db.sh`:

```bash
#!/bin/bash
# Truncate all mega_demo tables and reset AUTO_INCREMENT
set -e
echo "Truncating mega_demo..."
docker exec mega-mysql mysql -uroot -proot mega_demo -e "
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE order_status_history;
TRUNCATE TABLE coupon_redemptions;
TRUNCATE TABLE coupons;
TRUNCATE TABLE audit_logs;
TRUNCATE TABLE invoice_lines;
TRUNCATE TABLE invoices;
TRUNCATE TABLE payment_transactions;
TRUNCATE TABLE payments;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE customers;
TRUNCATE TABLE product_variants;
TRUNCATE TABLE products;
TRUNCATE TABLE warehouses;
TRUNCATE TABLE suppliers;
TRUNCATE TABLE categories;
TRUNCATE TABLE countries;
TRUNCATE TABLE currencies;
TRUNCATE TABLE payment_methods;
TRUNCATE TABLE shipping_carriers;
TRUNCATE TABLE product_attributes;
TRUNCATE TABLE roles;
TRUNCATE TABLE permissions;
SET FOREIGN_KEY_CHECKS = 1;
"
echo "Done. All tables empty, AUTO_INCREMENT reset to 1."
```

```bash
chmod +x benchmark/reset-db.sh
./benchmark/reset-db.sh
```

> **Why `TRUNCATE` and not `DELETE`?** `TRUNCATE` resets `AUTO_INCREMENT` to 1. The test scripts assume `TENANT_001` starts at ID 1, and `DELETE` does not reset the counter.

### Option B: fresh database (nuclear)

Use this if truncating fails or you want a clean slate:

```bash
docker compose down -v      # removes the volume; all data is gone
docker compose up -d        # fresh database
# Flyway recreates the schema when the app starts
mvn spring-boot:run -Dspring-boot.run.profiles=seed
```

---

## Step 3: Reseed

```bash
mvn spring-boot:run -Dspring-boot.run.profiles=seed
```

Expected output for the Default preset:

```text
[START] Data Seeder: 20 tenants × 5K products
[COLS] Seeding lookup tables...
  [OK] Lookup tables seeded (7 tables)

  [OK] TENANT_001 seeded in 0.8s
  [OK] TENANT_002 seeded in 0.7s
  ...
  [OK] TENANT_020 seeded in 0.8s

[OK] Seeding complete in 17.3s

[DATA] Data Summary
  products                    100,000
  product_variants            100,000
  customers                     1,000
  orders                        1,000
  order_items                   3,000
  ...
```

### Verify

```bash
docker exec mega-mysql mysql -uroot -proot -e "
  SELECT tenant_id, COUNT(*) AS products, MIN(id) AS first_id, MAX(id) AS last_id
  FROM mega_demo.products
  GROUP BY tenant_id
  ORDER BY tenant_id
  LIMIT 3"
```

Expected for 20 × 5,000:

```text
tenant_id    products   first_id   last_id
TENANT_001   5000       1          5000
TENANT_002   5000       5001       10000
TENANT_003   5000       10001      15000
```

If `first_id` for `TENANT_001` is not `1`, the reset did not happen. Go back to Step 2 and reseed.

---

## Step 4: Sync the test scripts with the seed

Five files reference the data size. They **must** match your seed, otherwise the benchmark reports false leaks (see [Troubleshooting](#troubleshooting)).

### Option A: helper script (recommended)

Create `benchmark/apply-datasize.sh`:

```bash
#!/bin/bash
# Update test scripts with a new data layout.
# Usage: ./apply-datasize.sh <TENANTS> <PRODUCTS_PER_TENANT>
set -e

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <TENANTS> <PRODUCTS_PER_TENANT>"
    echo "Example: $0 20 5000"
    exit 1
fi

TENANTS=$1
PRODUCTS_PER_TENANT=$2
ID_T1_OWN=1
ID_T2_OWN=$((PRODUCTS_PER_TENANT + 1))

echo "Applying data size: $TENANTS tenants × $PRODUCTS_PER_TENANT products"
echo "  ID_T1_OWN = $ID_T1_OWN (first product of TENANT_001)"
echo "  ID_T2_OWN = $ID_T2_OWN (first product of TENANT_002)"

cd "$(dirname "$0")"

# loadtest.js: update JS defaults
sed -i.bak "s/__ENV.NUM_TENANTS || '[0-9]*'/__ENV.NUM_TENANTS || '$TENANTS'/" loadtest/loadtest.js
sed -i.bak "s/__ENV.PRODUCTS_PER_TENANT || '[0-9]*'/__ENV.PRODUCTS_PER_TENANT || '$PRODUCTS_PER_TENANT'/" loadtest/loadtest.js
rm -f loadtest/loadtest.js.bak

# test-jwt-e2e.sh, test-strategies.sh, test-load.sh: update ID_T1_OWN / ID_T2_OWN
for f in test-jwt-e2e.sh test-strategies.sh test-load.sh; do
    [ -f "$f" ] || continue
    sed -i.bak "s/^ID_T1_OWN=.*/ID_T1_OWN=$ID_T1_OWN/" "$f"
    sed -i.bak "s/^ID_T2_OWN=.*/ID_T2_OWN=$ID_T2_OWN/" "$f"
    rm -f "$f.bak"
done

# ConcurrencyIsolationIT.java: update Java constants
IT=../src/test/java/com/megaexample/ConcurrencyIsolationIT.java
if [ -f "$IT" ]; then
    sed -i.bak "s/TENANTS = [0-9_]*/TENANTS = $TENANTS/" "$IT"
    sed -i.bak "s/PRODUCTS_PER_TENANT = [0-9_]*/PRODUCTS_PER_TENANT = $PRODUCTS_PER_TENANT/" "$IT"
    sed -i.bak "s/ID_BASE = [0-9_]*/ID_BASE = 1/" "$IT"
    rm -f "$IT.bak"
fi

echo ""
echo "Done. Verify with:"
echo "  grep -nE 'NUM_TENANTS|PRODUCTS_PER_TENANT|ID_BASE' loadtest/loadtest.js | head -3"
echo "  grep -E 'ID_T1_OWN|ID_T2_OWN' test-*.sh"
```

```bash
chmod +x benchmark/apply-datasize.sh
./benchmark/apply-datasize.sh 20 5000
```

### Option B: manual edits

**`benchmark/loadtest/loadtest.js`** (near the top):

```javascript
const NUM_TENANTS = parseInt(__ENV.NUM_TENANTS || '20');                   // your TENANTS
const PRODUCTS_PER_TENANT = parseInt(__ENV.PRODUCTS_PER_TENANT || '5000');  // your PRODUCTS_PER_TENANT
const ID_BASE = 1;                                                          // always 1
```

**`benchmark/test-jwt-e2e.sh`, `benchmark/test-strategies.sh`, `benchmark/test-load.sh`** (top of each file):

```bash
ID_T1_OWN=1       # first product of TENANT_001
ID_T2_OWN=5001    # first product of TENANT_002 = PRODUCTS_PER_TENANT + 1
```

**`src/test/java/com/megaexample/ConcurrencyIsolationIT.java`**:

```java
private static final int TENANTS = 20;                   // your TENANTS
private static final int PRODUCTS_PER_TENANT = 5_000;    // your PRODUCTS_PER_TENANT
private static final long ID_BASE = 1;                   // always 1
```

---

## Step 5: Run the benchmark

```bash
# Fast pass (1 min load, 10 VUs)
bash benchmark/run-all-tests.sh --quick

# Full benchmark (3 min load, 30 VUs)
bash benchmark/run-all-tests.sh

# Load test only (faster iteration)
bash benchmark/test-load.sh

# Load test without the baseline run (the baseline takes ~4 min; skip it if you already have one)
bash benchmark/test-load.sh --skip-baseline
```

Expected final summary:

```text
════════════════════════════════════════════════════════════
  Summary
════════════════════════════════════════════════════════════
  Concurrency:  PASS
  JWT E2E:      PASS
  Load test:    PASS (0 leaks)
  Strategies:   PASS
════════════════════════════════════════════════════════════
```

---

## Troubleshooting

### `LEAK: TENANT_016 read 79603 from TENANT_001`

This is the most common error. It means the test scripts believe the data is a different size than what is in the database.

Example: with 20 × 5,000, product ID 79,603 belongs to `TENANT_016` (IDs 75,001–80,000). If the load test still has `PRODUCTS_PER_TENANT=100000`, it computes `TENANT_001`'s range as 1–100,000, decides 79,603 is `TENANT_001`'s data, and flags a cross-tenant read that is not real.

**Fix:** run Step 4 again so all five files match the seeder constants.

Check for a mismatch:

```bash
# What k6 thinks
grep "Tenants:\|Products per tenant:" results/intercepted/k6-output.txt | head -2

# What the database has
docker exec mega-mysql mysql -uroot -proot -N -e "
  SELECT CONCAT('TENANTS=', COUNT(DISTINCT tenant_id)),
         CONCAT('PRODUCTS_PER_TENANT=', COUNT(*)/COUNT(DISTINCT tenant_id))
  FROM mega_demo.products"
```

If the numbers differ, Step 4 did not run or did not take effect.

### `Already seeded: N products. Skipping.`

The seeder skips when data exists. Run Step 2 (reset), then reseed.

### `Rows read: 0` in the concurrency test

The concurrency test queries IDs `1..PRODUCTS_PER_TENANT`. Zero rows means either:

- The database is empty (the seeder did not run; check its logs), or
- `ID_BASE` is wrong. It must be `1`, not something like `800001`.

Fix: run the verify block from Step 3, then check that `ConcurrencyIsolationIT.java` has `ID_BASE = 1`.

### The benchmark is too slow on my laptop

Drop to the Smoke preset:

```text
TENANTS = 5
PRODUCTS_PER_TENANT = 1000
```

That is 5,000 product rows, about 2 seconds to seed and about 2 minutes to benchmark with `--quick`. The isolation result is the same at any size: it is binary (0 leaks, or more than 0), not scale-dependent.

### Out of memory during the benchmark

Approximate minimums (MySQL + Java app):

| Rows (products) | Minimum RAM |
|----------------:|------------:|
| 100,000   | 2 GB |
| 1,000,000 | 3 GB |
| 5,000,000 | 8 GB |

On a 16 GB machine, avoid the Large preset. Use Default or Medium, and lower the JVM flags from `-Xms2g -Xmx5g` to `-Xms1g -Xmx3g` in `test-load.sh` and `run-all-tests.sh`.

---

## File reference

| File | What to change | Value |
|------|----------------|-------|
| `src/main/java/com/megaexample/seed/DataSeeder.java` | `TENANTS`, `PRODUCTS_PER_TENANT`, `VARIANTS_PER_TENANT`, `CUSTOMERS_PER_TENANT`, `ORDERS_PER_TENANT` | Your choice |
| `benchmark/loadtest/loadtest.js` | `NUM_TENANTS`, `PRODUCTS_PER_TENANT`, `ID_BASE` | Match the seeder; `ID_BASE = 1` |
| `benchmark/test-jwt-e2e.sh` | `ID_T1_OWN`, `ID_T2_OWN` | `1`, `PRODUCTS_PER_TENANT + 1` |
| `benchmark/test-strategies.sh` | `ID_T1_OWN`, `ID_T2_OWN` | `1`, `PRODUCTS_PER_TENANT + 1` |
| `benchmark/test-load.sh` | `ID_T1_OWN`, `ID_T2_OWN` | `1`, `PRODUCTS_PER_TENANT + 1` |
| `src/test/java/com/megaexample/ConcurrencyIsolationIT.java` | `TENANTS`, `PRODUCTS_PER_TENANT`, `ID_BASE` | Match the seeder; `ID_BASE = 1` |

---

## Cheat sheet: one block per preset

### Smoke (5 × 1,000 = 5,000 rows)

```bash
# DataSeeder.java: TENANTS=5, PRODUCTS_PER_TENANT=1_000, VARIANTS_PER_TENANT=1_000,
#                  CUSTOMERS_PER_TENANT=10, ORDERS_PER_TENANT=10
./benchmark/reset-db.sh
mvn spring-boot:run -Dspring-boot.run.profiles=seed
./benchmark/apply-datasize.sh 5 1000
bash benchmark/run-all-tests.sh --quick
```

### Default (20 × 5,000 = 100,000 rows)

```bash
# DataSeeder.java: TENANTS=20, PRODUCTS_PER_TENANT=5_000, VARIANTS_PER_TENANT=5_000,
#                  CUSTOMERS_PER_TENANT=50, ORDERS_PER_TENANT=50
./benchmark/reset-db.sh
mvn spring-boot:run -Dspring-boot.run.profiles=seed
./benchmark/apply-datasize.sh 20 5000
bash benchmark/run-all-tests.sh
```

### Medium (50 × 20,000 = 1,000,000 rows)

```bash
# DataSeeder.java: TENANTS=50, PRODUCTS_PER_TENANT=20_000, VARIANTS_PER_TENANT=20_000,
#                  CUSTOMERS_PER_TENANT=100, ORDERS_PER_TENANT=100
./benchmark/reset-db.sh
mvn spring-boot:run -Dspring-boot.run.profiles=seed
./benchmark/apply-datasize.sh 50 20000
bash benchmark/run-all-tests.sh
```

### Large (50 × 100,000 = 5,000,000 rows)

Needs about 8 GB RAM minimum (32 GB recommended), about 8 GB free disk, and about 15 minutes to seed.

```bash
# DataSeeder.java: TENANTS=50, PRODUCTS_PER_TENANT=100_000, VARIANTS_PER_TENANT=100_000,
#                  CUSTOMERS_PER_TENANT=500, ORDERS_PER_TENANT=500
./benchmark/reset-db.sh
mvn spring-boot:run -Dspring-boot.run.profiles=seed
./benchmark/apply-datasize.sh 50 100000
bash benchmark/run-all-tests.sh
```

---

## What the results mean at each size

| Size | What it proves | Notes |
|------|----------------|-------|
| Smoke   | Isolation | Fast; may not saturate the load test |
| Default | Isolation + performance | Full workload runs |
| Medium  | Isolation + realistic performance | |
| Large   | Isolation + stress behavior | Heavy analytical queries may time out |

The isolation result (0 leaks vs. more than 0) does not depend on scale. If the baseline run leaks and the intercepted run does not, the agent works at any size. Only the performance numbers (latency, throughput, memory pressure) change with size. Pick the size that fits your hardware, not the one that looks most impressive.

---

## Reference run (Default preset)

Measured on an i7-9850H, 16 GB RAM, Docker Desktop:

| Test | Result | Wall time |
|------|--------|-----------|
| Seed (20 × 5K = 100K rows) | Done | ~10–20 s |
| Concurrency (1,000 requests) | 0 leaks | ~60 s |
| JWT E2E (6 checks) | Pass | ~5 s |
| Strategies (14 checks) | Pass | ~3 min |
| Load test, baseline (no agent) | 1,874 leaks (expected) | ~4 min |
| Load test, intercepted (with agent) | 0 leaks | ~4 min |
| **Full suite** | **Pass** | **~15 min** |

This is the "anyone can run this" baseline. Anything larger is a stress test, not a demo.