-- ============================================================================
-- Sample Data for Testing
-- ============================================================================
-- This script inserts sample data for development and testing
-- Password for all users: "password123" (hashed with BCrypt)
-- ============================================================================

-- Insert Categories
INSERT INTO categories (name, description, parent_id) VALUES
    ('Electronics', 'Electronic devices and accessories', NULL);

INSERT INTO categories (name, description, parent_id) VALUES
    ('Clothing', 'Apparel and fashion items', NULL);

INSERT INTO categories (name, description, parent_id) VALUES
    ('Books', 'Physical and digital books', NULL);

INSERT INTO categories (name, description, parent_id) VALUES
    ('Home & Garden', 'Home improvement and garden supplies', NULL);

-- Insert sub-categories
INSERT INTO categories (name, description, parent_id) VALUES
    ('Smartphones', 'Mobile phones and accessories',
     (SELECT category_id FROM categories WHERE name = 'Electronics'));

INSERT INTO categories (name, description, parent_id) VALUES
    ('Laptops', 'Laptop computers and accessories',
     (SELECT category_id FROM categories WHERE name = 'Electronics'));

INSERT INTO categories (name, description, parent_id) VALUES
    ('Men''s Clothing', 'Clothing for men',
     (SELECT category_id FROM categories WHERE name = 'Clothing'));

INSERT INTO categories (name, description, parent_id) VALUES
    ('Women''s Clothing', 'Clothing for women',
     (SELECT category_id FROM categories WHERE name = 'Clothing'));

-- Insert Sample Users
-- Password: password123 (BCrypt hash)
INSERT INTO users (username, email, password_hash, first_name, last_name, phone, role)
VALUES (
    'admin',
    'admin@ecommerce.com',
    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy',
    'Admin',
    'User',
    '555-0100',
    'ADMIN'
);

INSERT INTO users (username, email, password_hash, first_name, last_name, phone, role)
VALUES (
    'john.doe',
    'john.doe@email.com',
    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy',
    'John',
    'Doe',
    '555-0101',
    'CUSTOMER'
);

INSERT INTO users (username, email, password_hash, first_name, last_name, phone, role)
VALUES (
    'jane.smith',
    'jane.smith@email.com',
    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy',
    'Jane',
    'Smith',
    '555-0102',
    'CUSTOMER'
);

-- Insert Sample Products
DECLARE
    v_electronics_id NUMBER;
    v_smartphones_id NUMBER;
    v_laptops_id NUMBER;
    v_mens_clothing_id NUMBER;
    v_books_id NUMBER;
BEGIN
    SELECT category_id INTO v_electronics_id FROM categories WHERE name = 'Electronics';
    SELECT category_id INTO v_smartphones_id FROM categories WHERE name = 'Smartphones';
    SELECT category_id INTO v_laptops_id FROM categories WHERE name = 'Laptops';
    SELECT category_id INTO v_mens_clothing_id FROM categories WHERE name = 'Men''s Clothing';
    SELECT category_id INTO v_books_id FROM categories WHERE name = 'Books';

    -- Smartphones
    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_smartphones_id,
        'Galaxy S24 Ultra',
        'Latest Samsung flagship with 200MP camera, 6.8" Dynamic AMOLED display',
        1299.99,
        50,
        'PHONE-S24U-001'
    );

    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_smartphones_id,
        'iPhone 15 Pro',
        'Apple iPhone 15 Pro with A17 Pro chip, titanium design',
        1199.99,
        45,
        'PHONE-IP15P-001'
    );

    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_smartphones_id,
        'Google Pixel 8 Pro',
        'Google Pixel 8 Pro with advanced AI features',
        999.99,
        60,
        'PHONE-PIX8P-001'
    );

    -- Laptops
    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_laptops_id,
        'MacBook Pro 16"',
        'Apple MacBook Pro with M3 Max chip, 16" Liquid Retina XDR display',
        2499.99,
        30,
        'LAPTOP-MBP16-001'
    );

    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_laptops_id,
        'Dell XPS 15',
        'Dell XPS 15 with Intel i9, NVIDIA RTX 4060',
        1899.99,
        25,
        'LAPTOP-DXPS15-001'
    );

    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_laptops_id,
        'ThinkPad X1 Carbon',
        'Lenovo ThinkPad X1 Carbon Gen 11, business ultrabook',
        1599.99,
        35,
        'LAPTOP-TPX1C-001'
    );

    -- Men's Clothing
    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_mens_clothing_id,
        'Classic Fit Oxford Shirt',
        'Premium cotton oxford shirt in multiple colors',
        49.99,
        100,
        'CLOTH-OXFRD-001'
    );

    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_mens_clothing_id,
        'Slim Fit Chino Pants',
        'Versatile chino pants for casual and business casual',
        79.99,
        80,
        'CLOTH-CHINO-001'
    );

    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_mens_clothing_id,
        'Leather Jacket',
        'Genuine leather jacket with classic design',
        299.99,
        20,
        'CLOTH-LEATH-001'
    );

    -- Books
    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_books_id,
        'Clean Code',
        'A Handbook of Agile Software Craftsmanship by Robert C. Martin',
        42.99,
        150,
        'BOOK-CLEAN-001'
    );

    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_books_id,
        'Design Patterns',
        'Elements of Reusable Object-Oriented Software',
        54.99,
        120,
        'BOOK-DESPT-001'
    );

    INSERT INTO products (category_id, name, description, price, stock_quantity, sku)
    VALUES (
        v_books_id,
        'Database System Concepts',
        'Comprehensive database textbook covering theory and practice',
        89.99,
        75,
        'BOOK-DBSYS-001'
    );
