# TenantWall Test Report

**Generated:** Thu, Dec 10, 2026  3:36:50 AM
**DB:** 0 products
**Report dir:** `test-reports/20261210-033055/`

---

## 1. Concurrency Test

```
[INFO] Tests run: 0, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD FAILURE
```

---

## 2. JWT E2E

```
JWT E2E: PASS=5 FAIL=1
```

---

## 3. Load Test (3m @ 30 VUs)

### Metrics
```
time="2026-12-10T03:35:14+02:00" level=info msg="  EXPECTED: isolation_broken = 0, cross_tenant_blocked > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 52324  218.012603/s
    isolation_broken...............: 0      0/s
    success_rate...................: 49.93% 174521 out of 349525
    http_req_duration..............: avg=17.84ms min=514.8µs med=18.99ms max=274.13ms p(50)=18.99ms p(90)=26ms    p(95)=29ms    p(99)=39.89ms p(99.9)=101.2ms 
    http_reqs......................: 349525 1456.327024/s
time="2026-12-10T03:35:15+02:00" level=error msg="thresholds on metrics 'success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=12.02ms min=2.59ms  med=11ms    max=148.75ms p(50)=11ms    p(90)=15.01ms p(95)=17.97ms p(99)=26.07ms p(99.9)=72.58ms 
    latency_cross_ms...............: avg=22.66ms min=5.7ms   med=21.99ms max=273.13ms p(50)=21.99ms p(90)=28ms    p(95)=31.1ms  p(99)=43.82ms p(99.9)=115.97ms
    latency_cte_ms.................: avg=3.33ms  min=514.8µs med=2.99ms  max=162.97ms p(50)=2.99ms  p(90)=5ms     p(95)=6ms     p(99)=10ms    p(99.9)=55.73ms 
    latency_cust_ltv_ms............: avg=12.93ms min=2.99ms  med=12ms    max=148.32ms p(50)=12ms    p(90)=16.99ms p(95)=19ms    p(99)=31.43ms p(99.9)=93.51ms 
    latency_list_ms................: avg=13.95ms min=2.99ms  med=13ms    max=172.11ms p(50)=13ms    p(90)=17.99ms p(95)=20ms    p(99)=28.99ms p(99.9)=69.52ms 
    latency_lookup_ms..............: avg=22.61ms min=5.22ms  med=21.99ms max=274.13ms p(50)=21.99ms p(90)=28ms    p(95)=31.78ms p(99)=44.3ms  p(99.9)=114.6ms 
    latency_low_stock_ms...........: avg=13.2ms  min=2.99ms  med=12ms    max=139.44ms p(50)=12ms    p(90)=16.99ms p(95)=19ms    p(99)=44.02ms p(99.9)=101.27ms
    latency_sku_ms.................: avg=11.78ms min=2.99ms  med=11ms    max=147.8ms  p(50)=11ms    p(90)=15ms    p(95)=17ms    p(99)=24ms    p(99.9)=58.05ms 
    latency_window_ms..............: avg=3.36ms  min=525.8µs med=2.99ms  max=72ms     p(50)=2.99ms  p(90)=5ms     p(95)=6ms     p(99)=10.84ms p(99.9)=45.99ms 
```

---

## 4. Strategies Test

```
❌ header: TENANT_001 own (want=200 got=404)
❌ header: TENANT_002 own (want=200 got=404)
❌ fixed: id=own (want=200 got=404)
❌ session: own (want=200 got=404)
❌ cookie: own (want=200 got=404)
❌ jwt: TENANT_001 own (want=200 got=404)
❌ jwt: TENANT_002 own (want=200 got=404)
PASS=7  FAIL=7
```

---

## 5. Agent Stats

```
{"routing.pythonCalls":501,"routing.fallbacks":0,"cache.hitRate":0.9995452718319767,"cache.loadTimeMicros":0,"cache.size":900,"cache.misses":905,"cache.evictions":0,"routing.localCalls":397,"cache.hits":1989295}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ❌ |
| JWT E2E | ❌ |
| Load test | ✅ |
| Strategies | ❌ |

**Artifacts:** `test-reports/20261210-033055/`
