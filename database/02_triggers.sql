-- ============================================================================
-- Database Triggers for Business Logic
-- ============================================================================
-- This script creates triggers for automatic operations and business rules
-- ============================================================================

-- ============================================================================
-- AUTO-INCREMENT TRIGGERS using Sequences
-- ============================================================================

-- Users table trigger
CREATE OR REPLACE TRIGGER trg_users_bi
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    IF :NEW.user_id IS NULL THEN
        SELECT user_seq.NEXTVAL INTO :NEW.user_id FROM dual;
    END IF;
    :NEW.created_at := CURRENT_TIMESTAMP;
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- Categories table trigger
CREATE OR REPLACE TRIGGER trg_categories_bi
BEFORE INSERT ON categories
FOR EACH ROW
BEGIN
    IF :NEW.category_id IS NULL THEN
        SELECT category_seq.NEXTVAL INTO :NEW.category_id FROM dual;
    END IF;
    :NEW.created_at := CURRENT_TIMESTAMP;
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- Products table trigger
CREATE OR REPLACE TRIGGER trg_products_bi
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    IF :NEW.product_id IS NULL THEN
        SELECT product_seq.NEXTVAL INTO :NEW.product_id FROM dual;
    END IF;
    :NEW.created_at := CURRENT_TIMESTAMP;
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- Product images table trigger
CREATE OR REPLACE TRIGGER trg_product_images_bi
BEFORE INSERT ON product_images
FOR EACH ROW
BEGIN
    IF :NEW.image_id IS NULL THEN
        SELECT product_image_seq.NEXTVAL INTO :NEW.image_id FROM dual;
    END IF;
    :NEW.created_at := CURRENT_TIMESTAMP;
END;
/

-- Addresses table trigger
CREATE OR REPLACE TRIGGER trg_addresses_bi
BEFORE INSERT ON addresses
FOR EACH ROW
BEGIN
    IF :NEW.address_id IS NULL THEN
        SELECT address_seq.NEXTVAL INTO :NEW.address_id FROM dual;
    END IF;
    :NEW.created_at := CURRENT_TIMESTAMP;
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- Shopping carts table trigger
CREATE OR REPLACE TRIGGER trg_shopping_carts_bi
BEFORE INSERT ON shopping_carts
FOR EACH ROW
BEGIN
    IF :NEW.cart_id IS NULL THEN
        SELECT cart_seq.NEXTVAL INTO :NEW.cart_id FROM dual;
    END IF;
    :NEW.created_at := CURRENT_TIMESTAMP;
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- Cart items table trigger
CREATE OR REPLACE TRIGGER trg_cart_items_bi
BEFORE INSERT ON cart_items
FOR EACH ROW
BEGIN
    IF :NEW.cart_item_id IS NULL THEN
        SELECT cart_item_seq.NEXTVAL INTO :NEW.cart_item_id FROM dual;
    END IF;
    :NEW.created_at := CURRENT_TIMESTAMP;
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- Orders table trigger
CREATE OR REPLACE TRIGGER trg_orders_bi
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    IF :NEW.order_id IS NULL THEN
        SELECT order_seq.NEXTVAL INTO :NEW.order_id FROM dual;
    END IF;
    IF :NEW.order_number IS NULL THEN
        :NEW.order_number := 'ORD-' || TO_CHAR(CURRENT_TIMESTAMP, 'YYYYMMDD') || '-' || LPAD(:NEW.order_id, 6, '0');
    END IF;
    :NEW.created_at := CURRENT_TIMESTAMP;
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- Order items table trigger
CREATE OR REPLACE TRIGGER trg_order_items_bi
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    IF :NEW.order_item_id IS NULL THEN
        SELECT order_item_seq.NEXTVAL INTO :NEW.order_item_id FROM dual;
    END IF;
    -- Auto-calculate total price
    :NEW.total_price := :NEW.quantity * :NEW.unit_price;
    :NEW.created_at := CURRENT_TIMESTAMP;
END;
/

-- Order status history trigger
CREATE OR REPLACE TRIGGER trg_order_status_history_bi
BEFORE INSERT ON order_status_history
FOR EACH ROW
BEGIN
    IF :NEW.history_id IS NULL THEN
        SELECT order_status_history_seq.NEXTVAL INTO :NEW.history_id FROM dual;
    END IF;
    :NEW.changed_at := CURRENT_TIMESTAMP;
END;
/

-- ============================================================================
-- UPDATE TIMESTAMP TRIGGERS
-- ============================================================================