END;
/

-- Insert Product Images
DECLARE
    v_product_id NUMBER;
BEGIN
    -- Galaxy S24 Ultra
    SELECT product_id INTO v_product_id FROM products WHERE sku = 'PHONE-S24U-001';
    INSERT INTO product_images (product_id, image_url, is_primary, display_order)
    VALUES (v_product_id, '/images/products/galaxy-s24-ultra-1.jpg', '1', 1);
    INSERT INTO product_images (product_id, image_url, is_primary, display_order)
    VALUES (v_product_id, '/images/products/galaxy-s24-ultra-2.jpg', '0', 2);

    -- iPhone 15 Pro
    SELECT product_id INTO v_product_id FROM products WHERE sku = 'PHONE-IP15P-001';
    INSERT INTO product_images (product_id, image_url, is_primary, display_order)
    VALUES (v_product_id, '/images/products/iphone-15-pro-1.jpg', '1', 1);

    -- MacBook Pro
    SELECT product_id INTO v_product_id FROM products WHERE sku = 'LAPTOP-MBP16-001';
    INSERT INTO product_images (product_id, image_url, is_primary, display_order)
    VALUES (v_product_id, '/images/products/macbook-pro-16-1.jpg', '1', 1);
END;
/

-- Insert Sample Addresses
DECLARE
    v_user_id NUMBER;
BEGIN
    SELECT user_id INTO v_user_id FROM users WHERE username = 'john.doe';

    INSERT INTO addresses (user_id, address_type, street_address, city, state_province, postal_code, country, is_default)
    VALUES (v_user_id, 'BOTH', '123 Main Street', 'New York', 'NY', '10001', 'USA', '1');

    INSERT INTO addresses (user_id, address_type, street_address, city, state_province, postal_code, country, is_default)
    VALUES (v_user_id, 'SHIPPING', '456 Oak Avenue', 'Brooklyn', 'NY', '11201', 'USA', '0');

    SELECT user_id INTO v_user_id FROM users WHERE username = 'jane.smith';

    INSERT INTO addresses (user_id, address_type, street_address, city, state_province, postal_code, country, is_default)
    VALUES (v_user_id, 'BOTH', '789 Elm Street', 'Los Angeles', 'CA', '90001', 'USA', '1');
END;
/

-- Create a sample order
DECLARE
    v_user_id NUMBER;
    v_product_id NUMBER;
    v_address_id NUMBER;
    v_order_id NUMBER;
    v_success NUMBER;
    v_message VARCHAR2(500);
BEGIN
    SELECT user_id INTO v_user_id FROM users WHERE username = 'jane.smith';
    SELECT address_id INTO v_address_id FROM addresses WHERE user_id = v_user_id AND is_default = '1';

    -- Add items to cart first
    SELECT product_id INTO v_product_id FROM products WHERE sku = 'PHONE-IP15P-001';
    sp_add_to_cart(v_user_id, v_product_id, 1, v_success, v_message);

    SELECT product_id INTO v_product_id FROM products WHERE sku = 'BOOK-CLEAN-001';
    sp_add_to_cart(v_user_id, v_product_id, 2, v_success, v_message);

    -- Create order from cart
    sp_create_order(
        v_user_id,
        v_address_id,
        v_address_id,
        'CREDIT_CARD',
        v_order_id,
        v_success,
        v_message
    );

    IF v_success = 1 THEN
        DBMS_OUTPUT.PUT_LINE('Sample order created: ' || v_order_id);

        -- Process payment
        order_management.process_payment(v_order_id, 'CREDIT_CARD', v_success, v_message);

        -- Confirm order
        IF v_success = 1 THEN
            SELECT user_id INTO v_user_id FROM users WHERE username = 'admin';
            order_management.confirm_order(v_order_id, v_user_id, v_success, v_message);
        END IF;
    END IF;
END;
/

COMMIT;

-- Display summary
SELECT 'Database initialized with sample data' as status FROM dual;
SELECT COUNT(*) as total_categories FROM categories;
SELECT COUNT(*) as total_products FROM products;
SELECT COUNT(*) as total_users FROM users;
SELECT COUNT(*) as total_orders FROM orders;
