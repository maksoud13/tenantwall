# TenantWall Test Report

**Generated:** Thu, Dec 10, 2026  4:13:22 AM
**DB:** 100000 products
**Report dir:** `test-reports/20261210-040713/`

---

## 1. Concurrency Test

```
  Requests:    1000
  Threads:     20
  Completed:   1000
  Rows read:   100,000
  Leaks:       0
  Errors:      0
  Duration:    2.9s
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 12.05 s -- in com.megaexample.ConcurrencyIsolationIT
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
time="2026-12-10T04:11:47+02:00" level=info msg="  EXPECTED: isolation_broken = 0, cross_tenant_blocked > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 43785  182.433941/s
    isolation_broken...............: 10     0.041666/s
    own_tenant_ok..................: 727    3.029108/s
    success_rate...................: 50.22% 147154 out of 292993
    http_req_duration..............: avg=21.33ms min=0s     med=20.99ms max=604.19ms p(50)=20.99ms p(90)=32.99ms p(95)=38.99ms p(99)=56.19ms p(99.9)=102.29ms
    http_reqs......................: 292993 1220.780354/s
time="2026-12-10T04:11:47+02:00" level=error msg="thresholds on metrics 'isolation_broken, success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=14.31ms min=2.99ms med=12.99ms max=148.11ms p(50)=12.99ms p(90)=20ms    p(95)=24.33ms p(99)=40.18ms p(99.9)=77.82ms 
    latency_cross_ms...............: avg=25.26ms min=5.07ms med=23ms    max=286.68ms p(50)=23ms    p(90)=34.99ms p(95)=41ms    p(99)=60.29ms p(99.9)=127.46ms
    latency_cte_ms.................: avg=13.44ms min=0s     med=5ms     max=94.74ms  p(50)=5ms     p(90)=29.99ms p(95)=34.15ms p(99)=50.06ms p(99.9)=70.24ms 
    latency_cust_ltv_ms............: avg=15.35ms min=2.99ms med=13.99ms max=111.78ms p(50)=13.99ms p(90)=21.99ms p(95)=26.96ms p(99)=48.08ms p(99.9)=86.3ms  
    latency_list_ms................: avg=19.7ms  min=3.51ms med=17.99ms max=181.56ms p(50)=17.99ms p(90)=29.99ms p(95)=35ms    p(99)=52.13ms p(99.9)=84.31ms 
    latency_lookup_ms..............: avg=25.23ms min=3.99ms med=23ms    max=286.92ms p(50)=23ms    p(90)=34.99ms p(95)=41ms    p(99)=59.1ms  p(99.9)=115.75ms
    latency_low_stock_ms...........: avg=14.84ms min=3.99ms med=12.99ms max=604.19ms p(50)=12.99ms p(90)=20.99ms p(95)=25.99ms p(99)=50.22ms p(99.9)=95.07ms 
    latency_sku_ms.................: avg=13.25ms min=2.99ms med=11.99ms max=150.2ms  p(50)=11.99ms p(90)=18.34ms p(95)=22.56ms p(99)=38ms    p(99.9)=73.69ms 
    latency_window_ms..............: avg=18.65ms min=0s     med=5ms     max=106.26ms p(50)=5ms     p(90)=44ms    p(95)=51.24ms p(99)=70.31ms p(99.9)=93.63ms 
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
{"routing.pythonCalls":503,"routing.fallbacks":0,"cache.hitRate":0.9994566422045829,"cache.loadTimeMicros":0,"cache.size":900,"cache.misses":907,"cache.evictions":0,"routing.localCalls":400,"cache.hits":1668343}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ✅ |
| Load test | ⚠️ |
| Strategies | ✅ |

**Artifacts:** `test-reports/20261210-040713/`
