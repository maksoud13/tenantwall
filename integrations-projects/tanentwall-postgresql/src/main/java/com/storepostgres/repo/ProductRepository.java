package com.storepostgres.repo;

import com.storepostgres.domain.Product;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByPriceGreaterThan(java.math.BigDecimal price);
}