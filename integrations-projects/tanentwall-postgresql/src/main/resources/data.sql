-- Tenants
INSERT INTO tenant (tenant_id, name) VALUES
    ('SHOP_ALPHA', 'Alpha Shop'),
    ('SHOP_BETA', 'Beta Shop');

-- Categories — SHOP_ALPHA
INSERT INTO category (tenant_id, name) VALUES
    ('SHOP_ALPHA', 'Electronics'),
    ('SHOP_ALPHA', 'Books');

-- Categories — SHOP_BETA
INSERT INTO category (tenant_id, name) VALUES
    ('SHOP_BETA', 'Furniture'),
    ('SHOP_BETA', 'Toys');

-- Suppliers — SHOP_ALPHA
INSERT INTO supplier (tenant_id, name, contact_email) VALUES
    ('SHOP_ALPHA', 'Acme Supply', 'acme@example.com');

-- Suppliers — SHOP_BETA
INSERT INTO supplier (tenant_id, name, contact_email) VALUES
    ('SHOP_BETA', 'Global Supply', 'global@example.com');

-- Products — SHOP_ALPHA
INSERT INTO product (tenant_id, name, price, category_id, supplier_id) VALUES
    ('SHOP_ALPHA', 'Laptop', 1200.00, 1, 1),
    ('SHOP_ALPHA', 'Mouse', 25.50, 1, 1),
    ('SHOP_ALPHA', 'Java Book', 45.00, 2, 1);

-- Products — SHOP_BETA
INSERT INTO product (tenant_id, name, price, category_id, supplier_id) VALUES
    ('SHOP_BETA', 'Chair', 150.00, 3, 2),
    ('SHOP_BETA', 'Lego Set', 89.99, 4, 2);