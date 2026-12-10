#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# apply-datasize.sh — sync data-size constants across all files
#
# Run AFTER you've decided your seed size. This updates:
#   - src/main/java/com/megaexample/seed/DataSeeder.java
#   - benchmark/loadtest/loadtest.js
#   - benchmark/test-jwt-e2e.sh
#   - benchmark/test-strategies.sh
#   - benchmark/test-load.sh
#   - src/test/java/com/megaexample/ConcurrencyIsolationIT.java
#
# Keeps everything in sync so you get real leaks (not false positives
# from mismatched tenant-math) and clean test assertions.
#
# Usage:
#   ./benchmark/apply-datasize.sh 20 5000                       # Default
#   ./benchmark/apply-datasize.sh 5 1000                        # Smoke
#   ./benchmark/apply-datasize.sh 50 20000                      # Medium
#   ./benchmark/apply-datasize.sh 50 100000 500 500             # Large (with customers/orders)
#   ./benchmark/apply-datasize.sh 20 5000 --dry-run             # Preview
#   ./benchmark/apply-datasize.sh --check                       # Report current values
#   ./benchmark/apply-datasize.sh --help
# ═══════════════════════════════════════════════════════════════

set -e

# ── Colors ──
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; NC='\033[0m'; BOLD='\033[1m'

step() { echo -e "\n${CYAN}>> $*${NC}"; }
ok()   { echo -e "${GREEN}OK  $*${NC}"; }
err()  { echo -e "${RED}ERR $*${NC}"; }
warn() { echo -e "${YELLOW}WARN $*${NC}"; }

# ── Locate repo root ──
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# ── File paths ──
DATA_SEEDER="$REPO_ROOT/src/main/java/com/megaexample/seed/DataSeeder.java"
LOADTEST_JS="$SCRIPT_DIR/loadtest/loadtest.js"
TEST_JWT="$SCRIPT_DIR/test-jwt-e2e.sh"
TEST_STRAT="$SCRIPT_DIR/test-strategies.sh"
TEST_LOAD="$SCRIPT_DIR/test-load.sh"
CONCURRENCY_IT="$REPO_ROOT/src/test/java/com/megaexample/ConcurrencyIsolationIT.java"

# ── Usage ──
usage() {
    cat <<EOF
Usage: $0 <TENANTS> <PRODUCTS_PER_TENANT> [CUSTOMERS_PER_TENANT] [ORDERS_PER_TENANT] [flags]

Required:
  TENANTS                 Number of tenants (e.g. 20)
  PRODUCTS_PER_TENANT     Products per tenant (e.g. 5000)

Optional:
  CUSTOMERS_PER_TENANT    Customers per tenant (default: 50)
  ORDERS_PER_TENANT       Orders per tenant (default: 50)

Flags:
  --dry-run               Show what would change, don't write
  --check                 Report current values across all files, exit
  --help                  This message

Examples:
  $0 20 5000                          # Default preset
  $0 5 1000                           # Smoke preset
  $0 50 20000                         # Medium preset
  $0 50 100000 500 500                # Large preset
  $0 20 5000 --dry-run                # Preview without writing
EOF
}

# ── Validate integer ──
is_positive_int() {
    [[ "$1" =~ ^[1-9][0-9]*$ ]]
}

# ── --check mode: report current values ──
do_check() {
    step "Current data-size constants across all files"

    if [ -f "$DATA_SEEDER" ]; then
        echo -e "  ${BOLD}DataSeeder.java${NC}"
        grep -E "private static final (int|long) (TENANTS|PRODUCTS_PER_TENANT|VARIANTS_PER_TENANT|CUSTOMERS_PER_TENANT|ORDERS_PER_TENANT)" \
            "$DATA_SEEDER" | sed 's/^/    /'
    else
        warn "DataSeeder.java not found at $DATA_SEEDER"
    fi

    if [ -f "$LOADTEST_JS" ]; then
        echo -e "  ${BOLD}loadtest.js${NC}"
        grep -E "^const (NUM_TENANTS|PRODUCTS_PER_TENANT|ID_BASE)" \
            "$LOADTEST_JS" | sed 's/^/    /'
    else
        warn "loadtest.js not found at $LOADTEST_JS"
    fi

    for f in "$TEST_JWT" "$TEST_STRAT" "$TEST_LOAD"; do
        if [ -f "$f" ]; then
            echo -e "  ${BOLD}$(basename "$f")${NC}"
            grep -E "^(ID_T1_OWN|ID_T2_OWN)=" "$f" | sed 's/^/    /'
        fi
    done

    if [ -f "$CONCURRENCY_IT" ]; then
        echo -e "  ${BOLD}ConcurrencyIsolationIT.java${NC}"
        grep -E "private static final (int|long) (TENANTS|PRODUCTS_PER_TENANT|ID_BASE)" \
            "$CONCURRENCY_IT" | sed 's/^/    /'
    fi

    echo ""
}

