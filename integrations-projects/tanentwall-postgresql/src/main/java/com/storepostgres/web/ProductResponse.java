package com.storepostgres.web;

import com.storepostgres.domain.Product;

import java.math.BigDecimal;

public record ProductResponse(
    Long id,
    String tenantId,
    String name,
    BigDecimal price
) {
    public static ProductResponse from(Product p) {
        return new ProductResponse(p.getId(), p.getTenantId(), p.getName(), p.getPrice());
    }
}