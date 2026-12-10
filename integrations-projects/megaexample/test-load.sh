#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# test-load.sh — k6 load test (baseline + intercepted)
# ═══════════════════════════════════════════════════════════════
set -o pipefail
export MSYS_NO_PATHCONV=1

cd "$(dirname "$0")"

# ── Resolve SLF4J jars for -Xbootclasspath/a ──
resolve_bootcp() {
    local api lc lk
    api=$(find "$HOME/.m2/repository/org/slf4j/slf4j-api" -name "slf4j-api-*.jar" ! -name "*sources*" 2>/dev/null | sort -V | tail -1)
    lc=$(find "$HOME/.m2/repository/ch/qos/logback/logback-classic" -name "logback-classic-*.jar" ! -name "*sources*" 2>/dev/null | sort -V | tail -1)
    lk=$(find "$HOME/.m2/repository/ch/qos/logback/logback-core" -name "logback-core-*.jar" ! -name "*sources*" 2>/dev/null | sort -V | tail -1)
    [ -z "$api" ] && { echo "ERROR: slf4j-api jar missing" >&2; return 1; }
    local p; p="$(cygpath -w "$api")"
    [ -n "$lc" ] && p="${p};$(cygpath -w "$lc")"
    [ -n "$lk" ] && p="${p};$(cygpath -w "$lk")"
    echo "$p"
}
BOOTCP="$(resolve_bootcp)" || exit 1

WIN_HOME="$(cygpath -w "$HOME" 2>/dev/null || echo "$HOME")"
AGENT_JAR="${WIN_HOME}/.m2/repository/io/github/maksoud13/agent-module/1.2.2/agent-module-1.2.2.jar"
APP_JAR="target/megaexample.jar"
APP_WIN="$(cygpath -w "$(pwd)/$APP_JAR")"
CONFIG_WIN="$(cygpath -w "$(pwd)/tenantwall.properties")"
JS_SCRIPT="loadtest/loadtest.js"

STAGE_DURATION="${STAGE_DURATION:-3m}"
VUS="${VUS:-30}"
WARMUP_DURATION="${WARMUP_DURATION:-30s}"
BASE_URL="http://localhost:8080"

# ── Single source of truth for data layout ──
# MUST match the seed: 20 tenants × 5,000 products = 100,000 rows
# TENANT_001 = IDs 1..5000, TENANT_002 = 5001..10000, ...
NUM_TENANTS=20
PRODUCTS_PER_TENANT=5000

# IDs from DB (TENANT_001 / TENANT_002)
ID_T1_OWN=1
ID_T2_OWN=5001

SKIP_BASELINE=0
SKIP_INTERCEPTED=0
for arg in "$@"; do
    case "$arg" in
        --skip-baseline)    SKIP_BASELINE=1 ;;
        --skip-intercepted) SKIP_INTERCEPTED=1 ;;
    esac
done

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; NC='\033[0m'; BOLD='\033[1m'

step() { echo -e "\n${CYAN}>> $*${NC}"; }
ok()   { echo -e "${GREEN}OK  $*${NC}"; }
err()  { echo -e "${RED}ERR $*${NC}"; }
warn() { echo -e "${YELLOW}WARN $*${NC}"; }

cleanup_port() {
    local pid=$(netstat -ano 2>/dev/null | grep ":8080" | grep LISTENING | awk '{print $5}' | head -1)
    if [ -n "$pid" ]; then
        warn "Killing PID on port 8080: $pid"
        taskkill //F //PID "$pid" 2>/dev/null || true
        sleep 2
    fi
}

start_app() {
    local mode="$1" log="$2"
    if [ "$mode" = "intercepted" ]; then
        java -javaagent:"${AGENT_JAR}" \
             -Xbootclasspath/a:"${BOOTCP}" \
             -Dtenantwall.config="${CONFIG_WIN}" \
             -Dfile.encoding=UTF-8 \
             -Xms2g -Xmx5g \
             -jar "$APP_WIN" > "$log" 2>&1 &
    else
        java -Xms2g -Xmx5g -jar "$APP_WIN" > "$log" 2>&1 &
    fi
    echo $!
}