# ── Apply a sed edit + show diff ──
# Usage: apply_edit <file> <sed_expr> <label>
apply_edit() {
    local file="$1" expr="$2" label="$3"
    if [ ! -f "$file" ]; then
        warn "skip: $file not found"
        return
    fi
    local before
    before=$(grep -E "$label" "$file" 2>/dev/null | head -1 || echo "(not found)")

    if [ "$DRY_RUN" = "1" ]; then
        echo "    $file"
        echo "      before: $before"
        echo "      (dry-run — no write)"
        return
    fi

    sed -i.bak "$expr" "$file" && rm -f "$file.bak"
    local after
    after=$(grep -E "$label" "$file" 2>/dev/null | head -1 || echo "(not found)")
    echo "    $file"
    echo "      before: $before"
    echo "      after:  $after"
}

# ═══════════════════════════════════════════════════════════════
#  Parse args
# ═══════════════════════════════════════════════════════════════
if [ "$#" -eq 0 ]; then
    usage
    exit 1
fi

DRY_RUN=0
POSITIONAL=()
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --check)   do_check; exit 0 ;;
        --help|-h) usage; exit 0 ;;
        --*) err "Unknown flag: $arg"; usage; exit 1 ;;
        *) POSITIONAL+=("$arg") ;;
    esac
done

if [ "${#POSITIONAL[@]}" -lt 2 ]; then
    err "Need at least 2 args: TENANTS and PRODUCTS_PER_TENANT"
    usage
    exit 1
fi

TENANTS="${POSITIONAL[0]}"
PRODUCTS_PER_TENANT="${POSITIONAL[1]}"
CUSTOMERS_PER_TENANT="${POSITIONAL[2]:-50}"
ORDERS_PER_TENANT="${POSITIONAL[3]:-50}"

# ── Validate ──
is_positive_int "$TENANTS" || { err "TENANTS must be a positive integer, got: $TENANTS"; exit 1; }
is_positive_int "$PRODUCTS_PER_TENANT" || { err "PRODUCTS_PER_TENANT must be a positive integer, got: $PRODUCTS_PER_TENANT"; exit 1; }
is_positive_int "$CUSTOMERS_PER_TENANT" || { err "CUSTOMERS_PER_TENANT must be a positive integer, got: $CUSTOMERS_PER_TENANT"; exit 1; }
is_positive_int "$ORDERS_PER_TENANT" || { err "ORDERS_PER_TENANT must be a positive integer, got: $ORDERS_PER_TENANT"; exit 1; }

# VARIANTS always equals PRODUCTS (1:1 mapping in DataSeeder)
VARIANTS_PER_TENANT="$PRODUCTS_PER_TENANT"

# Derived IDs
ID_T1_OWN=1
ID_T2_OWN=$((PRODUCTS_PER_TENANT + 1))
TOTAL_ROWS=$((TENANTS * PRODUCTS_PER_TENANT))

# ═══════════════════════════════════════════════════════════════
#  Banner
# ═══════════════════════════════════════════════════════════════
echo ""
echo "════════════════════════════════════════════════════════════"
echo -e "  ${BOLD}TenantWall — Apply Data Size${NC}"
echo "════════════════════════════════════════════════════════════"
echo "  TENANTS:              $TENANTS"
echo "  PRODUCTS_PER_TENANT:  $PRODUCTS_PER_TENANT"
echo "  VARIANTS_PER_TENANT:  $VARIANTS_PER_TENANT  (= products)"
echo "  CUSTOMERS_PER_TENANT: $CUSTOMERS_PER_TENANT"
echo "  ORDERS_PER_TENANT:    $ORDERS_PER_TENANT"
echo "  ──────────────────────────────────"
echo "  Total product rows:   $TOTAL_ROWS"
echo "  ID_T1_OWN:            $ID_T1_OWN"
echo "  ID_T2_OWN:            $ID_T2_OWN"
[ "$DRY_RUN" = "1" ] && echo -e "  ${YELLOW}DRY RUN — no files will be modified${NC}"
echo ""

