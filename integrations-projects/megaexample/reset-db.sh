#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# reset-db.sh — truncate all mega_demo tables, reset AUTO_INCREMENT
#
# Required before reseeding. The DataSeeder skips if products > 0,
# and TRUNCATE resets IDs to 1 (which the test scripts assume).
#
# Usage:
#   ./benchmark/reset-db.sh                # truncate all tables
#   ./benchmark/reset-db.sh --verify-only  # just check current state
#   ./benchmark/reset-db.sh --nuclear      # drop volume + recreate DB
# ═══════════════════════════════════════════════════════════════

set -e

# ── Config ──
CONTAINER="${MYSQL_CONTAINER:-mega-mysql}"
DB_NAME="${MYSQL_DB:-mega_demo}"
DB_USER="${MYSQL_USER:-root}"
DB_PASS="${MYSQL_PASS:-root}"

# ── Colors ──
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; NC='\033[0m'; BOLD='\033[1m'

step() { echo -e "\n${CYAN}>> $*${NC}"; }
ok()   { echo -e "${GREEN}OK  $*${NC}"; }
err()  { echo -e "${RED}ERR $*${NC}"; }
warn() { echo -e "${YELLOW}WARN $*${NC}"; }

# ── Sanity: container must be running ──
check_container() {
    if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -q "^${CONTAINER}$"; then
        err "Container '${CONTAINER}' is not running."
        echo "   Start it with: docker compose up -d"
        echo "   Or check state: docker compose ps"
        exit 1
    fi
}

# ── Show current state ──
show_state() {
    step "Current data state (${DB_NAME})"
    docker exec "${CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" -N -e "
        SELECT CONCAT(table_name, ': ', table_rows, ' rows')
        FROM information_schema.tables
        WHERE table_schema = '${DB_NAME}'
          AND table_rows > 0
        ORDER BY table_rows DESC
        LIMIT 10;
    " 2>/dev/null || warn "Could not query state (schema may not exist yet)"
}

# ── Verify: no rows remain ──
verify_empty() {
    step "Verifying tables are empty"
    local count
    count=$(docker exec "${CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" -N -e "
        SELECT COALESCE(SUM(table_rows), 0)
        FROM information_schema.tables
        WHERE table_schema = '${DB_NAME}';
    " 2>/dev/null || echo "0")

    if [ "${count}" = "0" ]; then
        ok "All tables empty — ready for reseed"
    else
        warn "Some tables still report ${count} rows (approximate; InnoDB row count is a stat)"
        echo "    Run a precise check:"
        echo "      docker exec ${CONTAINER} mysql -u${DB_USER} -p${DB_PASS} ${DB_NAME} -e 'SELECT COUNT(*) FROM products'"
    fi

    # Precise check on the critical table
    local prod_count
    prod_count=$(docker exec "${CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" -N -e "
        SELECT COUNT(*) FROM ${DB_NAME}.products;
    " 2>/dev/null || echo "0")

    if [ "${prod_count}" = "0" ]; then
        ok "products table is empty (COUNT(*) = 0)"
    else
        err "products table still has ${prod_count} rows — truncate may have failed"
        exit 1
    fi

    # Verify AUTO_INCREMENT reset
    local next_id
    next_id=$(docker exec "${CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" -N -e "
        SELECT AUTO_INCREMENT
        FROM information_schema.tables
        WHERE table_schema = '${DB_NAME}' AND table_name = 'products';
    " 2>/dev/null || echo "")

    if [ -n "${next_id}" ] && [ "${next_id}" != "1" ] && [ "${next_id}" != "NULL" ]; then
        warn "products AUTO_INCREMENT is ${next_id}, expected 1 — IDs will not start at 1"
        echo "    The test scripts assume TENANT_001 starts at ID 1."
        echo "    Fix with: docker exec ${CONTAINER} mysql -u${DB_USER} -p${DB_PASS} -e 'ALTER TABLE ${DB_NAME}.products AUTO_INCREMENT = 1'"
    else
        ok "products AUTO_INCREMENT reset to 1"
    fi
}

# ── Truncate all tables ──
truncate_all() {
    step "Truncating all tables in ${DB_NAME}"
    echo "  Container: ${CONTAINER}"
    echo "  Database:  ${DB_NAME}"
    echo ""

    docker exec "${CONTAINER}" mysql -u"${DB_USER}" -p"${DB_PASS}" "${DB_NAME}" <<'SQL'
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE order_status_history;
TRUNCATE TABLE coupon_redemptions;
TRUNCATE TABLE coupons;
TRUNCATE TABLE audit_logs;
TRUNCATE TABLE invoice_lines;
TRUNCATE TABLE invoices;
TRUNCATE TABLE payment_transactions;
TRUNCATE TABLE payments;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE customers;
TRUNCATE TABLE product_variants;
TRUNCATE TABLE products;
TRUNCATE TABLE warehouses;
TRUNCATE TABLE suppliers;
TRUNCATE TABLE categories;
TRUNCATE TABLE countries;
TRUNCATE TABLE currencies;
TRUNCATE TABLE payment_methods;
TRUNCATE TABLE shipping_carriers;
TRUNCATE TABLE product_attributes;
TRUNCATE TABLE roles;
TRUNCATE TABLE permissions;

SET FOREIGN_KEY_CHECKS = 1;
SQL

    ok "TRUNCATE completed for all ${DB_NAME} tables"
}

# ── Nuclear: wipe Docker volume, recreate ──
nuclear_reset() {
    step "NUCLEAR RESET — this will DELETE all Docker volume data"
    echo "  This removes everything: schema, seed data, migration history."
    echo "  Flyway will recreate the schema on next app start."
    echo ""
    read -p "  Type 'yes' to confirm: " confirm
    if [ "${confirm}" != "yes" ]; then
        echo "  Aborted."
        exit 0
    fi

    # Find the compose file
    local compose_file=""
    if [ -f "../docker-compose.yml" ]; then
        compose_file="../docker-compose.yml"
    elif [ -f "docker-compose.yml" ]; then
        compose_file="docker-compose.yml"
    else
        err "Cannot find docker-compose.yml (checked ./ and ../)"
        exit 1
    fi

    echo "  Using compose file: ${compose_file}"
    docker compose -f "${compose_file}" down -v
    docker compose -f "${compose_file}" up -d
    ok "Volume wiped, MySQL restarting. Wait ~15s for healthy, then reseed."
}

# ═══════════════════════════════════════════════════════════════
#  Main
# ═══════════════════════════════════════════════════════════════
MODE="truncate"
for arg in "$@"; do
    case "$arg" in
        --verify-only) MODE="verify" ;;
        --nuclear)     MODE="nuclear" ;;
        --help|-h)
            echo "Usage: $0 [--verify-only|--nuclear|--help]"
            echo ""
            echo "  (no flag)       Truncate all tables, reset AUTO_INCREMENT"
            echo "  --verify-only   Show current state + verify empty (no changes)"
            echo "  --nuclear       Wipe Docker volume, recreate DB (interactive)"
            echo "  --help          This help"
            exit 0
            ;;
    esac
done

echo ""
echo "════════════════════════════════════════════════════════════"
echo -e "  ${BOLD}TenantWall — Database Reset${NC}"
echo "════════════════════════════════════════════════════════════"

check_container

case "$MODE" in
    verify)
        show_state
        verify_empty
        ;;
    truncate)
        show_state
        truncate_all
        verify_empty
        echo ""
        ok "Ready to reseed. Next:"
        echo "    mvn spring-boot:run -Dspring-boot.run.profiles=seed"
        ;;
    nuclear)
        nuclear_reset
        ;;
esac

echo ""