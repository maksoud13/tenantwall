# TenantWall Test Report

**Generated:** Wed, Dec  9, 2026 10:47:40 PM
**DB:** 5000000 products
**Report dir:** `test-reports/20261209-224046/`

---

## 1. Concurrency Test

```
  Requests:    1000
  Threads:     20
  Completed:   1000
  Rows read:   100,000
  Leaks:       0
  Errors:      0
  Duration:    50.2s
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 58.87 s -- in com.megaexample.ConcurrencyIsolationIT
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
```

---

## 2. JWT E2E

```
JWT E2E: PASS=4 FAIL=2
```

---

## 3. Load Test (3m @ 30 VUs)

### Metrics
```
time="2026-12-09T22:46:07+02:00" level=info msg="  Check \"isolation_broken\" counter — must be 0" source=console
time="2026-12-09T22:46:07+02:00" level=info msg="  Check \"cross_tenant_blocked\" counter — must be > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 1351   5.629071/s
    isolation_broken...............: 0      0/s
    own_tenant_ok..................: 4603   19.17884/s
    success_rate...................: 85.79% 7841 out of 9139
    http_req_duration..............: avg=696.8ms  min=2.99ms   med=129.32ms max=20s      p(50)=129.32ms p(90)=1.49s    p(95)=2.79s    p(99)=11.44s   p(99.9)=18.38s  
    http_reqs......................: 9139   38.078519/s
time="2026-12-09T22:46:08+02:00" level=error msg="thresholds on metrics 'success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=124.5ms  min=4ms      med=109.27ms max=412.4ms  p(50)=109.27ms p(90)=206.35ms p(95)=280.72ms p(99)=310.31ms p(99.9)=404.87ms
    latency_cross_ms...............: avg=190.48ms min=5.99ms   med=199.58ms max=582.73ms p(50)=199.58ms p(90)=374.95ms p(95)=394.32ms p(99)=484.92ms p(99.9)=508.19ms
    latency_cte_ms.................: avg=6.43s    min=204.8ms  med=6.29s    max=19.8s    p(50)=6.29s    p(90)=11.45s   p(95)=12.8s    p(99)=15.77s   p(99.9)=19.18s  
    latency_cust_ltv_ms............: avg=127.42ms min=5ms      med=112.6ms  max=398.91ms p(50)=112.6ms  p(90)=211.95ms p(95)=284.2ms  p(99)=349.96ms p(99.9)=394.05ms
    latency_list_ms................: avg=1.2s     min=35.17ms  med=1.19s    max=4.5s     p(50)=1.19s    p(90)=2.19s    p(95)=2.52s    p(99)=3.28s    p(99.9)=3.85s   
    latency_lookup_ms..............: avg=102.67ms min=2.99ms   med=99.68ms  max=384.73ms p(50)=99.68ms  p(90)=197.25ms p(95)=206.57ms p(99)=291.51ms p(99.9)=313.68ms
    latency_low_stock_ms...........: avg=142.32ms min=5.22ms   med=119.27ms max=401.67ms p(50)=119.27ms p(90)=282.01ms p(95)=299.58ms p(99)=391.87ms p(99.9)=401.47ms
    latency_sku_ms.................: avg=124.45ms min=3.75ms   med=108.55ms max=401.35ms p(50)=108.55ms p(90)=206.65ms p(95)=280.98ms p(99)=301.13ms p(99.9)=396.5ms 
    latency_window_ms..............: avg=8.28s    min=293.78ms med=9.08s    max=20s      p(50)=9.08s    p(90)=13.29s   p(95)=15.78s   p(99)=20s      p(99.9)=20s     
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
{"routing.pythonCalls":496,"routing.fallbacks":0,"cache.hitRate":0.9827741133734824,"cache.loadTimeMicros":0,"cache.size":896,"cache.misses":901,"cache.evictions":0,"routing.localCalls":401,"cache.hits":51404}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ❌ |
| Load test | ✅ |
| Strategies | ❌ |

**Artifacts:** `test-reports/20261209-224046/`
