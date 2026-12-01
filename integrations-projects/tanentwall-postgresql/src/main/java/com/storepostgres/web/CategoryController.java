package com.storepostgres.web;

import com.storepostgres.domain.Product;
import com.storepostgres.service.ProductService;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping
    public List<Product> list() {
        return productService.findAll();
    }

    @GetMapping("/expensive")
    public List<Product> expensive(@RequestParam BigDecimal minPrice) {
        return productService.findExpensive(minPrice);
    }
}