-- ============================================================================
-- E-Commerce Database Schema for Oracle Database
-- ============================================================================
-- This script creates the complete database schema for the e-commerce platform
-- Includes sequences, tables, indexes, and constraints
-- ============================================================================

-- ============================================================================
-- SEQUENCES for Auto-increment IDs
-- ============================================================================

CREATE SEQUENCE user_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE category_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE product_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE cart_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE cart_item_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE order_seq
    START WITH 1000  -- Start from 1000 for better order numbering
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE order_item_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE address_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE SEQUENCE product_image_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- ============================================================================
-- TABLES
-- ============================================================================

-- Users Table
CREATE TABLE users (
    user_id         NUMBER(19)      PRIMARY KEY,
    username        VARCHAR2(50)    NOT NULL UNIQUE,
    email           VARCHAR2(100)   NOT NULL UNIQUE,
    password_hash   VARCHAR2(255)   NOT NULL,
    first_name      VARCHAR2(50)    NOT NULL,
    last_name       VARCHAR2(50)    NOT NULL,
    phone           VARCHAR2(20),
    role            VARCHAR2(20)    DEFAULT 'CUSTOMER' NOT NULL
                                    CHECK (role IN ('CUSTOMER', 'ADMIN')),
    is_active       CHAR(1)         DEFAULT '1' NOT NULL
                                    CHECK (is_active IN ('0', '1')),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    last_login      TIMESTAMP
);

-- Categories Table
CREATE TABLE categories (
    category_id     NUMBER(19)      PRIMARY KEY,
    name            VARCHAR2(100)   NOT NULL UNIQUE,
    description     VARCHAR2(500),
    parent_id       NUMBER(19),
    is_active       CHAR(1)         DEFAULT '1' NOT NULL
                                    CHECK (is_active IN ('0', '1')),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_category_parent
        FOREIGN KEY (parent_id) REFERENCES categories(category_id)
);