# ═══════════════════════════════════════════════════════════════
#  Sanity: all expected files exist
# ═══════════════════════════════════════════════════════════════
step "Verifying files exist"
missing=0
for f in "$DATA_SEEDER" "$LOADTEST_JS" "$TEST_JWT" "$TEST_STRAT" "$TEST_LOAD" "$CONCURRENCY_IT"; do
    if [ -f "$f" ]; then
        ok "$f"
    else
        err "MISSING: $f"
        missing=1
    fi
done
if [ "$missing" = "1" ]; then
    err "One or more files missing — aborting. Check that you're in the megaexample repo."
    exit 1
fi

# ═══════════════════════════════════════════════════════════════
#  Apply edits
# ═══════════════════════════════════════════════════════════════
step "Updating DataSeeder.java"
apply_edit "$DATA_SEEDER" "s/private static final int TENANTS = [0-9_]*/private static final int TENANTS = $TENANTS/" \
    "private static final int TENANTS"
apply_edit "$DATA_SEEDER" "s/private static final int PRODUCTS_PER_TENANT = [0-9_]*/private static final int PRODUCTS_PER_TENANT = $PRODUCTS_PER_TENANT/" \
    "private static final int PRODUCTS_PER_TENANT"
apply_edit "$DATA_SEEDER" "s/private static final int VARIANTS_PER_TENANT = [0-9_]*/private static final int VARIANTS_PER_TENANT = $VARIANTS_PER_TENANT/" \
    "private static final int VARIANTS_PER_TENANT"
apply_edit "$DATA_SEEDER" "s/private static final int CUSTOMERS_PER_TENANT = [0-9_]*/private static final int CUSTOMERS_PER_TENANT = $CUSTOMERS_PER_TENANT/" \
    "private static final int CUSTOMERS_PER_TENANT"
apply_edit "$DATA_SEEDER" "s/private static final int ORDERS_PER_TENANT = [0-9_]*/private static final int ORDERS_PER_TENANT = $ORDERS_PER_TENANT/" \
    "private static final int ORDERS_PER_TENANT"

step "Updating loadtest.js"
apply_edit "$LOADTEST_JS" "s/__ENV.NUM_TENANTS || '[0-9]*'/__ENV.NUM_TENANTS || '$TENANTS'/" \
    "const NUM_TENANTS"
apply_edit "$LOADTEST_JS" "s/__ENV.PRODUCTS_PER_TENANT || '[0-9]*'/__ENV.PRODUCTS_PER_TENANT || '$PRODUCTS_PER_TENANT'/" \
    "const PRODUCTS_PER_TENANT"
apply_edit "$LOADTEST_JS" "s/^const ID_BASE = [0-9_]*;/const ID_BASE = $ID_T1_OWN;/" \
    "const ID_BASE"

step "Updating test-jwt-e2e.sh"
apply_edit "$TEST_JWT" "s/^ID_T1_OWN=.*/ID_T1_OWN=$ID_T1_OWN/" "ID_T1_OWN="
apply_edit "$TEST_JWT" "s/^ID_T2_OWN=.*/ID_T2_OWN=$ID_T2_OWN/" "ID_T2_OWN="

step "Updating test-strategies.sh"
apply_edit "$TEST_STRAT" "s/^ID_T1_OWN=.*/ID_T1_OWN=$ID_T1_OWN/" "ID_T1_OWN="
apply_edit "$TEST_STRAT" "s/^ID_T2_OWN=.*/ID_T2_OWN=$ID_T2_OWN/" "ID_T2_OWN="

step "Updating test-load.sh"
apply_edit "$TEST_LOAD" "s/^ID_T1_OWN=.*/ID_T1_OWN=$ID_T1_OWN/" "ID_T1_OWN="
apply_edit "$TEST_LOAD" "s/^ID_T2_OWN=.*/ID_T2_OWN=$ID_T2_OWN/" "ID_T2_OWN="

