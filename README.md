# E-Commerce Platform - Portfolio Project

A full-stack e-commerce web application built with **Spring Boot**, **Oracle Database**, and **React**. This project demonstrates practical skills in enterprise Java development, PL/SQL programming, and modern frontend development.

## 🎯 Project Overview

This is a production-ready e-commerce platform designed to showcase:
- **Backend**: RESTful API with Spring Boot 3.x
- **Database**: Oracle Database Free with extensive PL/SQL usage
- **Frontend**: Modern React application
- **Security**: JWT-based authentication
- **Architecture**: Clean, layered architecture with best practices

## ✨ Key Features

### Customer Features
- 🔐 User registration and authentication
- 🛍️ Browse products by categories
- 🔍 Search and filter products
- 🛒 Shopping cart management
- 📦 Order placement and tracking
- 👤 Profile management
- 📍 Multiple shipping addresses

### Admin Features
- ➕ Product CRUD operations
- 📊 Sales dashboard
- 📈 Inventory management
- 👥 Order management
- 📉 Low stock alerts

### Technical Highlights
- **Oracle PL/SQL**: Stored procedures, triggers, packages, and functions
- **Spring Security**: JWT authentication and role-based authorization
- **Connection Pooling**: Optimized database connections with HikariCP
- **DTO Pattern**: Clean separation between entities and API models
- **Exception Handling**: Global exception handling with meaningful error messages
- **API Documentation**: Interactive Swagger UI
- **Validation**: Comprehensive input validation
- **Logging**: Structured logging for debugging and monitoring

## 🏗️ Architecture

```
┌─────────────────┐
│   React UI      │
│   (Port 3000)   │
└────────┬────────┘
         │ REST API
         │ (JSON)
┌────────▼────────┐
│  Spring Boot    │
│   (Port 8080)   │
│                 │
│  ┌───────────┐  │
│  │Controllers│  │
│  └─────┬─────┘  │
│        │        │
│  ┌─────▼─────┐  │
│  │ Services  │  │
│  └─────┬─────┘  │
│        │        │
│  ┌─────▼─────┐  │
│  │Repository │  │
│  │   +JPA    │  │
│  └─────┬─────┘  │
└────────┼────────┘
         │ JDBC
┌────────▼────────┐
│  Oracle DB      │
│  ┌───────────┐  │
│  │  Tables   │  │
│  │  Triggers │  │
│  │Procedures │  │
│  │ Packages  │  │
│  └───────────┘  │
└─────────────────┘
```

## 📁 Project Structure

```
MarketPlace/
├── database/                 # Oracle database scripts
│   ├── 01_schema.sql        # Tables, sequences, indexes
│   ├── 02_triggers.sql      # Triggers for business logic
│   ├── 03_procedures.sql    # Stored procedures
│   ├── 04_packages.sql      # PL/SQL packages
│   ├── 05_sample_data.sql   # Test data
│   └── README.md
├── backend/                  # Spring Boot application
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/ecommerce/
│   │   │   │   ├── config/
│   │   │   │   ├── controller/
│   │   │   │   ├── dto/
│   │   │   │   ├── exception/
│   │   │   │   ├── model/
│   │   │   │   ├── repository/
│   │   │   │   ├── security/
│   │   │   │   └── service/
│   │   │   └── resources/
│   │   │       ├── application.yml
│   │   │       └── application-dev.yml
│   │   └── test/
│   └── pom.xml
├── frontend/                 # React application (to be created)
├── IMPLEMENTATION_GUIDE.md   # Detailed implementation guide
└── README.md                 # This file
```

## 🚀 Quick Start

### Prerequisites

- **Java 17** or later
- **Maven 3.8+**
- **Oracle Database Free** (23c)
- **Node.js 18+** and **npm** (for frontend)
- **Docker** (optional, for Oracle Database)

### Step 1: Setup Oracle Database

#### Option A: Using Docker (Recommended)

```bash
# Pull Oracle Database Free image
docker pull container-registry.oracle.com/database/free:latest

# Run Oracle Database
docker run -d \
  --name oracle-db-free \
  -p 1521:1521 \
  -e ORACLE_PWD=YourStrongPassword123 \
  container-registry.oracle.com/database/free:latest

# Wait for database to be ready (check logs)
docker logs -f oracle-db-free
```

#### Option B: Manual Installation

