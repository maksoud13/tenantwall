# TenantWall Test Report

**Generated:** Thu, Dec 10, 2026  3:05:36 AM
**DB:** 5000000 products
**Report dir:** `test-reports/20261210-025824/`

---

## 1. Concurrency Test

```
  Requests:    1000
  Threads:     20
  Completed:   1000
  Rows read:   100,000
  Leaks:       0
  Errors:      0
  Duration:    51.3s
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 60.82 s -- in com.megaexample.ConcurrencyIsolationIT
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
time="2026-12-10T03:04:02+02:00" level=info msg="  EXPECTED: isolation_broken = 0, cross_tenant_blocked > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 1252   5.213498/s
    isolation_broken...............: 0      0/s
    own_tenant_ok..................: 4270   17.780859/s
    success_rate...................: 98.54% 8310 out of 8433
    http_req_duration..............: avg=756.01ms min=2.98ms  med=173.73ms max=19.9s    p(50)=173.73ms p(90)=1.47s    p(95)=3.19s    p(99)=12.31s   p(99.9)=18.7s   
    http_reqs......................: 8433   35.116155/s
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=404.61ms min=8.05ms  med=378.99ms max=1.5s     p(50)=378.99ms p(90)=831.08ms p(95)=993.21ms p(99)=1.38s    p(99.9)=1.49s   
    latency_cross_ms...............: avg=182.56ms min=5.83ms  med=196.6ms  max=527.77ms p(50)=196.6ms  p(90)=314.36ms p(95)=384.62ms p(99)=474.31ms p(99.9)=500.94ms
    latency_cte_ms.................: avg=6.1s     min=136.6ms med=5.9s     max=16.61s   p(50)=5.9s     p(90)=11.01s   p(95)=12.35s   p(99)=15.58s   p(99.9)=16.5s   
    latency_cust_ltv_ms............: avg=306.24ms min=8.99ms  med=282.07ms max=1.29s    p(50)=282.07ms p(90)=601.89ms p(95)=810.55ms p(99)=992.77ms p(99.9)=1.25s   
    latency_list_ms................: avg=1.17s    min=35.12ms med=1.18s    max=4.28s    p(50)=1.18s    p(90)=2.28s    p(95)=2.54s    p(99)=3.29s    p(99.9)=3.86s   
    latency_lookup_ms..............: avg=96.21ms  min=2.98ms  med=98.3ms   max=402.13ms p(50)=98.3ms   p(90)=195.79ms p(95)=202.58ms p(99)=285.59ms p(99.9)=310.66ms
    latency_low_stock_ms...........: avg=145.86ms min=3ms     med=116.19ms max=496.2ms  p(50)=116.19ms p(90)=292.65ms p(95)=379.65ms p(99)=484.65ms p(99.9)=495.19ms
    latency_sku_ms.................: avg=116.41ms min=2.99ms  med=104.49ms max=488.72ms p(50)=104.49ms p(90)=203.13ms p(95)=220.43ms p(99)=295.15ms p(99.9)=393.2ms 
    latency_window_ms..............: avg=9.41s    min=271.1ms med=10.43s   max=19.9s    p(50)=10.43s   p(90)=15.56s   p(95)=17.37s   p(99)=19.25s   p(99.9)=19.82s  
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
{"routing.pythonCalls":496,"routing.fallbacks":0,"cache.hitRate":0.9813025864755376,"cache.loadTimeMicros":0,"cache.size":896,"cache.misses":900,"cache.evictions":0,"routing.localCalls":400,"cache.hits":47235}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ✅ |
| Load test | ✅ |
| Strategies | ✅ |

**Artifacts:** `test-reports/20261210-025824/`
