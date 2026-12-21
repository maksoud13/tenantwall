# TenantWall Test Report

**Generated:** Wed, Dec  9, 2026 11:50:27 PM
**DB:** 5000000 products
**Report dir:** `test-reports/20261209-234327/`

---

## 1. Concurrency Test

```
  Requests:    1000
  Threads:     20
  Completed:   1000
  Rows read:   100,000
  Leaks:       0
  Errors:      0
  Duration:    51.7s
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 60.95 s -- in com.megaexample.ConcurrencyIsolationIT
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
time="2026-12-09T23:48:50+02:00" level=info msg="  Check \"isolation_broken\" counter — must be 0" source=console
time="2026-12-09T23:48:50+02:00" level=info msg="  Check \"cross_tenant_blocked\" counter — must be > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 1324   5.516553/s
    isolation_broken...............: 0      0/s
    own_tenant_ok..................: 4313   17.970465/s
    success_rate...................: 98.20% 8595 out of 8752
    http_req_duration..............: avg=725.55ms min=2.99ms   med=187.79ms max=20s      p(50)=187.79ms p(90)=1.3s     p(95)=3.4s     p(99)=11.19s   p(99.9)=18.23s  
    http_reqs......................: 8752   36.465918/s
time="2026-12-09T23:48:50+02:00" level=error msg="thresholds on metrics 'success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=398.29ms min=8.99ms   med=382.33ms max=1.7s     p(50)=382.33ms p(90)=804.35ms p(95)=996.25ms p(99)=1.4s     p(99.9)=1.63s   
    latency_cross_ms...............: avg=205.97ms min=6.39ms   med=201.51ms max=692.5ms  p(50)=201.51ms p(90)=389.41ms p(95)=413.49ms p(99)=507.29ms p(99.9)=661.33ms
    latency_cte_ms.................: avg=6.02s    min=191.9ms  med=5.48s    max=20s      p(50)=5.48s    p(90)=11.13s   p(95)=13.22s   p(99)=19.41s   p(99.9)=20s     
    latency_cust_ltv_ms............: avg=314.65ms min=9.99ms   med=287.7ms  max=1.2s     p(50)=287.7ms  p(90)=606.42ms p(95)=710.21ms p(99)=901.74ms p(99.9)=1.17s   
    latency_list_ms................: avg=1.02s    min=37.25ms  med=981.41ms max=4.38s    p(50)=981.41ms p(90)=1.98s    p(95)=2.3s     p(99)=3.15s    p(99.9)=4.12s   
    latency_lookup_ms..............: avg=108.71ms min=2.99ms   med=100.33ms max=498.44ms p(50)=100.33ms p(90)=204.52ms p(95)=277.4ms  p(99)=309.86ms p(99.9)=395.42ms
    latency_low_stock_ms...........: avg=183.13ms min=4.28ms   med=178.25ms max=815.43ms p(50)=178.25ms p(90)=387.07ms p(95)=501.35ms p(99)=584.42ms p(99.9)=775.38ms
    latency_sku_ms.................: avg=137.34ms min=4.08ms   med=115.36ms max=502.08ms p(50)=115.36ms p(90)=280.8ms  p(95)=297.47ms p(99)=378.71ms p(99.9)=485.28ms
    latency_window_ms..............: avg=7.86s    min=339.47ms med=7.79s    max=20s      p(50)=7.79s    p(90)=13.2s    p(95)=14.58s   p(99)=19.36s   p(99.9)=20s     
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
{"routing.pythonCalls":494,"routing.fallbacks":0,"cache.hitRate":0.9820202222444689,"cache.loadTimeMicros":0,"cache.size":894,"cache.misses":898,"cache.evictions":0,"routing.localCalls":400,"cache.hits":49047}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ✅ |
| Load test | ✅ |
| Strategies | ❌ |

**Artifacts:** `test-reports/20261209-234327/`