step "Updating ConcurrencyIsolationIT.java"
apply_edit "$CONCURRENCY_IT" "s/private static final int TENANTS = [0-9_]*/private static final int TENANTS = $TENANTS/" \
    "private static final int TENANTS"
apply_edit "$CONCURRENCY_IT" "s/private static final int PRODUCTS_PER_TENANT = [0-9_]*/private static final int PRODUCTS_PER_TENANT = $PRODUCTS_PER_TENANT/" \
    "private static final int PRODUCTS_PER_TENANT"
apply_edit "$CONCURRENCY_IT" "s/private static final long ID_BASE = [0-9_]*/private static final long ID_BASE = $ID_T1_OWN/" \
    "private static final long ID_BASE"
# In case ID_BASE is int not long (older versions)
apply_edit "$CONCURRENCY_IT" "s/private static final int ID_BASE = [0-9_]*/private static final int ID_BASE = $ID_T1_OWN/" \
    "private static final int ID_BASE"

# ═══════════════════════════════════════════════════════════════
#  Verify
# ═══════════════════════════════════════════════════════════════
if [ "$DRY_RUN" = "1" ]; then
    echo ""
    echo -e "${YELLOW}Dry run complete — no files modified.${NC}"
    echo "  Re-run without --dry-run to apply."
    exit 0
fi

step "Verification"
FAIL=0
check_eq() {
    local file="$1" pattern="$2" expected="$3" label="$4"
    local actual
    actual=$(grep -E "$pattern" "$file" 2>/dev/null | head -1 || echo "")
    if echo "$actual" | grep -qE "= $expected([^0-9]|$)|'$expected'"; then
        ok "$label: $expected"
    else
        err "$label: expected $expected, got: $actual"
        FAIL=1
    fi
}

check_eq "$DATA_SEEDER" "private static final int TENANTS"            "$TENANTS"             "DataSeeder TENANTS"
check_eq "$DATA_SEEDER" "private static final int PRODUCTS_PER_TENANT" "$PRODUCTS_PER_TENANT" "DataSeeder PRODUCTS_PER_TENANT"
check_eq "$DATA_SEEDER" "private static final int VARIANTS_PER_TENANT" "$VARIANTS_PER_TENANT" "DataSeeder VARIANTS_PER_TENANT"

check_eq "$LOADTEST_JS" "const NUM_TENANTS"            "$TENANTS"             "loadtest NUM_TENANTS"
check_eq "$LOADTEST_JS" "const PRODUCTS_PER_TENANT"    "$PRODUCTS_PER_TENANT" "loadtest PRODUCTS_PER_TENANT"

check_eq "$CONCURRENCY_IT" "private static final int TENANTS"             "$TENANTS"             "IT TENANTS"
check_eq "$CONCURRENCY_IT" "private static final int PRODUCTS_PER_TENANT" "$PRODUCTS_PER_TENANT" "IT PRODUCTS_PER_TENANT"

for f in "$TEST_JWT" "$TEST_STRAT" "$TEST_LOAD"; do
    check_eq "$f" "ID_T1_OWN=" "$ID_T1_OWN" "$(basename "$f") ID_T1_OWN"
    check_eq "$f" "ID_T2_OWN=" "$ID_T2_OWN" "$(basename "$f") ID_T2_OWN"
done

echo ""
if [ "$FAIL" = "1" ]; then
    err "One or more verifications failed — inspect above and adjust manually."
    exit 1
fi

ok "All constants synced to TENANTS=$TENANTS, PRODUCTS_PER_TENANT=$PRODUCTS_PER_TENANT"

# ═══════════════════════════════════════════════════════════════
#  Next steps
# ═══════════════════════════════════════════════════════════════
echo ""
echo "════════════════════════════════════════════════════════════"
echo -e "  ${BOLD}Next steps${NC}"
echo "════════════════════════════════════════════════════════════"
echo "  1. If DataSeeder.java changed, rebuild the app:"
echo "       mvn clean package -DskipTests"
echo ""
echo "  2. Truncate + reseed:"
echo "       ./benchmark/reset-db.sh"
echo "       mvn spring-boot:run -Dspring-boot.run.profiles=seed"
echo ""
echo "  3. Run the benchmark:"
echo "       bash benchmark/run-all-tests.sh --quick"
echo ""