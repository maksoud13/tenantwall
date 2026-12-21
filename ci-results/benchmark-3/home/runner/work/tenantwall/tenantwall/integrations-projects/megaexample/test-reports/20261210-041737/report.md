# TenantWall Test Report

**Generated:** Thu, Dec 10, 2026  4:23:52 AM
**DB:** 100000 products
**Report dir:** `test-reports/20261210-041737/`

---

## 1. Concurrency Test

```
  Requests:    1000
  Threads:     20
  Completed:   1000
  Rows read:   100,000
  Leaks:       0
  Errors:      0
  Duration:    2.8s
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 11.76 s -- in com.megaexample.ConcurrencyIsolationIT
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
time="2026-12-10T04:22:16+02:00" level=info msg="  EXPECTED: isolation_broken = 0, cross_tenant_blocked > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 43241  180.167854/s
    isolation_broken...............: 22     0.091665/s
    own_tenant_ok..................: 692    2.883286/s
    success_rate...................: 49.95% 145622 out of 291505
    http_req_duration..............: avg=21.43ms min=514.59µs med=20.99ms max=191.07ms p(50)=20.99ms p(90)=32.53ms p(95)=38.51ms p(99)=55.73ms p(99.9)=93.83ms 
    http_reqs......................: 291505 1214.584079/s
time="2026-12-10T04:22:17+02:00" level=error msg="thresholds on metrics 'isolation_broken, success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=14.39ms min=2.51ms   med=13ms    max=133.75ms p(50)=13ms    p(90)=19.99ms p(95)=24.98ms p(99)=40.03ms p(99.9)=67.3ms  
    latency_cross_ms...............: avg=25.35ms min=5.17ms   med=23.99ms max=184.65ms p(50)=23.99ms p(90)=34.09ms p(95)=40.99ms p(99)=58.64ms p(99.9)=99.75ms 
    latency_cte_ms.................: avg=13.43ms min=514.59µs med=5ms     max=86.81ms  p(50)=5ms     p(90)=30ms    p(95)=35.04ms p(99)=51.61ms p(99.9)=77.67ms 
    latency_cust_ltv_ms............: avg=15.53ms min=3.1ms    med=14ms    max=120.63ms p(50)=14ms    p(90)=21.3ms  p(95)=26ms    p(99)=46.08ms p(99.9)=91.26ms 
    latency_list_ms................: avg=19.86ms min=3.52ms   med=17.99ms max=138.1ms  p(50)=17.99ms p(90)=30ms    p(95)=35ms    p(99)=51.06ms p(99.9)=79.51ms 
    latency_lookup_ms..............: avg=25.34ms min=3.99ms   med=23.99ms max=191.07ms p(50)=23.99ms p(90)=34ms    p(95)=40.79ms p(99)=58.99ms p(99.9)=104.72ms
    latency_low_stock_ms...........: avg=14.9ms  min=3.15ms   med=13ms    max=120ms    p(50)=13ms    p(90)=20.99ms p(95)=26.24ms p(99)=47.56ms p(99.9)=93.87ms 
    latency_sku_ms.................: avg=13.3ms  min=2.62ms   med=12ms    max=131.65ms p(50)=12ms    p(90)=18ms    p(95)=22ms    p(99)=36.87ms p(99.9)=64.77ms 
    latency_window_ms..............: avg=18.49ms min=994.2µs  med=5ms     max=104.03ms p(50)=5ms     p(90)=44ms    p(95)=50.99ms p(99)=69.88ms p(99.9)=93.33ms 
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
{"routing.pythonCalls":508,"routing.fallbacks":0,"cache.hitRate":0.999449886396124,"cache.loadTimeMicros":0,"cache.size":900,"cache.misses":914,"cache.evictions":0,"routing.localCalls":402,"cache.hits":1660561}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ✅ |
| Load test | ⚠️ |
| Strategies | ✅ |

**Artifacts:** `test-reports/20261210-041737/`
