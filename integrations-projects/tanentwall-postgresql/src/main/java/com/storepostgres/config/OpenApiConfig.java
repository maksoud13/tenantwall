package com.storepostgres.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI tenantWallOpenAPI() {
        return new OpenAPI()
            .info(new Info()
                .title("TenantWall PostgreSQL Example")
                .description("Demonstrates TenantWall multi-tenant filtering with PostgreSQL")
                .version("1.0.0"));
    }
}