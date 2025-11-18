-- ============================================================================
-- Stored Procedures for Business Operations
-- ============================================================================
-- This script creates stored procedures for complex business logic
-- ============================================================================

-- ============================================================================
-- SHOPPING CART PROCEDURES
-- ============================================================================

-- Procedure to add item to cart or update quantity if already exists
CREATE OR REPLACE PROCEDURE sp_add_to_cart (
    p_user_id       IN NUMBER,
    p_product_id    IN NUMBER,
    p_quantity      IN NUMBER,
    p_success       OUT NUMBER,
    p_message       OUT VARCHAR2
) AS
    v_cart_id       NUMBER;
    v_cart_item_id  NUMBER;
    v_current_price NUMBER(10, 2);
    v_stock_qty     NUMBER;
    v_product_name  VARCHAR2(200);
BEGIN
    -- Initialize output
    p_success := 0;
    p_message := '';

    -- Get or create shopping cart for user
    BEGIN
        SELECT cart_id INTO v_cart_id
        FROM shopping_carts
        WHERE user_id = p_user_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            INSERT INTO shopping_carts (user_id)
            VALUES (p_user_id)
            RETURNING cart_id INTO v_cart_id;
    END;

    -- Get current product price and stock
    SELECT price, stock_quantity, name
    INTO v_current_price, v_stock_qty, v_product_name
    FROM products
    WHERE product_id = p_product_id
      AND is_active = '1';

    -- Check if sufficient stock
    IF v_stock_qty < p_quantity THEN
        p_message := 'Insufficient stock. Available: ' || v_stock_qty;
        RETURN;
    END IF;

    -- Check if item already in cart
    BEGIN
        SELECT cart_item_id INTO v_cart_item_id
        FROM cart_items
        WHERE cart_id = v_cart_id
          AND product_id = p_product_id;

        -- Update existing cart item
        UPDATE cart_items
        SET quantity = quantity + p_quantity,
            price = v_current_price,
            updated_at = CURRENT_TIMESTAMP
        WHERE cart_item_id = v_cart_item_id;

        p_message := 'Cart updated successfully';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            -- Insert new cart item
            INSERT INTO cart_items (cart_id, product_id, quantity, price)
            VALUES (v_cart_id, p_product_id, p_quantity, v_current_price);

            p_message := 'Item added to cart successfully';
    END;

    p_success := 1;
    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_message := 'Product not found or inactive';
        ROLLBACK;
    WHEN OTHERS THEN
        p_message := 'Error: ' || SQLERRM;
        ROLLBACK;
END sp_add_to_cart;
/

-- Procedure to update cart item quantity
CREATE OR REPLACE PROCEDURE sp_update_cart_item (
    p_cart_item_id  IN NUMBER,
    p_quantity      IN NUMBER,
    p_success       OUT NUMBER,
    p_message       OUT VARCHAR2
) AS
    v_stock_qty NUMBER;
    v_product_id NUMBER;
BEGIN
    p_success := 0;

    -- Get product_id
    SELECT product_id INTO v_product_id
    FROM cart_items
    WHERE cart_item_id = p_cart_item_id;

    -- Check stock
    SELECT stock_quantity INTO v_stock_qty
    FROM products
    WHERE product_id = v_product_id;

    IF v_stock_qty < p_quantity THEN
        p_message := 'Insufficient stock. Available: ' || v_stock_qty;
        RETURN;
    END IF;

    -- Update quantity
    UPDATE cart_items
    SET quantity = p_quantity
    WHERE cart_item_id = p_cart_item_id;

    p_success := 1;
    p_message := 'Cart item updated successfully';
    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_message := 'Cart item not found';
    WHEN OTHERS THEN
        p_message := 'Error: ' || SQLERRM;
        ROLLBACK;
END sp_update_cart_item;
/

-- Procedure to clear cart
CREATE OR REPLACE PROCEDURE sp_clear_cart (
    p_user_id   IN NUMBER,
    p_success   OUT NUMBER,
    p_message   OUT VARCHAR2
) AS
    v_cart_id NUMBER;
BEGIN
    SELECT cart_id INTO v_cart_id
    FROM shopping_carts
    WHERE user_id = p_user_id;

    DELETE FROM cart_items
    WHERE cart_id = v_cart_id;

    p_success := 1;
    p_message := 'Cart cleared successfully';
    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_success := 1;
        p_message := 'No cart found';
    WHEN OTHERS THEN
        p_success := 0;
        p_message := 'Error: ' || SQLERRM;
        ROLLBACK;
END sp_clear_cart;
/

-- ============================================================================
-- ORDER PROCESSING PROCEDURES
-- ============================================================================