Download and install from [Oracle Database Free](https://www.oracle.com/database/free/)

### Step 2: Initialize Database

```bash
# Connect to Oracle
sqlplus system/YourStrongPassword123@localhost:1521/FREEPDB1

# Create application user
CREATE USER ecommerce_user IDENTIFIED BY your_password
  DEFAULT TABLESPACE USERS
  QUOTA UNLIMITED ON USERS;

GRANT CONNECT, RESOURCE, CREATE VIEW, CREATE SEQUENCE TO ecommerce_user;

# Connect as application user
CONN ecommerce_user/your_password@localhost:1521/FREEPDB1

# Run database scripts in order
@database/01_schema.sql
@database/02_triggers.sql
@database/03_procedures.sql
@database/04_packages.sql
@database/05_sample_data.sql
```

### Step 3: Configure Backend

Edit `backend/src/main/resources/application.yml`:

```yaml
spring:
  datasource:
    url: jdbc:oracle:thin:@localhost:1521:FREEPDB1
    username: ecommerce_user
    password: your_password  # Change this!
```

### Step 4: Run Backend

```bash
cd backend
mvn clean install
mvn spring-boot:run
```

Backend will start on http://localhost:8080/api

### Step 5: Access Swagger UI

Open http://localhost:8080/api/swagger-ui.html to explore the API

### Step 6: Test with Sample Data

**Test Credentials:**
- **Admin**:
  - Username: `admin`
  - Password: `password123`
- **Customer**:
  - Username: `john.doe`
  - Password: `password123`

## 📚 API Documentation

Once the backend is running, access:

- **Swagger UI**: http://localhost:8080/api/swagger-ui.html
- **API Docs**: http://localhost:8080/api/v3/api-docs

### Main Endpoints

#### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login and get JWT token

#### Products
- `GET /api/products` - Get all products (paginated)
- `GET /api/products/{id}` - Get product details
- `GET /api/products/search?q={query}` - Search products
- `POST /api/products` - Create product (Admin only)
- `PUT /api/products/{id}` - Update product (Admin only)
- `DELETE /api/products/{id}` - Delete product (Admin only)

#### Categories
- `GET /api/categories` - Get all categories
- `GET /api/categories/{id}/products` - Get products by category

#### Shopping Cart
- `GET /api/cart` - Get current user's cart
- `POST /api/cart/items` - Add item to cart
- `PUT /api/cart/items/{id}` - Update cart item quantity
- `DELETE /api/cart/items/{id}` - Remove item from cart
- `DELETE /api/cart` - Clear cart

#### Orders
- `POST /api/orders` - Create order from cart
- `GET /api/orders` - Get user's orders
- `GET /api/orders/{id}` - Get order details
- `PUT /api/orders/{id}/cancel` - Cancel order

## 🛠️ Technology Stack

### Backend
- **Framework**: Spring Boot 3.2.0
- **Language**: Java 17
- **ORM**: Spring Data JPA (Hibernate)
- **Security**: Spring Security + JWT
- **Database**: Oracle Database Free 23c
- **Build Tool**: Maven
- **API Documentation**: SpringDoc OpenAPI (Swagger)
- **Validation**: Jakarta Validation
- **Logging**: SLF4J + Logback

### Database
- **Oracle Database Free 23c**
- **PL/SQL**: Stored Procedures, Triggers, Packages
- **Sequences**: For ID generation
- **Indexes**: For performance optimization
- **Constraints**: Foreign keys, unique, check constraints

### Frontend (To Be Implemented)
- **Framework**: React 18
- **State Management**: React Context / Redux
- **HTTP Client**: Axios
- **UI Framework**: Material-UI / Tailwind CSS
- **Routing**: React Router
- **Build Tool**: Vite

## 🧪 Testing

### Backend Tests

```bash
cd backend
mvn test
```

### Integration Tests

```bash
mvn verify
```

## 📖 Documentation

- **[Implementation Guide](IMPLEMENTATION_GUIDE.md)** - Detailed step-by-step implementation guide
- **[Database README](database/README.md)** - Database schema and PL/SQL documentation
- **Swagger UI** - Interactive API documentation (run app and visit `/api/swagger-ui.html`)

## 🔒 Security Features

- **Password Hashing**: BCrypt encryption
- **JWT Authentication**: Secure token-based auth
- **CORS Configuration**: Controlled cross-origin access
- **SQL Injection Prevention**: Parameterized queries
- **Input Validation**: Comprehensive validation rules
- **Role-Based Access**: Admin vs Customer permissions

## 🌟 Oracle/PL-SQL Highlights

This project extensively demonstrates Oracle Database features:

### Stored Procedures
- `sp_add_to_cart` - Add items to shopping cart
- `sp_create_order` - Create order from cart
- `sp_update_order_status` - Update order status
- `sp_cancel_order` - Cancel order and restore stock
- `sp_update_product_stock` - Inventory management

### Triggers
- Auto-increment IDs using sequences
- Automatic timestamp updates
- Stock validation before cart/order operations
- Automatic stock updates on order placement
- Order status change tracking
- Constraint enforcement (primary images, default addresses)

### Packages
- `ecommerce_utils` - Utility functions
- `order_management` - Order lifecycle operations
- `product_management` - Product CRUD operations

### Functions
- `get_cart_total` - Calculate cart total
- `calculate_order_total` - Calculate order total
- `is_product_available` - Check product availability

## 🚧 Future Enhancements

- [ ] Payment gateway integration (Stripe/PayPal)
- [ ] Email notifications
- [ ] Product reviews and ratings
- [ ] Wishlist functionality
- [ ] Discount codes and promotions
- [ ] Advanced search with filters
- [ ] Product recommendations
- [ ] Admin analytics dashboard
- [ ] Multi-language support
- [ ] Mobile app (React Native)

## 📝 License

This is a portfolio project for educational purposes.

## 👤 Author

Built as a portfolio project to demonstrate:
- Enterprise Java development with Spring Boot
- Oracle Database and PL/SQL expertise
- RESTful API design
- Modern full-stack development skills
- Clean code and best practices

## 🤝 Contributing

This is a personal portfolio project, but suggestions and feedback are welcome!

## 📧 Contact

For questions or opportunities, please reach out via [your preferred contact method].

---

**Note**: This is an active portfolio project. Check the [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) for detailed implementation instructions and best practices.
