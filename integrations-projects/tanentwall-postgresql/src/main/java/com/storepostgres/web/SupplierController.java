package com.storepostgres.web;

import com.storepostgres.domain.Supplier;
import com.storepostgres.repo.SupplierRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/suppliers")
public class SupplierController {

    private final SupplierRepository repo;

    public SupplierController(SupplierRepository repo) {
        this.repo = repo;
    }

    @GetMapping
    public List<Supplier> list() {
        return repo.findAll();
    }
}