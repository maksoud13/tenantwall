# TenantWall Test Report

**Generated:** Thu, Dec 10, 2026  4:34:20 AM
**DB:** 100000 products
**Report dir:** `test-reports/20261210-042811/`

---

## 1. Concurrency Test

```
  Requests:    1000
  Threads:     20
  Completed:   1000
  Rows read:   100,000
  Leaks:       0
  Errors:      0
  Duration:    2.7s
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 11.55 s -- in com.megaexample.ConcurrencyIsolationIT
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
```

---

## 2. JWT E2E

```
JWT E2E: PASS=6 FAIL=0
```

---

## 3. Load Test (3m @ 30 VUs)

### Metrics
```
time="2026-12-10T04:32:44+02:00" level=info msg="  EXPECTED: isolation_broken = 0, cross_tenant_blocked > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 44063  183.591813/s
    isolation_broken...............: 10     0.041666/s
    own_tenant_ok..................: 679    2.829105/s
    success_rate...................: 50.19% 146089 out of 291024
    http_req_duration..............: avg=21.47ms min=992.3µs med=20.99ms max=265.21ms p(50)=20.99ms p(90)=32.99ms p(95)=39ms    p(99)=56.78ms p(99.9)=99.27ms 
    http_reqs......................: 291024 1212.573446/s
time="2026-12-10T04:32:44+02:00" level=error msg="thresholds on metrics 'isolation_broken, success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=14.37ms min=2.58ms  med=13ms    max=132.11ms p(50)=13ms    p(90)=20ms    p(95)=24.99ms p(99)=41ms    p(99.9)=69.31ms 
    latency_cross_ms...............: avg=25.37ms min=5.33ms  med=23.99ms max=240.85ms p(50)=23.99ms p(90)=34.99ms p(95)=40.99ms p(99)=59.17ms p(99.9)=128.61ms
    latency_cte_ms.................: avg=13.46ms min=992.9µs med=5ms     max=112.46ms p(50)=5ms     p(90)=30ms    p(95)=35ms    p(99)=51.73ms p(99.9)=75.58ms 
    latency_cust_ltv_ms............: avg=15.6ms  min=2.99ms  med=13.99ms max=169.11ms p(50)=13.99ms p(90)=22ms    p(95)=26.99ms p(99)=50.35ms p(99.9)=96.85ms 
    latency_list_ms................: avg=19.84ms min=3.55ms  med=17.99ms max=142.34ms p(50)=17.99ms p(90)=30ms    p(95)=35.96ms p(99)=51.33ms p(99.9)=86.58ms 
    latency_lookup_ms..............: avg=25.37ms min=4ms     med=23.99ms max=265.21ms p(50)=23.99ms p(90)=35ms    p(95)=41.25ms p(99)=59.19ms p(99.9)=104.8ms 
    latency_low_stock_ms...........: avg=14.86ms min=3ms     med=13ms    max=154.77ms p(50)=13ms    p(90)=20.99ms p(95)=26ms    p(99)=49.34ms p(99.9)=88.2ms  
    latency_sku_ms.................: avg=13.34ms min=2.51ms  med=12ms    max=115.15ms p(50)=12ms    p(90)=18.99ms p(95)=23ms    p(99)=38.11ms p(99.9)=66.23ms 
    latency_window_ms..............: avg=19.17ms min=992.3µs med=5ms     max=115.93ms p(50)=5ms     p(90)=45.99ms p(95)=53ms    p(99)=73.98ms p(99.9)=100.54ms
```

---

## 4. Strategies Test

```
PASS=14  FAIL=0
🎉 ALL TESTS PASSED
```

---

## 5. Agent Stats

```
{"routing.pythonCalls":501,"routing.fallbacks":0,"cache.hitRate":0.9994538322269161,"cache.loadTimeMicros":0,"cache.size":900,"cache.misses":905,"cache.evictions":0,"routing.localCalls":400,"cache.hits":1656095}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ✅ |
| Load test | ⚠️ |
| Strategies | ✅ |

**Artifacts:** `test-reports/20261210-042811/`