wait_for_app() {
    local i
    for i in $(seq 1 60); do
        if curl -s --max-time 2 "$BASE_URL/actuator/health" 2>/dev/null | grep -q "UP"; then
            return 0
        fi
        sleep 1
    done
    return 1
}

stop_app() {
    local pid="$1"
    [ -n "$pid" ] || return 0
    kill "$pid" 2>/dev/null || true
    sleep 4
    kill -9 "$pid" 2>/dev/null || true
}

smoke_endpoints() {
    local tenant="TENANT_001"
    local endpoints=(
        "/api/products/$ID_T1_OWN|200|oltp_lookup"
        "/api/products?page=0&size=20|200|oltp_list"
        "/api/products/by-sku/P-TENANT_001-000000|200|oltp_sku"
        "/api/products/reports/stock-value|200|olap_cte"
        "/api/products/reports/top-categories|200|olap_window"
        "/api/reports/category-revenue|200|olap_cat_revenue"
        "/api/reports/customer-ltv|200|olap_cust_ltv"
        "/api/reports/low-stock|200|olap_low_stock"
    )
    local pass=0 fail=0
    for entry in "${endpoints[@]}"; do
        IFS='|' read -r path expected name <<< "$entry"
        local actual
        actual=$(curl -s -o /dev/null -w "%{http_code}" --max-time 20 \
                 -H "X-Tenant-Id: $tenant" "${BASE_URL}${path}")
        if [ "$actual" = "$expected" ]; then
            echo "    [OK] $name → $actual"
            pass=$((pass+1))
        else
            echo "    [X] $name → $actual (expected $expected)"
            fail=$((fail+1))
        fi
    done
    echo "  Endpoints: $pass passed, $fail failed"
    [ "$fail" -eq 0 ] && return 0 || return 1
}

verify_isolation() {
    local mode="$1"
    local t1="TENANT_001"
    local status
    status=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 \
             -H "X-Tenant-Id: $t1" "${BASE_URL}/api/products/${ID_T2_OWN}")

    if [ "$mode" = "baseline" ]; then
        if [ "$status" = "200" ]; then
            echo "    [OK] Baseline leak confirmed: HTTP 200 (expected without agent)"
            return 0
        else
            echo "    [X] Baseline unexpected: $status (expected 200 — no agent)"
            return 1
        fi
    else
        if [ "$status" = "403" ] || [ "$status" = "404" ]; then
            echo "    [OK] Intercepted isolated: $status"
            return 0
        elif [ "$status" = "200" ]; then
            echo "    [X] AGENT LEAK: HTTP 200 — real bug, isolation not working"
            return 1
        else
            echo "    ? Unexpected status: $status"
            return 1
        fi
    fi
}

# ── k6 wrapper — passes ALL config to JS, overriding JS defaults ──
run_k6() {
    local mode="$1"; shift
    k6 run \
        -e BASE_URL="$BASE_URL" \
        -e MODE="$mode" \
        -e NUM_TENANTS="$NUM_TENANTS" \
        -e PRODUCTS_PER_TENANT="$PRODUCTS_PER_TENANT" \
        -e STAGE_DURATION="$STAGE_DURATION" \
        -e VUS="$VUS" \
        "$@" \
        "$JS_SCRIPT"
}

