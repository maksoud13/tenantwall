package com.storepostgres.config;

import org.hibernate.resource.jdbc.spi.StatementInspector;
import org.springframework.stereotype.Component;

/**
 * No-op StatementInspector — the agent handles filtering at the JDBC layer.
 * This class exists only to demonstrate the Hibernate SPI integration point.
 */
@Component
public class TenantWallStatementInspector implements StatementInspector {

    @Override
    public String inspect(String sql) {
        // Agent already filters — pass-through
        return sql;
    }
}