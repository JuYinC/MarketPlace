-- ============================================================================
-- PL/SQL Packages for Organized Business Logic
-- ============================================================================
-- This script creates packages to group related functions and procedures
-- ============================================================================

-- ============================================================================
-- PACKAGE: ecommerce_utils
-- Contains utility functions used across the application
-- ============================================================================

CREATE OR REPLACE PACKAGE ecommerce_utils AS
    -- Calculate cart total for a user
    FUNCTION get_cart_total(p_user_id IN NUMBER) RETURN NUMBER;

    -- Calculate order total
    FUNCTION calculate_order_total(p_order_id IN NUMBER) RETURN NUMBER;

    -- Get product availability status
    FUNCTION is_product_available(p_product_id IN NUMBER, p_quantity IN NUMBER) RETURN VARCHAR2;

    -- Validate email format
    FUNCTION is_valid_email(p_email IN VARCHAR2) RETURN NUMBER;

    -- Generate SKU
    FUNCTION generate_sku(p_category_id IN NUMBER) RETURN VARCHAR2;

    -- Get order item count
    FUNCTION get_order_item_count(p_order_id IN NUMBER) RETURN NUMBER;

    -- Get user's total orders
    FUNCTION get_user_order_count(p_user_id IN NUMBER) RETURN NUMBER;

    -- Calculate discount (example for future enhancement)
    FUNCTION calculate_discount(p_amount IN NUMBER, p_discount_pct IN NUMBER) RETURN NUMBER;
END ecommerce_utils;
/

