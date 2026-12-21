# TenantWall Test Report

**Generated:** Wed, Dec  9, 2026 11:18:15 PM
**DB:** 5000000 products
**Report dir:** `test-reports/20261209-231111/`

---

## 1. Concurrency Test

```
  Requests:    1000
  Threads:     20
  Completed:   1000
  Rows read:   100,000
  Leaks:       0
  Errors:      0
  Duration:    50.9s
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 59.60 s -- in com.megaexample.ConcurrencyIsolationIT
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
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
time="2026-12-09T23:16:40+02:00" level=info msg="  Check \"isolation_broken\" counter — must be 0" source=console
time="2026-12-09T23:16:40+02:00" level=info msg="  Check \"cross_tenant_blocked\" counter — must be > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 6176   25.730622/s
    isolation_broken...............: 0      0/s
    own_tenant_ok..................: 20279  84.486931/s
    success_rate...................: 79.48% 32299 out of 40633
    http_req_duration..............: avg=155.07ms min=1.99ms  med=88.08ms  max=2.28s    p(50)=88.08ms  p(90)=320.15ms p(95)=717.26ms p(99)=1.28s    p(99.9)=1.7s    
    http_reqs......................: 40633  169.286328/s
time="2026-12-09T23:16:40+02:00" level=error msg="thresholds on metrics 'success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=75.07ms  min=4ms     med=78.08ms  max=295.37ms p(50)=78.08ms  p(90)=177.99ms p(95)=190.1ms  p(99)=204.06ms p(99.9)=280.51ms
    latency_cross_ms...............: avg=136.35ms min=5.79ms  med=108.36ms max=474.57ms p(50)=108.36ms p(90)=289.16ms p(95)=302.37ms p(99)=382.41ms p(99.9)=402.49ms
    latency_cte_ms.................: avg=9.5ms    min=1.99ms  med=7.95ms   max=52.07ms  p(50)=7.95ms   p(90)=18.61ms  p(95)=22.03ms  p(99)=27.48ms  p(99.9)=46.31ms 
    latency_cust_ltv_ms............: avg=72.65ms  min=4.77ms  med=78.13ms  max=301.36ms p(50)=78.13ms  p(90)=173.25ms p(95)=188.95ms p(99)=205.25ms p(99.9)=293.72ms
    latency_list_ms................: avg=606.05ms min=34.72ms med=517.32ms max=2.28s    p(50)=517.32ms p(90)=1.19s    p(95)=1.37s    p(99)=1.68s    p(99.9)=1.99s   
    latency_lookup_ms..............: avg=71.68ms  min=2.63ms  med=75.51ms  max=317.9ms  p(50)=75.51ms  p(90)=174.89ms p(95)=186.74ms p(99)=202.45ms p(99.9)=279.23ms
    latency_low_stock_ms...........: avg=75.91ms  min=4.79ms  med=80.57ms  max=277.61ms p(50)=80.57ms  p(90)=178.89ms p(95)=190.33ms p(99)=204.32ms p(99.9)=236.09ms
    latency_sku_ms.................: avg=80.23ms  min=3ms     med=81.71ms  max=292.29ms p(50)=81.71ms  p(90)=182.15ms p(95)=194.4ms  p(99)=268.44ms p(99.9)=288.41ms
    latency_window_ms..............: avg=9.21ms   min=1.99ms  med=7.48ms   max=34.01ms  p(50)=7.48ms   p(90)=17.99ms  p(95)=21.08ms  p(99)=25.42ms  p(99.9)=33ms    
```

---

## 4. Strategies Test

```
❌ conflict: no warning
PASS=13  FAIL=1
```

---

## 5. Agent Stats

```
{"routing.pythonCalls":0,"routing.fallbacks":7645,"cache.hitRate":0.9597172441258462,"cache.loadTimeMicros":0,"cache.size":400,"cache.misses":8092,"cache.evictions":0,"routing.localCalls":400,"cache.hits":192788}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ❌ |
| Load test | ✅ |
| Strategies | ❌ |

**Artifacts:** `test-reports/20261209-231111/`
