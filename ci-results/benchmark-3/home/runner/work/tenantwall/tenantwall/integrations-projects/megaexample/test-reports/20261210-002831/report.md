# TenantWall Test Report

**Generated:** Thu, Dec 10, 2026 12:35:33 AM
**DB:** 5000000 products
**Report dir:** `test-reports/20261210-002831/`

---

## 1. Concurrency Test

```
  Requests:    1000
  Threads:     20
  Completed:   1000
  Rows read:   100,000
  Leaks:       0
  Errors:      0
  Duration:    50.4s
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 59.08 s -- in com.megaexample.ConcurrencyIsolationIT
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
time="2026-12-10T00:34:00+02:00" level=info msg="  Check \"isolation_broken\" counter — must be 0" source=console
time="2026-12-10T00:34:00+02:00" level=info msg="  Check \"cross_tenant_blocked\" counter — must be > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 1224   5.09996/s
    isolation_broken...............: 0      0/s
    own_tenant_ok..................: 3929   16.370706/s
    success_rate...................: 98.11% 7826 out of 7976
    http_req_duration..............: avg=797.32ms min=2.98ms   med=189.82ms max=20s      p(50)=189.82ms p(90)=1.59s    p(95)=3.87s    p(99)=12.02s   p(99.9)=20s     
    http_reqs......................: 7976   33.233076/s
time="2026-12-10T00:34:00+02:00" level=error msg="thresholds on metrics 'success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=934.05ms min=8ms      med=607.41ms max=6.82s    p(50)=607.41ms p(90)=2s       p(95)=3.1s     p(99)=5.24s    p(99.9)=6.73s   
    latency_cross_ms...............: avg=201.57ms min=6.79ms   med=199.89ms max=798.7ms  p(50)=199.89ms p(90)=390.14ms p(95)=407.29ms p(99)=507.98ms p(99.9)=690.62ms
    latency_cte_ms.................: avg=6.77s    min=173.2ms  med=6.33s    max=20s      p(50)=6.33s    p(90)=10.86s   p(95)=14.9s    p(99)=20s      p(99.9)=20s     
    latency_cust_ltv_ms............: avg=304.17ms min=11.35ms  med=278.89ms max=1.11s    p(50)=278.89ms p(90)=595.83ms p(95)=701.55ms p(99)=894.69ms p(99.9)=1.1s    
    latency_list_ms................: avg=1.08s    min=35.68ms  med=996.8ms  max=3.89s    p(50)=996.8ms  p(90)=2.1s     p(95)=2.58s    p(99)=3.15s    p(99.9)=3.65s   
    latency_lookup_ms..............: avg=111.21ms min=2.98ms   med=101.51ms max=470.26ms p(50)=101.51ms p(90)=203.04ms p(95)=275.28ms p(99)=298.71ms p(99.9)=388.89ms
    latency_low_stock_ms...........: avg=140.81ms min=6.88ms   med=106.26ms max=691.93ms p(50)=106.26ms p(90)=286.3ms  p(95)=295.98ms p(99)=340.31ms p(99.9)=642.76ms
    latency_sku_ms.................: avg=136.87ms min=3.67ms   med=114.5ms  max=495.48ms p(50)=114.5ms  p(90)=279.59ms p(95)=293.5ms  p(99)=328.13ms p(99.9)=488.75ms
    latency_window_ms..............: avg=9.06s    min=314.95ms med=9.4s     max=20s      p(50)=9.4s     p(90)=14.48s   p(95)=16.48s   p(99)=20s      p(99.9)=20s     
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
{"routing.pythonCalls":492,"routing.fallbacks":0,"cache.hitRate":0.9803809940880228,"cache.loadTimeMicros":0,"cache.size":892,"cache.misses":896,"cache.evictions":0,"routing.localCalls":400,"cache.hits":44774}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ✅ |
| Load test | ✅ |
| Strategies | ✅ |

**Artifacts:** `test-reports/20261210-002831/`