CREATE OR REPLACE TRIGGER trg_users_bu
BEFORE UPDATE ON users
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER trg_categories_bu
BEFORE UPDATE ON categories
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER trg_products_bu
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER trg_addresses_bu
BEFORE UPDATE ON addresses
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER trg_shopping_carts_bu
BEFORE UPDATE ON shopping_carts
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER trg_cart_items_bu
BEFORE UPDATE ON cart_items
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER trg_orders_bu
BEFORE UPDATE ON orders
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- ============================================================================
-- BUSINESS LOGIC TRIGGERS
-- ============================================================================

-- Trigger to validate stock before adding to cart
CREATE OR REPLACE TRIGGER trg_cart_items_stock_check
BEFORE INSERT OR UPDATE ON cart_items
FOR EACH ROW
DECLARE
    v_stock_qty NUMBER;
    v_product_name VARCHAR2(200);
BEGIN
    SELECT stock_quantity, name
    INTO v_stock_qty, v_product_name
    FROM products
    WHERE product_id = :NEW.product_id;

    IF v_stock_qty < :NEW.quantity THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Insufficient stock for product: ' || v_product_name ||
            '. Available: ' || v_stock_qty || ', Requested: ' || :NEW.quantity);
    END IF;
END;
/

-- Trigger to record order status changes
CREATE OR REPLACE TRIGGER trg_orders_status_change
AFTER UPDATE OF order_status ON orders
FOR EACH ROW
WHEN (OLD.order_status IS NOT NULL AND OLD.order_status != NEW.order_status)
BEGIN
    INSERT INTO order_status_history (
        order_id,
        old_status,
        new_status,
        notes
    ) VALUES (
        :NEW.order_id,
        :OLD.order_status,
        :NEW.order_status,
        'Status changed from ' || :OLD.order_status || ' to ' || :NEW.order_status
    );

    -- Auto-update shipped_date when status changes to SHIPPED
    IF :NEW.order_status = 'SHIPPED' AND :OLD.order_status != 'SHIPPED' THEN
        :NEW.shipped_date := CURRENT_TIMESTAMP;
    END IF;

    -- Auto-update delivered_date when status changes to DELIVERED
    IF :NEW.order_status = 'DELIVERED' AND :OLD.order_status != 'DELIVERED' THEN
        :NEW.delivered_date := CURRENT_TIMESTAMP;
    END IF;
END;
/

-- Trigger to ensure only one primary image per product
CREATE OR REPLACE TRIGGER trg_product_image_primary
BEFORE INSERT OR UPDATE OF is_primary ON product_images
FOR EACH ROW
WHEN (NEW.is_primary = '1')
BEGIN
    -- Set all other images for this product to non-primary
    UPDATE product_images
    SET is_primary = '0'
    WHERE product_id = :NEW.product_id
      AND image_id != NVL(:NEW.image_id, -1);
END;
/

-- Trigger to ensure only one default address per user per type
CREATE OR REPLACE TRIGGER trg_address_default
BEFORE INSERT OR UPDATE OF is_default ON addresses
FOR EACH ROW
WHEN (NEW.is_default = '1')
BEGIN
    -- Set all other addresses of same type for this user to non-default
    UPDATE addresses
    SET is_default = '0'
    WHERE user_id = :NEW.user_id
      AND address_type = :NEW.address_type
      AND address_id != NVL(:NEW.address_id, -1);
END;
/

-- Trigger to validate order item quantities against stock
CREATE OR REPLACE TRIGGER trg_order_items_stock_check
BEFORE INSERT ON order_items
FOR EACH ROW
DECLARE
    v_stock_qty NUMBER;
    v_product_name VARCHAR2(200);
BEGIN
    SELECT stock_quantity, name
    INTO v_stock_qty, v_product_name
    FROM products
    WHERE product_id = :NEW.product_id;

    IF v_stock_qty < :NEW.quantity THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Insufficient stock for product: ' || v_product_name ||
            '. Available: ' || v_stock_qty || ', Requested: ' || :NEW.quantity);
    END IF;
END;
/

-- Trigger to update product stock when order is placed
CREATE OR REPLACE TRIGGER trg_order_items_stock_update
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock_quantity = stock_quantity - :NEW.quantity
    WHERE product_id = :NEW.product_id;
END;
/

-- Trigger to restore stock when order is cancelled
CREATE OR REPLACE TRIGGER trg_order_cancel_restore_stock
AFTER UPDATE OF order_status ON orders
FOR EACH ROW
WHEN (NEW.order_status = 'CANCELLED' AND OLD.order_status != 'CANCELLED')
DECLARE
    CURSOR c_order_items IS
        SELECT product_id, quantity
        FROM order_items
        WHERE order_id = :NEW.order_id;
BEGIN
    FOR item IN c_order_items LOOP
        UPDATE products
        SET stock_quantity = stock_quantity + item.quantity
        WHERE product_id = item.product_id;
    END LOOP;
END;
/

COMMIT;