-- Procedure to create order from cart
CREATE OR REPLACE PROCEDURE sp_create_order (
    p_user_id           IN NUMBER,
    p_shipping_addr_id  IN NUMBER,
    p_billing_addr_id   IN NUMBER,
    p_payment_method    IN VARCHAR2,
    p_order_id          OUT NUMBER,
    p_success           OUT NUMBER,
    p_message           OUT VARCHAR2
) AS
    v_cart_id       NUMBER;
    v_total_amount  NUMBER(10, 2) := 0;
    v_item_count    NUMBER := 0;

    CURSOR c_cart_items IS
        SELECT ci.product_id, ci.quantity, ci.price,
               p.stock_quantity, p.name as product_name
        FROM cart_items ci
        JOIN products p ON ci.product_id = p.product_id
        WHERE ci.cart_id = v_cart_id;
BEGIN
    p_success := 0;
    p_order_id := NULL;

    -- Get user's cart
    SELECT cart_id INTO v_cart_id
    FROM shopping_carts
    WHERE user_id = p_user_id;

    -- Count items in cart
    SELECT COUNT(*) INTO v_item_count
    FROM cart_items
    WHERE cart_id = v_cart_id;

    IF v_item_count = 0 THEN
        p_message := 'Cart is empty';
        RETURN;
    END IF;

    -- Validate all items have sufficient stock and calculate total
    FOR item IN c_cart_items LOOP
        IF item.stock_quantity < item.quantity THEN
            p_message := 'Insufficient stock for: ' || item.product_name;
            ROLLBACK;
            RETURN;
        END IF;
        v_total_amount := v_total_amount + (item.quantity * item.price);
    END LOOP;

    -- Create order
    INSERT INTO orders (
        user_id,
        total_amount,
        shipping_address_id,
        billing_address_id,
        payment_method,
        order_status,
        payment_status
    ) VALUES (
        p_user_id,
        v_total_amount,
        p_shipping_addr_id,
        p_billing_addr_id,
        p_payment_method,
        'PENDING',
        'PENDING'
    ) RETURNING order_id INTO p_order_id;

    -- Create order items from cart items
    FOR item IN c_cart_items LOOP
        INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price
        ) VALUES (
            p_order_id,
            item.product_id,
            item.quantity,
            item.price
        );
    END LOOP;

    -- Clear cart after successful order
    DELETE FROM cart_items WHERE cart_id = v_cart_id;

    p_success := 1;
    p_message := 'Order created successfully';
    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_message := 'Cart not found';
        ROLLBACK;
    WHEN OTHERS THEN
        p_message := 'Error creating order: ' || SQLERRM;
        ROLLBACK;
END sp_create_order;
/

-- Procedure to update order status
CREATE OR REPLACE PROCEDURE sp_update_order_status (
    p_order_id      IN NUMBER,
    p_new_status    IN VARCHAR2,
    p_changed_by    IN NUMBER,
    p_notes         IN VARCHAR2 DEFAULT NULL,
    p_success       OUT NUMBER,
    p_message       OUT VARCHAR2
) AS
    v_current_status VARCHAR2(20);
BEGIN
    p_success := 0;

    -- Get current status
    SELECT order_status INTO v_current_status
    FROM orders
    WHERE order_id = p_order_id;

    -- Validate status transition
    IF v_current_status = 'CANCELLED' THEN
        p_message := 'Cannot update cancelled order';
        RETURN;
    END IF;

    IF v_current_status = 'DELIVERED' AND p_new_status != 'DELIVERED' THEN
        p_message := 'Cannot change status of delivered order';
        RETURN;
    END IF;

    -- Update order status
    UPDATE orders
    SET order_status = p_new_status
    WHERE order_id = p_order_id;

    -- Record status change in history
    INSERT INTO order_status_history (
        order_id,
        old_status,
        new_status,
        changed_by,
        notes
    ) VALUES (
        p_order_id,
        v_current_status,
        p_new_status,
        p_changed_by,
        p_notes
    );

    p_success := 1;
    p_message := 'Order status updated successfully';
    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_message := 'Order not found';
    WHEN OTHERS THEN
        p_message := 'Error: ' || SQLERRM;
        ROLLBACK;
END sp_update_order_status;
/

-- Procedure to cancel order
CREATE OR REPLACE PROCEDURE sp_cancel_order (
    p_order_id      IN NUMBER,
    p_user_id       IN NUMBER,
    p_reason        IN VARCHAR2 DEFAULT NULL,
    p_success       OUT NUMBER,
    p_message       OUT VARCHAR2
) AS
    v_current_status VARCHAR2(20);
    v_order_user_id NUMBER;
