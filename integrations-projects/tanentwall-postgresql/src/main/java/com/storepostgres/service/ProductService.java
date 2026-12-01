package com.storepostgres.service;

import com.storepostgres.domain.Product;
import com.storepostgres.repo.ProductRepository;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;

@Service
public class ProductService {

    private final ProductRepository productRepository;

    public ProductService(ProductRepository productRepository) {
        this.productRepository = productRepository;
    }

    public List<Product> findAll() {
        return productRepository.findAll();
    }

    public List<Product> findExpensive(BigDecimal minPrice) {
        return productRepository.findByPriceGreaterThan(minPrice);
    }
}