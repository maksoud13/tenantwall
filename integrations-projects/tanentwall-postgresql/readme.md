# TenantWall PostgreSQL Integration Example

This example demonstrates TenantWall multi-tenant filtering with PostgreSQL 16.

## Quick Start

```bash
# 1. Start PostgreSQL + parser
docker compose up -d

# 2. Build with agent
mvn clean package

# 3. Run
mvn spring-boot:run

# 4. Test isolation
./test-postgresql-integration.sh