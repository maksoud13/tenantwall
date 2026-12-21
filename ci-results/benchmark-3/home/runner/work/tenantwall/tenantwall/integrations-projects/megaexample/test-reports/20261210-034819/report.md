# TenantWall Test Report

**Generated:** Thu, Dec 10, 2026  3:54:27 AM
**DB:** 100000 products
**Report dir:** `test-reports/20261210-034819/`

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
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0, Time elapsed: 11.46 s -- in com.megaexample.ConcurrencyIsolationIT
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
time="2026-12-10T03:52:52+02:00" level=info msg="  EXPECTED: isolation_broken = 0, cross_tenant_blocked > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 44079  183.658767/s
    isolation_broken...............: 0      0/s
    own_tenant_ok..................: 612    2.549948/s
    success_rate...................: 50.26% 147183 out of 292793
    http_req_duration..............: avg=21.34ms min=510.29µs med=20.99ms max=338.57ms p(50)=20.99ms p(90)=32.97ms p(95)=38.51ms p(99)=55.99ms p(99.9)=95.92ms 
    http_reqs......................: 292793 1219.946036/s
time="2026-12-10T03:52:52+02:00" level=error msg="thresholds on metrics 'success_rate' have been crossed"
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=14.3ms  min=2.2ms    med=13ms    max=113.68ms p(50)=13ms    p(90)=20ms    p(95)=24.67ms p(99)=40.18ms p(99.9)=65.86ms 
    latency_cross_ms...............: avg=25.22ms min=5.2ms    med=23.99ms max=239.44ms p(50)=23.99ms p(90)=34ms    p(95)=40.14ms p(99)=58.62ms p(99.9)=105.03ms
    latency_cte_ms.................: avg=13.14ms min=510.29µs med=5ms     max=125ms    p(50)=5ms     p(90)=29.99ms p(95)=34.99ms p(99)=49.95ms p(99.9)=71.35ms 
    latency_cust_ltv_ms............: avg=15.57ms min=3.13ms   med=13.99ms max=338.57ms p(50)=13.99ms p(90)=21.91ms p(95)=26.28ms p(99)=47.06ms p(99.9)=100.92ms
    latency_list_ms................: avg=19.65ms min=3.14ms   med=17.99ms max=154.66ms p(50)=17.99ms p(90)=29.99ms p(95)=34.99ms p(99)=50.88ms p(99.9)=84.23ms 
    latency_lookup_ms..............: avg=25.25ms min=5.21ms   med=23.99ms max=241.44ms p(50)=23.99ms p(90)=34.57ms p(95)=40.88ms p(99)=58.42ms p(99.9)=106.91ms
    latency_low_stock_ms...........: avg=14.91ms min=3.13ms   med=13ms    max=143.66ms p(50)=13ms    p(90)=20.99ms p(95)=26ms    p(99)=50.18ms p(99.9)=95.52ms 
    latency_sku_ms.................: avg=13.26ms min=2.99ms   med=12ms    max=159.9ms  p(50)=12ms    p(90)=18ms    p(95)=22ms    p(99)=37.55ms p(99.9)=66.99ms 
    latency_window_ms..............: avg=18.98ms min=669.6µs  med=5ms     max=125ms    p(50)=5ms     p(90)=45ms    p(95)=52ms    p(99)=69.32ms p(99.9)=91.68ms 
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
{"routing.pythonCalls":504,"routing.fallbacks":0,"cache.hitRate":0.9994539760552617,"cache.loadTimeMicros":0,"cache.size":900,"cache.misses":911,"cache.evictions":0,"routing.localCalls":403,"cache.hits":1667514}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ✅ |
| JWT E2E | ❌ |
| Load test | ✅ |
| Strategies | ❌ |

**Artifacts:** `test-reports/20261210-034819/`
