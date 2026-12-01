```bash
#!/bin/bash
# ─────────────────────────────────────────────────────────────
#  TenantWall — PostgreSQL Integration Test Suite
#  Usage: ./test-postgresql-integration.sh
# ─────────────────────────────────────────────────────────────

set -o pipefail

BASE_URL="${BASE_URL:-http://localhost:8081}"
PG_CONTAINER="${PG_CONTAINER:-store-postgres}"
PG_USER="${PG_USER:-postgres}"
PG_PASS="${PG_PASS:-postgres}"
PG_DB="${PG_DB:-store_demo}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

PASS=0
FAIL=0

title() { echo; printf "${BOLD}${CYAN}═══ %s ═══${NC}\n" "$*"; echo; }

assert_eq() {
    local actual="$1" expected="$2" name="$3"
    if [ "$actual" = "$expected" ]; then
        printf "${GREEN}[OK] PASS${NC}  %s (expected: %s, got: %s)\n" "$name" "$expected" "$actual"
        PASS=$((PASS + 1))
    else
        printf "${RED}[ERROR] FAIL${NC}  %s (expected: %s, got: %s)\n" "$name" "$expected" "$actual"
        FAIL=$((FAIL + 1))
    fi
}

assert_in() {
    local haystack="$1" needle="$2" name="$3"
    if [[ "$haystack" == *"$needle"* ]]; then
        printf "${GREEN}[OK] PASS${NC}  %s (contains: %s)\n" "$name" "$needle"
        PASS=$((PASS + 1))
    else
        printf "${RED}[ERROR] FAIL${NC}  %s (missing: %s)\n" "$name" "$needle"
        FAIL=$((FAIL + 1))
    fi
}

assert_not_in() {
    local haystack="$1" needle="$2" name="$3"
    if [[ "$haystack" != *"$needle"* ]]; then
        printf "${GREEN}[OK] PASS${NC}  %s (correctly absent: %s)\n" "$name" "$needle"
        PASS=$((PASS + 1))
    else
        printf "${RED}[ERROR] FAIL${NC}  %s (leaked: %s)\n" "$name" "$needle"
        FAIL=$((FAIL + 1))
    fi
}

# ─── Test 1: Basic isolation ───
title "Test 1 — Basic Isolation"

ALPHA=$(curl -s -H "X-Tenant-Id: SHOP_ALPHA" "$BASE_URL/api/products")
BETA=$(curl -s -H "X-Tenant-Id: SHOP_BETA" "$BASE_URL/api/products")

assert_in "$ALPHA" "Laptop" "SHOP_ALPHA sees Laptop"
assert_in "$ALPHA" "Mouse" "SHOP_ALPHA sees Mouse"
assert_not_in "$ALPHA" "Chair" "SHOP_ALPHA does NOT see Chair (BETA)"

assert_in "$BETA" "Chair" "SHOP_BETA sees Chair"
assert_in "$BETA" "Lego Set" "SHOP_BETA sees Lego Set"
assert_not_in "$BETA" "Laptop" "SHOP_BETA does NOT see Laptop (ALPHA)"

# ─── Test 2: JOIN isolation ───
title "Test 2 — JOIN Isolation"

ALPHA_CATS=$(curl -s -H "X-Tenant-Id: SHOP_ALPHA" "$BASE_URL/api/categories")
assert_in "$ALPHA_CATS" "Electronics" "ALPHA sees its category"
assert_not_in "$ALPHA_CATS" "Furniture" "ALPHA doesn't see BETA's category"

# ─── Test 3: Subquery isolation ───
title "Test 3 — Subquery Isolation"

ALPHA_EXP=$(curl -s -H "X-Tenant-Id: SHOP_ALPHA" "$BASE_URL/api/products/expensive?minPrice=100")
assert_in "$ALPHA_EXP" "Laptop" "ALPHA sees its expensive product"
assert_not_in "$ALPHA_EXP" "Chair" "ALPHA doesn't see BETA's expensive product"

# ─── Summary ───
echo
echo "════════════════════════════════════"
echo "Total: $((PASS + FAIL))  |  PASS: $PASS  |  FAIL: $FAIL"
echo "════════════════════════════════════"

[ $FAIL -eq 0 ] && exit 0 || exit 1