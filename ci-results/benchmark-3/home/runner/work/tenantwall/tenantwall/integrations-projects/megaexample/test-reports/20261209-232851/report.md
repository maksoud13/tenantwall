# TenantWall Test Report

**Generated:** Wed, Dec  9, 2026 11:35:49 PM
**DB:** 5000000 products
**Report dir:** `test-reports/20261209-232851/`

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
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 58.90 s -- in com.megaexample.ConcurrencyIsolationIT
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
time="2026-12-09T23:34:12+02:00" level=info msg="  Check \"isolation_broken\" counter — must be 0" source=console
time="2026-12-09T23:34:12+02:00" level=info msg="  Check \"cross_tenant_blocked\" counter — must be > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 5925   24.686982/s
    isolation_broken...............: 0      0/s
    own_tenant_ok..................: 19853  82.719099/s
    success_rate...................: 79.42% 31599 out of 39785
    http_req_duration..............: avg=158.41ms min=1.98ms  med=86.76ms  max=2.39s    p(50)=86.76ms  p(90)=367.67ms p(95)=773.12ms p(99)=1.31s    p(99.9)=1.89s   
    http_reqs......................: 39785  165.767357/s
time="2026-12-09T23:34:12+02:00" level=error msg="thresholds on metrics 'success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=75.03ms  min=3.99ms  med=78.29ms  max=283.92ms p(50)=78.29ms  p(90)=179.87ms p(95)=192.27ms p(99)=205.02ms p(99.9)=277.82ms
    latency_cross_ms...............: avg=137.79ms min=5.58ms  med=105.23ms max=493.61ms p(50)=105.23ms p(90)=295.3ms  p(95)=312.09ms p(99)=391.67ms p(99.9)=472.27ms
    latency_cte_ms.................: avg=9.5ms    min=1.99ms  med=7.72ms   max=62.13ms  p(50)=7.72ms   p(90)=18.01ms  p(95)=21.9ms   p(99)=26.44ms  p(99.9)=42.7ms  
    latency_cust_ltv_ms............: avg=76.76ms  min=4.63ms  med=79.76ms  max=285.22ms p(50)=79.76ms  p(90)=181.19ms p(95)=194.02ms p(99)=206.9ms  p(99.9)=278.6ms 
    latency_list_ms................: avg=618.84ms min=34.17ms med=515.39ms max=2.39s    p(50)=515.39ms p(90)=1.2s     p(95)=1.4s     p(99)=1.8s     p(99.9)=2.1s    
    latency_lookup_ms..............: avg=71.77ms  min=2.52ms  med=74.92ms  max=382.2ms  p(50)=74.92ms  p(90)=177.67ms p(95)=189.23ms p(99)=204.76ms p(99.9)=279.47ms
    latency_low_stock_ms...........: avg=75.29ms  min=4ms     med=79.76ms  max=302.06ms p(50)=79.76ms  p(90)=180.57ms p(95)=192.04ms p(99)=207.75ms p(99.9)=292.17ms
    latency_sku_ms.................: avg=78.84ms  min=2.99ms  med=80.32ms  max=370.9ms  p(50)=80.32ms  p(90)=183.59ms p(95)=195.36ms p(99)=271.58ms p(99.9)=297.14ms
    latency_window_ms..............: avg=9.63ms   min=1.98ms  med=7.47ms   max=38.81ms  p(50)=7.47ms   p(90)=19.99ms  p(95)=23.1ms   p(99)=28.49ms  p(99.9)=37.01ms 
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
{"routing.pythonCalls":0,"routing.fallbacks":7518,"cache.hitRate":0.9596363876164823,"cache.loadTimeMicros":0,"cache.size":400,"cache.misses":7957,"cache.evictions":0,"routing.localCalls":402,"cache.hits":189176}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ❌ |
| Load test | ✅ |
| Strategies | ❌ |

**Artifacts:** `test-reports/20261209-232851/`