BEGIN
    p_success := 0;

    -- Validate order belongs to user
    SELECT order_status, user_id
    INTO v_current_status, v_order_user_id
    FROM orders
    WHERE order_id = p_order_id;

    IF v_order_user_id != p_user_id THEN
        p_message := 'Unauthorized: Order does not belong to user';
        RETURN;
    END IF;

    -- Check if order can be cancelled
    IF v_current_status IN ('SHIPPED', 'DELIVERED', 'CANCELLED') THEN
        p_message := 'Cannot cancel order in ' || v_current_status || ' status';
        RETURN;
    END IF;

    -- Update order status to CANCELLED (trigger will restore stock)
    UPDATE orders
    SET order_status = 'CANCELLED'
    WHERE order_id = p_order_id;

    -- Record cancellation
    INSERT INTO order_status_history (
        order_id,
        old_status,
        new_status,
        changed_by,
        notes
    ) VALUES (
        p_order_id,
        v_current_status,
        'CANCELLED',
        p_user_id,
        'Cancelled by customer. Reason: ' || NVL(p_reason, 'Not provided')
    );

    p_success := 1;
    p_message := 'Order cancelled successfully';
    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_message := 'Order not found';
    WHEN OTHERS THEN
        p_message := 'Error: ' || SQLERRM;
        ROLLBACK;
END sp_cancel_order;
/

-- ============================================================================
-- INVENTORY MANAGEMENT PROCEDURES
-- ============================================================================

-- Procedure to update product stock
CREATE OR REPLACE PROCEDURE sp_update_product_stock (
    p_product_id    IN NUMBER,
    p_quantity      IN NUMBER,
    p_operation     IN VARCHAR2, -- 'ADD' or 'SUBTRACT'
    p_success       OUT NUMBER,
    p_message       OUT VARCHAR2
) AS
    v_current_stock NUMBER;
BEGIN
    p_success := 0;

    SELECT stock_quantity INTO v_current_stock
    FROM products
    WHERE product_id = p_product_id;

    IF p_operation = 'ADD' THEN
        UPDATE products
        SET stock_quantity = stock_quantity + p_quantity
        WHERE product_id = p_product_id;
    ELSIF p_operation = 'SUBTRACT' THEN
        IF v_current_stock < p_quantity THEN
            p_message := 'Insufficient stock. Available: ' || v_current_stock;
            RETURN;
        END IF;

        UPDATE products
        SET stock_quantity = stock_quantity - p_quantity
        WHERE product_id = p_product_id;
    ELSE
        p_message := 'Invalid operation. Use ADD or SUBTRACT';
        RETURN;
    END IF;

    p_success := 1;
    p_message := 'Stock updated successfully';
    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_message := 'Product not found';
    WHEN OTHERS THEN
        p_message := 'Error: ' || SQLERRM;
        ROLLBACK;
END sp_update_product_stock;
/

-- Procedure to check and alert low stock products
CREATE OR REPLACE PROCEDURE sp_get_low_stock_products (
    p_threshold     IN NUMBER DEFAULT 10,
    p_cursor        OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_cursor FOR
        SELECT
            product_id,
            name,
            sku,
            stock_quantity,
            price
        FROM products
        WHERE stock_quantity < p_threshold
          AND is_active = '1'
        ORDER BY stock_quantity ASC;
END sp_get_low_stock_products;
/

-- ============================================================================
-- REPORTING PROCEDURES
-- ============================================================================

-- Procedure to get sales summary for a date range
CREATE OR REPLACE PROCEDURE sp_get_sales_summary (
    p_start_date    IN DATE,
    p_end_date      IN DATE,
    p_cursor        OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_cursor FOR
        SELECT
            TO_CHAR(order_date, 'YYYY-MM-DD') as order_date,
            COUNT(order_id) as total_orders,
            SUM(total_amount) as total_revenue,
            AVG(total_amount) as avg_order_value,
            COUNT(DISTINCT user_id) as unique_customers
        FROM orders
        WHERE order_date BETWEEN p_start_date AND p_end_date
          AND order_status NOT IN ('CANCELLED')
        GROUP BY TO_CHAR(order_date, 'YYYY-MM-DD')
        ORDER BY order_date DESC;
END sp_get_sales_summary;
/

-- Procedure to get top selling products
CREATE OR REPLACE PROCEDURE sp_get_top_products (
    p_limit         IN NUMBER DEFAULT 10,
    p_start_date    IN DATE DEFAULT NULL,
    p_end_date      IN DATE DEFAULT NULL,
    p_cursor        OUT SYS_REFCURSOR
) AS
    v_start_date DATE;
    v_end_date DATE;
BEGIN
    v_start_date := NVL(p_start_date, ADD_MONTHS(SYSDATE, -1));
    v_end_date := NVL(p_end_date, SYSDATE);

    OPEN p_cursor FOR
        SELECT
            p.product_id,
            p.name,
            p.sku,
            COUNT(oi.order_item_id) as times_ordered,
            SUM(oi.quantity) as total_quantity_sold,
            SUM(oi.total_price) as total_revenue
        FROM products p
        JOIN order_items oi ON p.product_id = oi.product_id
        JOIN orders o ON oi.order_id = o.order_id
        WHERE o.order_date BETWEEN v_start_date AND v_end_date
          AND o.order_status NOT IN ('CANCELLED')
        GROUP BY p.product_id, p.name, p.sku
        ORDER BY total_quantity_sold DESC
        FETCH FIRST p_limit ROWS ONLY;
END sp_get_top_products;
/

COMMIT;
