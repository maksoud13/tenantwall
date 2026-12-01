package com.storepostgres.domain;

import jakarta.persistence.*;

@MappedSuperclass
public abstract class TenantEntity {

    @Column(name = "tenant_id", nullable = false, updatable = false)
    private String tenantId;

    public String getTenantId() {
        return tenantId;
    }

    public void setTenantId(String tenantId) {
        this.tenantId = tenantId;
    }
}