-- Products Table
CREATE TABLE products (
    product_id      NUMBER(19)      PRIMARY KEY,
    category_id     NUMBER(19)      NOT NULL,
    name            VARCHAR2(200)   NOT NULL,
    description     VARCHAR2(2000),
    price           NUMBER(10, 2)   NOT NULL CHECK (price >= 0),
    stock_quantity  NUMBER(10)      DEFAULT 0 NOT NULL CHECK (stock_quantity >= 0),
    sku             VARCHAR2(50)    NOT NULL UNIQUE,
    is_active       CHAR(1)         DEFAULT '1' NOT NULL
                                    CHECK (is_active IN ('0', '1')),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_product_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Product Images Table
CREATE TABLE product_images (
    image_id        NUMBER(19)      PRIMARY KEY,
    product_id      NUMBER(19)      NOT NULL,
    image_url       VARCHAR2(500)   NOT NULL,
    is_primary      CHAR(1)         DEFAULT '0' NOT NULL
                                    CHECK (is_primary IN ('0', '1')),
    display_order   NUMBER(3)       DEFAULT 0,
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_image_product
        FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- Addresses Table
CREATE TABLE addresses (
    address_id      NUMBER(19)      PRIMARY KEY,
    user_id         NUMBER(19)      NOT NULL,
    address_type    VARCHAR2(20)    DEFAULT 'SHIPPING' NOT NULL
                                    CHECK (address_type IN ('SHIPPING', 'BILLING', 'BOTH')),
    street_address  VARCHAR2(200)   NOT NULL,
    city            VARCHAR2(100)   NOT NULL,
    state_province  VARCHAR2(100)   NOT NULL,
    postal_code     VARCHAR2(20)    NOT NULL,
    country         VARCHAR2(100)   DEFAULT 'USA' NOT NULL,
    is_default      CHAR(1)         DEFAULT '0' NOT NULL
                                    CHECK (is_default IN ('0', '1')),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_address_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Shopping Cart Table
CREATE TABLE shopping_carts (
    cart_id         NUMBER(19)      PRIMARY KEY,
    user_id         NUMBER(19)      NOT NULL UNIQUE,
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_cart_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Cart Items Table
CREATE TABLE cart_items (
    cart_item_id    NUMBER(19)      PRIMARY KEY,
    cart_id         NUMBER(19)      NOT NULL,
    product_id      NUMBER(19)      NOT NULL,
    quantity        NUMBER(10)      NOT NULL CHECK (quantity > 0),
    price           NUMBER(10, 2)   NOT NULL CHECK (price >= 0),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_cart_item_cart
        FOREIGN KEY (cart_id) REFERENCES shopping_carts(cart_id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_item_product
        FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT uk_cart_product UNIQUE (cart_id, product_id)
);

-- Orders Table
CREATE TABLE orders (
    order_id        NUMBER(19)      PRIMARY KEY,
    user_id         NUMBER(19)      NOT NULL,
    order_number    VARCHAR2(50)    NOT NULL UNIQUE,
    order_status    VARCHAR2(20)    DEFAULT 'PENDING' NOT NULL
                                    CHECK (order_status IN ('PENDING', 'CONFIRMED', 'PROCESSING',
                                                            'SHIPPED', 'DELIVERED', 'CANCELLED')),
    total_amount    NUMBER(10, 2)   NOT NULL CHECK (total_amount >= 0),
    shipping_address_id NUMBER(19)  NOT NULL,
    billing_address_id  NUMBER(19)  NOT NULL,
    payment_method  VARCHAR2(50),
    payment_status  VARCHAR2(20)    DEFAULT 'PENDING' NOT NULL
                                    CHECK (payment_status IN ('PENDING', 'COMPLETED', 'FAILED', 'REFUNDED')),
    order_date      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    shipped_date    TIMESTAMP,
    delivered_date  TIMESTAMP,
    notes           VARCHAR2(1000),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_order_user
        FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_order_shipping_addr
        FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id),
    CONSTRAINT fk_order_billing_addr
        FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id)
);

-- Order Items Table
CREATE TABLE order_items (
    order_item_id   NUMBER(19)      PRIMARY KEY,
    order_id        NUMBER(19)      NOT NULL,
    product_id      NUMBER(19)      NOT NULL,
    quantity        NUMBER(10)      NOT NULL CHECK (quantity > 0),
    unit_price      NUMBER(10, 2)   NOT NULL CHECK (unit_price >= 0),
    total_price     NUMBER(10, 2)   NOT NULL CHECK (total_price >= 0),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_order_item_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_item_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Audit Table for Order Status Changes
CREATE TABLE order_status_history (
    history_id      NUMBER(19)      PRIMARY KEY,
    order_id        NUMBER(19)      NOT NULL,
    old_status      VARCHAR2(20),
    new_status      VARCHAR2(20)    NOT NULL,
    changed_by      NUMBER(19),
    changed_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    notes           VARCHAR2(500),
    CONSTRAINT fk_history_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_history_user
        FOREIGN KEY (changed_by) REFERENCES users(user_id)
);

CREATE SEQUENCE order_status_history_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- ============================================================================
-- INDEXES for Performance Optimization
-- ============================================================================

-- User indexes
CREATE INDEX idx_user_email ON users(email);
CREATE INDEX idx_user_username ON users(username);
CREATE INDEX idx_user_role ON users(role);

-- Product indexes
CREATE INDEX idx_product_category ON products(category_id);
CREATE INDEX idx_product_sku ON products(sku);
CREATE INDEX idx_product_name ON products(name);
CREATE INDEX idx_product_active ON products(is_active);

-- Category indexes
CREATE INDEX idx_category_parent ON categories(parent_id);
CREATE INDEX idx_category_active ON categories(is_active);

-- Order indexes
CREATE INDEX idx_order_user ON orders(user_id);
CREATE INDEX idx_order_status ON orders(order_status);
CREATE INDEX idx_order_date ON orders(order_date);
CREATE INDEX idx_order_number ON orders(order_number);

-- Order items indexes
CREATE INDEX idx_order_item_order ON order_items(order_id);
CREATE INDEX idx_order_item_product ON order_items(product_id);

-- Cart indexes
CREATE INDEX idx_cart_user ON shopping_carts(user_id);
CREATE INDEX idx_cart_item_cart ON cart_items(cart_id);
CREATE INDEX idx_cart_item_product ON cart_items(product_id);

-- Address indexes
CREATE INDEX idx_address_user ON addresses(user_id);

-- Product image indexes
CREATE INDEX idx_image_product ON product_images(product_id);
CREATE INDEX idx_image_primary ON product_images(is_primary);

-- ============================================================================
-- COMMENTS for Documentation
-- ============================================================================

COMMENT ON TABLE users IS 'Stores user account information';
COMMENT ON TABLE categories IS 'Product categories with hierarchical support';
COMMENT ON TABLE products IS 'Product catalog with inventory';
COMMENT ON TABLE product_images IS 'Product image URLs and display order';
COMMENT ON TABLE addresses IS 'User shipping and billing addresses';
COMMENT ON TABLE shopping_carts IS 'Active shopping carts for users';
COMMENT ON TABLE cart_items IS 'Items in shopping carts';
COMMENT ON TABLE orders IS 'Customer orders';
COMMENT ON TABLE order_items IS 'Individual items in orders';
COMMENT ON TABLE order_status_history IS 'Audit trail for order status changes';

COMMIT;
