# E-Commerce Database Setup Guide

This directory contains all Oracle Database scripts for the e-commerce platform.

## Overview

The database is designed with best practices for Oracle Database, featuring:
- Normalized schema with proper constraints
- Sequences for auto-increment IDs
- Comprehensive indexes for performance
- PL/SQL triggers for business logic automation
- Stored procedures for complex operations
- Packages for organized code structure

## Files Overview

| File | Description |
|------|-------------|
| `01_schema.sql` | Core database schema (tables, sequences, indexes, constraints) |
| `02_triggers.sql` | Triggers for auto-increment, timestamps, and business rules |
| `03_procedures.sql` | Stored procedures for cart, orders, inventory, and reporting |
| `04_packages.sql` | PL/SQL packages (ecommerce_utils, order_management, product_management) |
| `05_sample_data.sql` | Sample data for development and testing |

## Installation Order

Execute the scripts in the following order:

```sql
-- 1. Create schema (tables, sequences, indexes)
@01_schema.sql

-- 2. Create triggers
@02_triggers.sql

-- 3. Create stored procedures
@03_procedures.sql

-- 4. Create packages
@04_packages.sql

-- 5. (Optional) Load sample data
@05_sample_data.sql
```

## Oracle Database Free Setup

### Using Docker (Recommended)

```bash
# Pull Oracle Database Free image
docker pull container-registry.oracle.com/database/free:latest

# Run Oracle Database Free
docker run -d \
  --name oracle-db-free \
  -p 1521:1521 \
  -e ORACLE_PWD=YourStrongPassword123 \
  container-registry.oracle.com/database/free:latest

# Wait for database to be ready (check logs)
docker logs -f oracle-db-free

# Connect to the database
sqlplus system/YourStrongPassword123@localhost:1521/FREEPDB1
```

### Manual Installation

1. Download Oracle Database Free from [oracle.com](https://www.oracle.com/database/free/)
2. Install following the official documentation
3. Create a user for the application:

```sql
-- Connect as SYSTEM or SYS
CREATE USER ecommerce_user IDENTIFIED BY your_password
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP
  QUOTA UNLIMITED ON USERS;

GRANT CONNECT, RESOURCE, CREATE VIEW, CREATE SEQUENCE TO ecommerce_user;

-- Connect as ecommerce_user and run the scripts
CONN ecommerce_user/your_password@FREEPDB1
```

## Database Schema

### Main Tables

- **users** - User accounts and authentication
- **categories** - Product categories (hierarchical)
- **products** - Product catalog
- **product_images** - Product image URLs
- **addresses** - User shipping/billing addresses
- **shopping_carts** - Active shopping carts
- **cart_items** - Items in shopping carts
- **orders** - Customer orders
- **order_items** - Order line items
- **order_status_history** - Order status change audit trail

### Key Features

#### Sequences
All tables use Oracle sequences for auto-increment primary keys:
- `user_seq`, `product_seq`, `order_seq`, etc.

#### Triggers
- **Auto-increment**: Automatically populate IDs from sequences
- **Timestamps**: Auto-update created_at and updated_at
- **Stock validation**: Check inventory before adding to cart/order
- **Stock updates**: Automatically adjust inventory on order placement/cancellation
- **Order history**: Log all order status changes
- **Constraints**: Enforce business rules (e.g., one primary image per product)

#### Stored Procedures

**Cart Management:**
- `sp_add_to_cart` - Add/update items in cart
- `sp_update_cart_item` - Update cart item quantity
- `sp_clear_cart` - Clear all cart items

**Order Processing:**
- `sp_create_order` - Create order from cart
- `sp_update_order_status` - Update order status with validation
- `sp_cancel_order` - Cancel order and restore stock

**Inventory:**
- `sp_update_product_stock` - Add/subtract stock
- `sp_get_low_stock_products` - Find products below threshold

**Reporting:**
- `sp_get_sales_summary` - Sales analytics by date range
- `sp_get_top_products` - Top selling products

#### Packages

**ecommerce_utils:**
- Utility functions (cart totals, product availability, email validation, etc.)

**order_management:**
- Order lifecycle operations (payment, confirmation, shipping, delivery)

**product_management:**
- Product CRUD operations with business logic

## Usage Examples

### Add Item to Cart

```sql
DECLARE
    v_success NUMBER;
    v_message VARCHAR2(500);
BEGIN
    sp_add_to_cart(
        p_user_id => 1,
        p_product_id => 5,
        p_quantity => 2,
        p_success => v_success,
        p_message => v_message
    );

    DBMS_OUTPUT.PUT_LINE('Success: ' || v_success);
    DBMS_OUTPUT.PUT_LINE('Message: ' || v_message);
END;
/
```

### Create Order

```sql
DECLARE
    v_order_id NUMBER;
    v_success NUMBER;
    v_message VARCHAR2(500);
BEGIN
    sp_create_order(
        p_user_id => 1,
        p_shipping_addr_id => 1,
        p_billing_addr_id => 1,
        p_payment_method => 'CREDIT_CARD',
        p_order_id => v_order_id,
        p_success => v_success,
        p_message => v_message
    );

    DBMS_OUTPUT.PUT_LINE('Order ID: ' || v_order_id);
    DBMS_OUTPUT.PUT_LINE('Message: ' || v_message);
END;
/
```

### Get Cart Total

```sql
SELECT ecommerce_utils.get_cart_total(1) as cart_total FROM dual;
```

### Search Products

```sql
DECLARE
    v_cursor SYS_REFCURSOR;
    v_product_id NUMBER;
    v_name VARCHAR2(200);
    v_price NUMBER;
BEGIN
    product_management.search_products(
        p_search_term => 'laptop',
        p_category_id => NULL,
        p_cursor => v_cursor
    );

    LOOP
        FETCH v_cursor INTO v_product_id, v_name, v_price;
        EXIT WHEN v_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_name || ': $' || v_price);
    END LOOP;
    CLOSE v_cursor;
END;
/
```

## Connection String for Spring Boot

```properties
spring.datasource.url=jdbc:oracle:thin:@localhost:1521:FREEPDB1
spring.datasource.username=ecommerce_user
spring.datasource.password=your_password
spring.datasource.driver-class-name=oracle.jdbc.OracleDriver
```

## Testing

After loading sample data, test user credentials:
- **Username**: admin, john.doe, jane.smith
- **Password**: password123 (BCrypt hashed)

## Maintenance

### Check Low Stock
```sql
DECLARE
    v_cursor SYS_REFCURSOR;
BEGIN
    sp_get_low_stock_products(10, v_cursor);
END;
/
```

### View Order History
```sql
SELECT * FROM order_status_history ORDER BY changed_at DESC;
```

### Sales Summary
```sql
DECLARE
    v_cursor SYS_REFCURSOR;
BEGIN
    sp_get_sales_summary(
        SYSDATE - 30,
        SYSDATE,
        v_cursor
    );
END;
/
```

## Performance Considerations

- All foreign keys are indexed
- Composite unique indexes on frequently joined columns
- Check constraints for data validation
- Proper data types and sizes to minimize storage

## Security

- Passwords stored as BCrypt hashes (handled by Spring Security)
- Input validation in stored procedures
- Proper user permissions and grants
- No sensitive data in plain text

## Next Steps

After setting up the database:
1. Configure Spring Boot datasource
2. Create JPA entities matching the schema
3. Implement repositories calling PL/SQL procedures
4. Build REST API controllers
