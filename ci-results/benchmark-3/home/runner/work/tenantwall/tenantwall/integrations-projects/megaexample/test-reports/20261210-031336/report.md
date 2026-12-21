# TenantWall Test Report

**Generated:** Thu, Dec 10, 2026  3:19:38 AM
**DB:** 5000000 products
**Report dir:** `test-reports/20261210-031336/`

---

## 1. Concurrency Test

```
[INFO] Tests run: 0, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD FAILURE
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
time="2026-12-10T03:18:02+02:00" level=info msg="  EXPECTED: isolation_broken = 0, cross_tenant_blocked > 0" source=console
    cross_tenant_blocked
    isolation_broken
    success_rate
    cross_tenant_blocked...........: 1452   6.04992/s
    isolation_broken...............: 0      0/s
    own_tenant_ok..................: 4695   19.562241/s
    success_rate...................: 98.34% 9309 out of 9466
    http_req_duration..............: avg=671.05ms min=2.62ms   med=177.2ms  max=20s      p(50)=177.2ms  p(90)=1.29s    p(95)=2.61s    p(99)=10.88s   p(99.9)=16.9s   
    http_reqs......................: 9466   39.441144/s
```

### Latency by Endpoint
```
    latency_cat_revenue_ms.........: avg=496.21ms min=8.42ms   med=316.68ms max=7.1s     p(50)=316.68ms p(90)=890.73ms p(95)=1.17s    p(99)=5.42s    p(99.9)=7.03s   
    latency_cross_ms...............: avg=183.47ms min=5.57ms   med=193.81ms max=613.33ms p(50)=193.81ms p(90)=317.05ms p(95)=387.59ms p(99)=413.03ms p(99.9)=557.45ms
    latency_cte_ms.................: avg=5.38s    min=180.11ms med=5.28s    max=17.46s   p(50)=5.28s    p(90)=9.98s    p(95)=11.62s   p(99)=14.27s   p(99.9)=16.94s  
    latency_cust_ltv_ms............: avg=267.17ms min=9ms      med=209.23ms max=988.67ms p(50)=209.23ms p(90)=511.77ms p(95)=604.64ms p(99)=801.72ms p(99.9)=962.96ms
    latency_list_ms................: avg=1.04s    min=36.22ms  med=926.91ms max=3.9s     p(50)=926.91ms p(90)=2s       p(95)=2.41s    p(99)=3.08s    p(99.9)=3.82s   
    latency_lookup_ms..............: avg=99.08ms  min=2.62ms   med=97.95ms  max=479.71ms p(50)=97.95ms  p(90)=196.94ms p(95)=204.93ms p(99)=290.07ms p(99.9)=382.53ms
    latency_low_stock_ms...........: avg=139.73ms min=4ms      med=116.45ms max=592.07ms p(50)=116.45ms p(90)=280.27ms p(95)=290.94ms p(99)=328.89ms p(99.9)=554.7ms 
    latency_sku_ms.................: avg=122.83ms min=2.99ms   med=106.46ms max=387.25ms p(50)=106.46ms p(90)=212.69ms p(95)=282.7ms  p(99)=303.58ms p(99.9)=384.45ms
    latency_window_ms..............: avg=8.35s    min=338.42ms med=8.61s    max=20s      p(50)=8.61s    p(90)=14.13s   p(95)=16.19s   p(99)=19.72s   p(99.9)=20s     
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
{"routing.pythonCalls":494,"routing.fallbacks":0,"cache.hitRate":0.9833964354972758,"cache.loadTimeMicros":0,"cache.size":894,"cache.misses":899,"cache.evictions":0,"routing.localCalls":401,"cache.hits":53246}
```

---

## Verdict

| Test | Status |
|------|:------:|
| Concurrency | ❌ |
| JWT E2E | ✅ |
| Load test | ✅ |
| Strategies | ✅ |

**Artifacts:** `test-reports/20261210-031336/`