run_test() {
    local mode="$1"
    local outdir="results/$mode"
    mkdir -p "$outdir"

    echo ""
    echo "==========================================================="
    echo -e "  ${BOLD}TEST: $mode${NC}"
    echo "==========================================================="

    cleanup_port
    step "Starting app ($mode)"
    local log="$outdir/app.log"
    local pid
    pid=$(start_app "$mode" "$log")
    echo "  PID: $pid  Log: $log"

    if ! wait_for_app; then
        err "App failed to start"
        tail -30 "$log"
        stop_app "$pid"
        return 1
    fi
    ok "App is up"

    if [ "$mode" = "intercepted" ]; then
        curl -s -X POST "$BASE_URL/api/admin/reset-stats" > /dev/null
    fi

    step "Smoke-check endpoints"
    if ! smoke_endpoints; then
        err "One or more endpoints failed"
        stop_app "$pid"
        return 1
    fi
    ok "All endpoints reachable"

    step "Cross-tenant isolation"
    if ! verify_isolation "$mode"; then
        err "ISOLATION BROKEN — aborting"
        stop_app "$pid"
        return 1
    fi
    ok "Isolation verified"

    step "Warmup ($WARMUP_DURATION)"
    run_k6 "$mode" --quiet --vus 10 --duration "$WARMUP_DURATION" 2>&1 | tail -3 || true
    ok "Warmup done"

    if [ "$mode" = "intercepted" ]; then
        curl -s -X POST "$BASE_URL/api/admin/reset-counters" > /dev/null 2>&1 \
            || curl -s -X POST "$BASE_URL/api/admin/reset-stats" > /dev/null
        echo "  Counters reset"
    fi

    step "Load test ($STAGE_DURATION @ $VUS VUs)"
    run_k6 "$mode" \
        --out json="$outdir/k6-raw.json" \
        --summary-export "$outdir/k6-summary.json" \
        2>&1 | tee "$outdir/k6-output.txt"

    if [ "$mode" = "intercepted" ]; then
        curl -s "$BASE_URL/api/admin/stats" > "$outdir/tenantwall-stats.json"
    fi
    curl -s "$BASE_URL/actuator/prometheus" > "$outdir/prometheus.txt" 2>/dev/null || true

    step "Stopping app"
    stop_app "$pid"
    ok "$mode complete"
}

# ─── Pre-flight ───
echo ""
echo "==========================================================="
echo -e "${BOLD}  Megaexample Load Test Suite${NC}"
echo "==========================================================="
echo "  Stage: $STAGE_DURATION | VUs: $VUS | Warmup: $WARMUP_DURATION"
echo "  Data:  $NUM_TENANTS tenants × $PRODUCTS_PER_TENANT products = $((NUM_TENANTS * PRODUCTS_PER_TENANT)) rows"
echo ""

step "Pre-flight"
echo "  AGENT_JAR: $AGENT_JAR"
[ -f "$AGENT_JAR" ] || { err "Agent JAR not found"; exit 1; }
[ -f "$APP_JAR" ]   || { err "App JAR not found"; exit 1; }
[ -f "$JS_SCRIPT" ] || { err "loadtest/loadtest.js missing"; exit 1; }
command -v k6 >/dev/null || { err "k6 not installed"; exit 1; }
docker ps --format '{{.Names}}' 2>/dev/null | grep -q "mega-mysql" || { err "MySQL down"; exit 1; }
ok "All prerequisites met"

rm -rf results/baseline/* results/intercepted/* 2>/dev/null || true

if [ "$SKIP_BASELINE" = "0" ]; then
    run_test "baseline" || exit 1
fi
if [ "$SKIP_INTERCEPTED" = "0" ]; then
    run_test "intercepted" || exit 1
fi

echo ""
echo "==========================================================="
echo -e "${BOLD}  RESULTS${NC}"
echo "==========================================================="

for mode in baseline intercepted; do
    if [ -f results/$mode/k6-output.txt ]; then
        echo -e "  ${BOLD}$mode:${NC}"
        grep -E "isolation_broken|cross_tenant_blocked|own_tenant_ok|success_rate" \
            results/$mode/k6-output.txt | grep -v threshold | sed 's/^/    /' | head -8
        echo ""
    fi
done

if [ -f results/intercepted/tenantwall-stats.json ]; then
    echo -e "  ${BOLD}TenantWall agent:${NC}"
    python3 -c "
import json
try:
    d = json.load(open('results/intercepted/tenantwall-stats.json'))
    print(f'    Cache hit rate: {d.get(\"cache.hitRate\", 0) * 100:.1f}%')
    print(f'    Python calls:   {d.get(\"routing.pythonCalls\", 0):,}')
    print(f'    Local calls:    {d.get(\"routing.localCalls\", 0):,}')
    print(f'    Fallbacks:      {d.get(\"routing.fallbacks\", 0):,}')
except Exception as e:
    print(f'    Error: {e}')
" 2>/dev/null
    echo ""
fi

ok "Done"