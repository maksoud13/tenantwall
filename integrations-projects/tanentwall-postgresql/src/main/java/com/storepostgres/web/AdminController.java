package com.storepostgres.web;

import com.storepostgres.repo.CategoryRepository;
import com.storepostgres.repo.ProductRepository;
import com.storepostgres.repo.SupplierRepository;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/admin")
public class AdminController {

    private final ProductRepository productRepo;
    private final CategoryRepository categoryRepo;
    private final SupplierRepository supplierRepo;

    public AdminController(ProductRepository productRepo,
                           CategoryRepository categoryRepo,
                           SupplierRepository supplierRepo) {
        this.productRepo = productRepo;
        this.categoryRepo = categoryRepo;
        this.supplierRepo = supplierRepo;
    }

    @GetMapping("/counts")
    public Map<String, Long> counts() {
        return Map.of(
            "products", productRepo.count(),
            "categories", categoryRepo.count(),
            "suppliers", supplierRepo.count()
        );
    }
}