CREATE OR REPLACE PACKAGE BODY ecommerce_utils AS

    -- Calculate cart total for a user
    FUNCTION get_cart_total(p_user_id IN NUMBER) RETURN NUMBER IS
        v_total NUMBER(10, 2) := 0;
    BEGIN
        SELECT NVL(SUM(ci.quantity * ci.price), 0)
        INTO v_total
        FROM cart_items ci
        JOIN shopping_carts sc ON ci.cart_id = sc.cart_id
        WHERE sc.user_id = p_user_id;

        RETURN v_total;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END get_cart_total;

    -- Calculate order total
    FUNCTION calculate_order_total(p_order_id IN NUMBER) RETURN NUMBER IS
        v_total NUMBER(10, 2) := 0;
    BEGIN
        SELECT NVL(SUM(total_price), 0)
        INTO v_total
        FROM order_items
        WHERE order_id = p_order_id;

        RETURN v_total;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END calculate_order_total;

    -- Get product availability status
    FUNCTION is_product_available(p_product_id IN NUMBER, p_quantity IN NUMBER)
    RETURN VARCHAR2 IS
        v_stock NUMBER;
        v_is_active CHAR(1);
    BEGIN
        SELECT stock_quantity, is_active
        INTO v_stock, v_is_active
        FROM products
        WHERE product_id = p_product_id;

        IF v_is_active = '0' THEN
            RETURN 'INACTIVE';
        ELSIF v_stock = 0 THEN
            RETURN 'OUT_OF_STOCK';
        ELSIF v_stock < p_quantity THEN
            RETURN 'INSUFFICIENT_STOCK';
        ELSE
            RETURN 'AVAILABLE';
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 'NOT_FOUND';
        WHEN OTHERS THEN
            RETURN 'ERROR';
    END is_product_available;

    -- Validate email format
    FUNCTION is_valid_email(p_email IN VARCHAR2) RETURN NUMBER IS
    BEGIN
        IF REGEXP_LIKE(p_email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$') THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END is_valid_email;

    -- Generate SKU
    FUNCTION generate_sku(p_category_id IN NUMBER) RETURN VARCHAR2 IS
        v_category_name VARCHAR2(100);
        v_prefix VARCHAR2(3);
        v_seq_num NUMBER;
    BEGIN
        SELECT UPPER(SUBSTR(name, 1, 3))
        INTO v_prefix
        FROM categories
        WHERE category_id = p_category_id;

        SELECT product_seq.NEXTVAL INTO v_seq_num FROM dual;

        RETURN v_prefix || '-' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '-' || LPAD(v_seq_num, 5, '0');
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 'SKU-' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '-' || LPAD(product_seq.NEXTVAL, 5, '0');
    END generate_sku;

    -- Get order item count
    FUNCTION get_order_item_count(p_order_id IN NUMBER) RETURN NUMBER IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM order_items
        WHERE order_id = p_order_id;

        RETURN v_count;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END get_order_item_count;

    -- Get user's total orders
    FUNCTION get_user_order_count(p_user_id IN NUMBER) RETURN NUMBER IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM orders
        WHERE user_id = p_user_id
          AND order_status NOT IN ('CANCELLED');

        RETURN v_count;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END get_user_order_count;

    -- Calculate discount
    FUNCTION calculate_discount(p_amount IN NUMBER, p_discount_pct IN NUMBER)
    RETURN NUMBER IS
    BEGIN
        RETURN ROUND(p_amount * (p_discount_pct / 100), 2);
    END calculate_discount;

END ecommerce_utils;
/

-- ============================================================================
-- PACKAGE: order_management
-- Contains all order-related operations
-- ============================================================================

CREATE OR REPLACE PACKAGE order_management AS
    -- Process payment for order
    PROCEDURE process_payment(
        p_order_id IN NUMBER,
        p_payment_method IN VARCHAR2,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    );

    -- Confirm order
    PROCEDURE confirm_order(
        p_order_id IN NUMBER,
        p_confirmed_by IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    );

    -- Ship order
    PROCEDURE ship_order(
        p_order_id IN NUMBER,
        p_tracking_number IN VARCHAR2 DEFAULT NULL,
        p_shipped_by IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    );

    -- Deliver order
    PROCEDURE deliver_order(
        p_order_id IN NUMBER,
        p_delivered_by IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    );

    -- Get order details with items
    PROCEDURE get_order_details(
        p_order_id IN NUMBER,
        p_order_cursor OUT SYS_REFCURSOR,
        p_items_cursor OUT SYS_REFCURSOR
    );
END order_management;
/

CREATE OR REPLACE PACKAGE BODY order_management AS

    -- Process payment for order
    PROCEDURE process_payment(
        p_order_id IN NUMBER,
        p_payment_method IN VARCHAR2,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    ) IS
        v_current_status VARCHAR2(20);
    BEGIN
        p_success := 0;

        SELECT order_status INTO v_current_status
        FROM orders
        WHERE order_id = p_order_id;

        IF v_current_status != 'PENDING' THEN
            p_message := 'Order is not in PENDING status';
            RETURN;
        END IF;

        -- Simulate payment processing (in real app, integrate with payment gateway)
        UPDATE orders
        SET payment_status = 'COMPLETED',
            payment_method = p_payment_method
        WHERE order_id = p_order_id;

        p_success := 1;
        p_message := 'Payment processed successfully';
        COMMIT;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            p_message := 'Order not found';
        WHEN OTHERS THEN
            p_message := 'Error: ' || SQLERRM;
            ROLLBACK;
    END process_payment;

    -- Confirm order
    PROCEDURE confirm_order(
        p_order_id IN NUMBER,
        p_confirmed_by IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    ) IS
    BEGIN
        sp_update_order_status(
            p_order_id,
            'CONFIRMED',
            p_confirmed_by,
            'Order confirmed and ready for processing',
            p_success,
            p_message
        );
    END confirm_order;

    -- Ship order
    PROCEDURE ship_order(
        p_order_id IN NUMBER,
        p_tracking_number IN VARCHAR2,
        p_shipped_by IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    ) IS
    BEGIN
        sp_update_order_status(
            p_order_id,
            'SHIPPED',
            p_shipped_by,
            'Order shipped. Tracking: ' || NVL(p_tracking_number, 'N/A'),
            p_success,
            p_message
        );
    END ship_order;

    -- Deliver order
    PROCEDURE deliver_order(
        p_order_id IN NUMBER,
        p_delivered_by IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    ) IS
    BEGIN
        sp_update_order_status(
            p_order_id,
            'DELIVERED',
            p_delivered_by,
            'Order delivered successfully',
            p_success,
            p_message
        );
    END deliver_order;

    -- Get order details with items
    PROCEDURE get_order_details(
        p_order_id IN NUMBER,
        p_order_cursor OUT SYS_REFCURSOR,
        p_items_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        -- Get order header
        OPEN p_order_cursor FOR
            SELECT
                o.order_id,
                o.order_number,
                o.order_status,
                o.payment_status,
                o.total_amount,
                o.order_date,
                o.shipped_date,
                o.delivered_date,
                u.username,
                u.email,
                sa.street_address as ship_address,
                sa.city as ship_city,
                sa.state_province as ship_state,
                sa.postal_code as ship_postal,
                ba.street_address as bill_address,
                ba.city as bill_city,
                ba.state_province as bill_state,
                ba.postal_code as bill_postal
            FROM orders o
            JOIN users u ON o.user_id = u.user_id
            JOIN addresses sa ON o.shipping_address_id = sa.address_id
            JOIN addresses ba ON o.billing_address_id = ba.address_id
            WHERE o.order_id = p_order_id;

        -- Get order items
        OPEN p_items_cursor FOR
            SELECT
                oi.order_item_id,
                oi.product_id,
                p.name as product_name,
                p.sku,
                oi.quantity,
                oi.unit_price,
                oi.total_price
            FROM order_items oi
            JOIN products p ON oi.product_id = p.product_id
            WHERE oi.order_id = p_order_id;
    END get_order_details;

END order_management;
/

-- ============================================================================
-- PACKAGE: product_management
-- Contains product-related operations
-- ============================================================================

CREATE OR REPLACE PACKAGE product_management AS
    -- Add new product
    PROCEDURE add_product(
        p_category_id IN NUMBER,
        p_name IN VARCHAR2,
        p_description IN VARCHAR2,
        p_price IN NUMBER,
        p_stock_quantity IN NUMBER,
        p_sku IN VARCHAR2 DEFAULT NULL,
        p_product_id OUT NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    );

    -- Update product
    PROCEDURE update_product(
        p_product_id IN NUMBER,
        p_name IN VARCHAR2 DEFAULT NULL,
        p_description IN VARCHAR2 DEFAULT NULL,
        p_price IN NUMBER DEFAULT NULL,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    );

    -- Deactivate product
    PROCEDURE deactivate_product(
        p_product_id IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    );

    -- Search products
    PROCEDURE search_products(
        p_search_term IN VARCHAR2,
        p_category_id IN NUMBER DEFAULT NULL,
        p_cursor OUT SYS_REFCURSOR
    );
END product_management;
/

CREATE OR REPLACE PACKAGE BODY product_management AS

    -- Add new product
    PROCEDURE add_product(
        p_category_id IN NUMBER,
        p_name IN VARCHAR2,
        p_description IN VARCHAR2,
        p_price IN NUMBER,
        p_stock_quantity IN NUMBER,
        p_sku IN VARCHAR2,
        p_product_id OUT NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    ) IS
        v_sku VARCHAR2(50);
    BEGIN
        p_success := 0;

        -- Generate SKU if not provided
        v_sku := NVL(p_sku, ecommerce_utils.generate_sku(p_category_id));

        INSERT INTO products (
            category_id,
            name,
            description,
            price,
            stock_quantity,
            sku
        ) VALUES (
            p_category_id,
            p_name,
            p_description,
            p_price,
            p_stock_quantity,
            v_sku
        ) RETURNING product_id INTO p_product_id;

        p_success := 1;
        p_message := 'Product added successfully';
        COMMIT;

    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            p_message := 'SKU already exists';
            ROLLBACK;
        WHEN OTHERS THEN
            p_message := 'Error: ' || SQLERRM;
            ROLLBACK;
    END add_product;

    -- Update product
    PROCEDURE update_product(
        p_product_id IN NUMBER,
        p_name IN VARCHAR2,
        p_description IN VARCHAR2,
        p_price IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    ) IS
    BEGIN
        p_success := 0;

        UPDATE products
        SET name = NVL(p_name, name),
            description = NVL(p_description, description),
            price = NVL(p_price, price)
        WHERE product_id = p_product_id;

        IF SQL%ROWCOUNT = 0 THEN
            p_message := 'Product not found';
            RETURN;
        END IF;

        p_success := 1;
        p_message := 'Product updated successfully';
        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            p_message := 'Error: ' || SQLERRM;
            ROLLBACK;
    END update_product;

    -- Deactivate product
    PROCEDURE deactivate_product(
        p_product_id IN NUMBER,
        p_success OUT NUMBER,
        p_message OUT VARCHAR2
    ) IS
    BEGIN
        UPDATE products
        SET is_active = '0'
        WHERE product_id = p_product_id;

        IF SQL%ROWCOUNT = 0 THEN
            p_success := 0;
            p_message := 'Product not found';
        ELSE
            p_success := 1;
            p_message := 'Product deactivated successfully';
            COMMIT;
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            p_success := 0;
            p_message := 'Error: ' || SQLERRM;
            ROLLBACK;
    END deactivate_product;

    -- Search products
    PROCEDURE search_products(
        p_search_term IN VARCHAR2,
        p_category_id IN NUMBER,
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        IF p_category_id IS NOT NULL THEN
            OPEN p_cursor FOR
                SELECT
                    product_id,
                    name,
                    description,
                    price,
                    stock_quantity,
                    sku
                FROM products
                WHERE is_active = '1'
                  AND category_id = p_category_id
                  AND (UPPER(name) LIKE '%' || UPPER(p_search_term) || '%'
                       OR UPPER(description) LIKE '%' || UPPER(p_search_term) || '%')
                ORDER BY name;
        ELSE
            OPEN p_cursor FOR
                SELECT
                    product_id,
                    name,
                    description,
                    price,
                    stock_quantity,
                    sku
                FROM products
                WHERE is_active = '1'
                  AND (UPPER(name) LIKE '%' || UPPER(p_search_term) || '%'
                       OR UPPER(description) LIKE '%' || UPPER(p_search_term) || '%')
                ORDER BY name;
        END IF;
    END search_products;

END product_management;
/

COMMIT;
