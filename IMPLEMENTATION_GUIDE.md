# E-Commerce Platform - Complete Implementation Guide

This comprehensive guide will walk you through implementing the Spring Boot backend for your e-commerce platform with Oracle Database integration.

## Table of Contents

1. [Project Structure](#project-structure)
2. [Setup Instructions](#setup-instructions)
3. [Repository Layer](#repository-layer)
4. [Service Layer](#service-layer)
5. [Controller Layer](#controller-layer)
6. [Security Configuration](#security-configuration)
7. [Exception Handling](#exception-handling)
8. [Testing](#testing)
9. [Running the Application](#running-the-application)

---

## Project Structure

```
backend/
├── src/
│   ├── main/
│   │   ├── java/com/ecommerce/
│   │   │   ├── EcommerceApplication.java
│   │   │   ├── config/
│   │   │   │   ├── SecurityConfig.java
│   │   │   │   ├── JwtConfig.java
│   │   │   │   ├── CorsConfig.java
│   │   │   │   └── ModelMapperConfig.java
│   │   │   ├── controller/
│   │   │   │   ├── AuthController.java
│   │   │   │   ├── ProductController.java
│   │   │   │   ├── CategoryController.java
│   │   │   │   ├── CartController.java
│   │   │   │   ├── OrderController.java
│   │   │   │   └── UserController.java
│   │   │   ├── dto/
│   │   │   │   ├── auth/
│   │   │   │   ├── product/
│   │   │   │   ├── cart/
│   │   │   │   ├── order/
│   │   │   │   └── common/
│   │   │   ├── exception/
│   │   │   │   ├── GlobalExceptionHandler.java
│   │   │   │   ├── ResourceNotFoundException.java
│   │   │   │   ├── BadRequestException.java
│   │   │   │   ├── UnauthorizedException.java
│   │   │   │   └── InsufficientStockException.java
│   │   │   ├── model/
│   │   │   │   ├── User.java
│   │   │   │   ├── Product.java
│   │   │   │   ├── Category.java
│   │   │   │   ├── ShoppingCart.java
│   │   │   │   ├── CartItem.java
│   │   │   │   ├── Order.java
│   │   │   │   ├── OrderItem.java
│   │   │   │   ├── Address.java
│   │   │   │   ├── ProductImage.java
│   │   │   │   └── OrderStatusHistory.java
│   │   │   ├── repository/
│   │   │   │   ├── UserRepository.java
│   │   │   │   ├── ProductRepository.java
│   │   │   │   ├── CategoryRepository.java
│   │   │   │   ├── ShoppingCartRepository.java
│   │   │   │   ├── CartItemRepository.java
│   │   │   │   ├── OrderRepository.java
│   │   │   │   ├── OrderItemRepository.java
│   │   │   │   ├── AddressRepository.java
│   │   │   │   └── custom/
│   │   │   │       ├── CartProcedureRepository.java
│   │   │   │       ├── OrderProcedureRepository.java
│   │   │   │       └── ProductProcedureRepository.java
│   │   │   ├── security/
│   │   │   │   ├── JwtTokenProvider.java
│   │   │   │   ├── JwtAuthenticationFilter.java
│   │   │   │   ├── CustomUserDetailsService.java
│   │   │   │   └── UserPrincipal.java
│   │   │   └── service/
│   │   │       ├── AuthService.java
│   │   │       ├── UserService.java
│   │   │       ├── ProductService.java
│   │   │       ├── CategoryService.java
│   │   │       ├── CartService.java
│   │   │       ├── OrderService.java
│   │   │       └── impl/
│   │   └── resources/
│   │       ├── application.yml
│   │       └── application-dev.yml
│   └── test/
└── pom.xml
```

---

## Setup Instructions

### 1. Install Prerequisites

- Java 17 or later
- Maven 3.8+
- Oracle Database Free (via Docker or direct installation)
- Your favorite IDE (IntelliJ IDEA, Eclipse, or VS Code)

### 2. Setup Oracle Database

Using Docker (recommended):

```bash
# Pull and run Oracle Database Free
docker run -d \
  --name oracle-db-free \
  -p 1521:1521 \
  -e ORACLE_PWD=YourStrongPassword123 \
  container-registry.oracle.com/database/free:latest

# Wait for database to be ready (5-10 minutes)
docker logs -f oracle-db-free

# Connect and create user
docker exec -it oracle-db-free sqlplus system/YourStrongPassword123@FREEPDB1

# Run these SQL commands:
CREATE USER ecommerce_user IDENTIFIED BY your_password
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP
  QUOTA UNLIMITED ON USERS;

GRANT CONNECT, RESOURCE, CREATE VIEW, CREATE SEQUENCE TO ecommerce_user;

-- Connect as ecommerce_user
CONN ecommerce_user/your_password@FREEPDB1
```

### 3. Initialize Database Schema

```bash
# Navigate to database directory
cd database

# Connect as ecommerce_user and run scripts in order
sqlplus ecommerce_user/your_password@localhost:1521/FREEPDB1

@01_schema.sql
@02_triggers.sql
@03_procedures.sql
@04_packages.sql
@05_sample_data.sql
```

### 4. Configure Application

Edit `backend/src/main/resources/application.yml`:

```yaml
spring:
  datasource:
    url: jdbc:oracle:thin:@localhost:1521:FREEPDB1
    username: ecommerce_user
    password: your_password  # Update this!
```

---

## Repository Layer

The repository layer uses Spring Data JPA for standard CRUD operations and custom repositories for PL/SQL procedure calls.

### Standard JPA Repository Example

**File:** `repository/ProductRepository.java`

```java
package com.ecommerce.repository;

import com.ecommerce.model.Product;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {

    // Find by SKU
    Optional<Product> findBySku(String sku);

    // Find active products by category
    @Query("SELECT p FROM Product p WHERE p.category.categoryId = :categoryId AND p.isActive = '1'")
    Page<Product> findActiveByCategoryId(@Param("categoryId") Long categoryId, Pageable pageable);

    // Search products by name or description
    @Query("SELECT p FROM Product p WHERE p.isActive = '1' AND " +
           "(UPPER(p.name) LIKE UPPER(CONCAT('%', :search, '%')) OR " +
           "UPPER(p.description) LIKE UPPER(CONCAT('%', :search, '%')))")
    Page<Product> searchProducts(@Param("search") String search, Pageable pageable);

    // Find low stock products
    @Query("SELECT p FROM Product p WHERE p.stockQuantity < :threshold AND p.isActive = '1'")
    List<Product> findLowStockProducts(@Param("threshold") Integer threshold);
}
```

### Custom PL/SQL Repository Example

**File:** `repository/custom/CartProcedureRepository.java`

```java
package com.ecommerce.repository.custom;

import jakarta.persistence.EntityManager;
import jakarta.persistence.ParameterMode;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.StoredProcedureQuery;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

/**
 * Repository for calling cart-related PL/SQL stored procedures
 */
@Repository
@Slf4j
public class CartProcedureRepository {

    @PersistenceContext
    private EntityManager entityManager;

    /**
     * Call sp_add_to_cart PL/SQL procedure
     */
    @Transactional
    public ProcedureResult addToCart(Long userId, Long productId, Integer quantity) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("sp_add_to_cart");

        // Register parameters
        query.registerStoredProcedureParameter("p_user_id", Long.class, ParameterMode.IN);
        query.registerStoredProcedureParameter("p_product_id", Long.class, ParameterMode.IN);
        query.registerStoredProcedureParameter("p_quantity", Integer.class, ParameterMode.IN);
        query.registerStoredProcedureParameter("p_success", Integer.class, ParameterMode.OUT);
        query.registerStoredProcedureParameter("p_message", String.class, ParameterMode.OUT);

        // Set input parameters
        query.setParameter("p_user_id", userId);
        query.setParameter("p_product_id", productId);
        query.setParameter("p_quantity", quantity);

        // Execute
        query.execute();

        // Get output parameters
        Integer success = (Integer) query.getOutputParameterValue("p_success");
        String message = (String) query.getOutputParameterValue("p_message");

        log.info("sp_add_to_cart - Success: {}, Message: {}", success, message);

        return new ProcedureResult(success == 1, message);
    }

    /**
     * Call sp_clear_cart PL/SQL procedure
     */
    @Transactional
    public ProcedureResult clearCart(Long userId) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("sp_clear_cart");

        query.registerStoredProcedureParameter("p_user_id", Long.class, ParameterMode.IN);
        query.registerStoredProcedureParameter("p_success", Integer.class, ParameterMode.OUT);
        query.registerStoredProcedureParameter("p_message", String.class, ParameterMode.OUT);

        query.setParameter("p_user_id", userId);
        query.execute();

        Integer success = (Integer) query.getOutputParameterValue("p_success");
        String message = (String) query.getOutputParameterValue("p_message");

        return new ProcedureResult(success == 1, message);
    }

    // Result class
    public static class ProcedureResult {
        private final boolean success;
        private final String message;

        public ProcedureResult(boolean success, String message) {
            this.success = success;
            this.message = message;
            }

        public boolean isSuccess() { return success; }
        public String getMessage() { return message; }
    }
}
```

**Create similar repositories for:**
- `OrderProcedureRepository.java` - for order-related procedures
- `ProductProcedureRepository.java` - for product management procedures

---

## Service Layer

The service layer contains business logic and orchestrates repository calls.

### Example Service Implementation

**File:** `service/impl/CartServiceImpl.java`

```java
package com.ecommerce.service.impl;

import com.ecommerce.dto.cart.AddToCartRequest;
import com.ecommerce.dto.cart.CartResponse;
import com.ecommerce.exception.ResourceNotFoundException;
import com.ecommerce.model.CartItem;
import com.ecommerce.model.Product;
import com.ecommerce.model.ShoppingCart;
import com.ecommerce.model.User;
import com.ecommerce.repository.CartItemRepository;
import com.ecommerce.repository.ProductRepository;
import com.ecommerce.repository.ShoppingCartRepository;
import com.ecommerce.repository.UserRepository;
import com.ecommerce.repository.custom.CartProcedureRepository;
import com.ecommerce.service.CartService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional
public class CartServiceImpl implements CartService {

    private final ShoppingCartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;
    private final CartProcedureRepository cartProcedureRepository;

    @Override
    public CartResponse getCart(Long userId) {
        ShoppingCart cart = cartRepository.findByUser_UserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Cart not found for user: " + userId));

        return buildCartResponse(cart);
    }

    @Override
    public CartResponse addToCart(Long userId, AddToCartRequest request) {
        // Call PL/SQL procedure
        CartProcedureRepository.ProcedureResult result = cartProcedureRepository.addToCart(
                userId,
                request.getProductId(),
                request.getQuantity()
        );

        if (!result.isSuccess()) {
            throw new RuntimeException(result.getMessage());
        }

        // Fetch and return updated cart
        return getCart(userId);
    }

    @Override
    public CartResponse updateCartItem(Long userId, Long cartItemId, Integer quantity) {
        CartItem cartItem = cartItemRepository.findById(cartItemId)
                .orElseThrow(() -> new ResourceNotFoundException("Cart item not found: " + cartItemId));

        // Verify ownership
        if (!cartItem.getCart().getUser().getUserId().equals(userId)) {
            throw new RuntimeException("Unauthorized");
        }

        // Update quantity
        cartItem.setQuantity(quantity);
        cartItemRepository.save(cartItem);

        return getCart(userId);
    }

    @Override
    public void removeCartItem(Long userId, Long cartItemId) {
        CartItem cartItem = cartItemRepository.findById(cartItemId)
                .orElseThrow(() -> new ResourceNotFoundException("Cart item not found: " + cartItemId));

        if (!cartItem.getCart().getUser().getUserId().equals(userId)) {
            throw new RuntimeException("Unauthorized");
        }

        cartItemRepository.delete(cartItem);
    }

    @Override
    public void clearCart(Long userId) {
        CartProcedureRepository.ProcedureResult result = cartProcedureRepository.clearCart(userId);

        if (!result.isSuccess()) {
            throw new RuntimeException(result.getMessage());
        }
    }

    // Helper method to build cart response
    private CartResponse buildCartResponse(ShoppingCart cart) {
        List<CartResponse.CartItemDto> items = cart.getItems().stream()
                .map(this::mapToCartItemDto)
                .collect(Collectors.toList());

        BigDecimal subtotal = items.stream()
                .map(CartResponse.CartItemDto::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        Integer totalItems = items.stream()
                .map(CartResponse.CartItemDto::getQuantity)
                .reduce(0, Integer::sum);

        return CartResponse.builder()
                .cartId(cart.getCartId())
                .userId(cart.getUser().getUserId())
                .items(items)
                .subtotal(subtotal)
                .totalItems(totalItems)
                .build();
    }

    private CartResponse.CartItemDto mapToCartItemDto(CartItem item) {
        Product product = item.getProduct();
        String imageUrl = product.getImages().stream()
                .filter(img -> img.isPrimary())
                .findFirst()
                .map(img -> img.getImageUrl())
                .orElse(null);

        return CartResponse.CartItemDto.builder()
                .cartItemId(item.getCartItemId())
                .productId(product.getProductId())
                .productName(product.getName())
                .productSku(product.getSku())
                .unitPrice(item.getPrice())
                .quantity(item.getQuantity())
                .subtotal(item.getSubtotal())
                .imageUrl(imageUrl)
                .availableStock(product.getStockQuantity())
                .build();
    }
}
```

**Create service interfaces in `service/` directory:**
- `CartService.java`
- `ProductService.java`
- `OrderService.java`
- `AuthService.java`
- `UserService.java`

---

## Controller Layer

Controllers handle HTTP requests and return responses.

### Example Controller

**File:** `controller/CartController.java`

```java
package com.ecommerce.controller;

import com.ecommerce.dto.cart.AddToCartRequest;
import com.ecommerce.dto.cart.CartResponse;
import com.ecommerce.dto.cart.UpdateCartItemRequest;
import com.ecommerce.security.UserPrincipal;
import com.ecommerce.service.CartService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/cart")
@RequiredArgsConstructor
@Tag(name = "Shopping Cart", description = "Shopping cart management APIs")
public class CartController {

    private final CartService cartService;

    @GetMapping
    @Operation(summary = "Get user's shopping cart")
    public ResponseEntity<CartResponse> getCart(@AuthenticationPrincipal UserPrincipal userPrincipal) {
        CartResponse cart = cartService.getCart(userPrincipal.getUserId());
        return ResponseEntity.ok(cart);
    }

    @PostMapping("/items")
    @Operation(summary = "Add item to cart")
    public ResponseEntity<CartResponse> addToCart(
            @AuthenticationPrincipal UserPrincipal userPrincipal,
            @Valid @RequestBody AddToCartRequest request) {
        CartResponse cart = cartService.addToCart(userPrincipal.getUserId(), request);
        return ResponseEntity.ok(cart);
    }

    @PutMapping("/items/{cartItemId}")
    @Operation(summary = "Update cart item quantity")
    public ResponseEntity<CartResponse> updateCartItem(
            @AuthenticationPrincipal UserPrincipal userPrincipal,
            @PathVariable Long cartItemId,
            @Valid @RequestBody UpdateCartItemRequest request) {
        CartResponse cart = cartService.updateCartItem(
                userPrincipal.getUserId(),
                cartItemId,
                request.getQuantity()
        );
        return ResponseEntity.ok(cart);
    }

    @DeleteMapping("/items/{cartItemId}")
    @Operation(summary = "Remove item from cart")
    public ResponseEntity<Void> removeCartItem(
            @AuthenticationPrincipal UserPrincipal userPrincipal,
            @PathVariable Long cartItemId) {
        cartService.removeCartItem(userPrincipal.getUserId(), cartItemId);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping
    @Operation(summary = "Clear cart")
    public ResponseEntity<Void> clearCart(@AuthenticationPrincipal UserPrincipal userPrincipal) {
        cartService.clearCart(userPrincipal.getUserId());
        return ResponseEntity.noContent().build();
    }
}
```

---

## Security Configuration

### JWT Token Provider

**File:** `security/JwtTokenProvider.java`

```java
package com.ecommerce.security;

import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

@Component
@Slf4j
public class JwtTokenProvider {

    @Value("${app.jwt.secret}")
    private String jwtSecret;

    @Value("${app.jwt.expiration-ms}")
    private long jwtExpirationMs;

    public String generateToken(Authentication authentication) {
        UserPrincipal userPrincipal = (UserPrincipal) authentication.getPrincipal();

        Date now = new Date();
        Date expiryDate = new Date(now.getTime() + jwtExpirationMs);

        SecretKey key = Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8));

        return Jwts.builder()
                .setSubject(Long.toString(userPrincipal.getUserId()))
                .setIssuedAt(now)
                .setExpiration(expiryDate)
                .signWith(key, SignatureAlgorithm.HS512)
                .compact();
    }

    public Long getUserIdFromToken(String token) {
        SecretKey key = Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8));

        Claims claims = Jwts.parserBuilder()
                .setSigningKey(key)
                .build()
                .parseClaimsJws(token)
                .getBody();

        return Long.parseLong(claims.getSubject());
    }

    public boolean validateToken(String authToken) {
        try {
            SecretKey key = Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8));
            Jwts.parserBuilder()
                    .setSigningKey(key)
                    .build()
                    .parseClaimsJws(authToken);
            return true;
        } catch (JwtException | IllegalArgumentException e) {
            log.error("Invalid JWT token: {}", e.getMessage());
        }
        return false;
    }
}
```

---

## Exception Handling

**File:** `exception/GlobalExceptionHandler.java`

```java
package com.ecommerce.exception;

import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@RestControllerAdvice
@Slf4j
public class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleResourceNotFound(ResourceNotFoundException ex) {
        ErrorResponse error = ErrorResponse.builder()
                .timestamp(LocalDateTime.now())
                .status(HttpStatus.NOT_FOUND.value())
                .error("Not Found")
                .message(ex.getMessage())
                .build();
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(error);
    }

    @ExceptionHandler(BadRequestException.class)
    public ResponseEntity<ErrorResponse> handleBadRequest(BadRequestException ex) {
        ErrorResponse error = ErrorResponse.builder()
                .timestamp(LocalDateTime.now())
                .status(HttpStatus.BAD_REQUEST.value())
                .error("Bad Request")
                .message(ex.getMessage())
                .build();
        return ResponseEntity.badRequest().body(error);
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ValidationErrorResponse> handleValidationErrors(MethodArgumentNotValidException ex) {
        Map<String, String> errors = new HashMap<>();
        ex.getBindingResult().getAllErrors().forEach(error -> {
            String fieldName = ((FieldError) error).getField();
            String errorMessage = error.getDefaultMessage();
            errors.put(fieldName, errorMessage);
        });

        ValidationErrorResponse response = ValidationErrorResponse.builder()
                .timestamp(LocalDateTime.now())
                .status(HttpStatus.BAD_REQUEST.value())
                .error("Validation Failed")
                .errors(errors)
                .build();

        return ResponseEntity.badRequest().body(response);
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorResponse> handleGlobalException(Exception ex) {
        log.error("Unexpected error occurred", ex);
        ErrorResponse error = ErrorResponse.builder()
                .timestamp(LocalDateTime.now())
                .status(HttpStatus.INTERNAL_SERVER_ERROR.value())
                .error("Internal Server Error")
                .message("An unexpected error occurred")
                .build();
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
    }
}
```

---

## Running the Application

### 1. Build the Project

```bash
cd backend
mvn clean install
```

### 2. Run the Application

```bash
mvn spring-boot:run
```

Or with a specific profile:

```bash
mvn spring-boot:run -Dspring-boot.run.profiles=dev
```

### 3. Access the Application

- **API Base URL**: `http://localhost:8080/api`
- **Swagger UI**: `http://localhost:8080/api/swagger-ui.html`
- **API Docs**: `http://localhost:8080/api/v3/api-docs`

### 4. Test with Sample Data

The database already has sample data. Test credentials:
- **Admin**: username: `admin`, password: `password123`
- **User**: username: `john.doe`, password: `password123`

---

## Next Steps

1. **Complete remaining services and controllers** for Product, Order, User management
2. **Implement frontend** with React (covered in separate guide)
3. **Add unit and integration tests**
4. **Configure CI/CD** pipeline
5. **Deploy** to cloud platform

---

## Additional Resources

- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [Oracle JDBC Documentation](https://docs.oracle.com/en/database/oracle/oracle-database/23/jjdbc/)
- [Spring Security Documentation](https://spring.io/projects/spring-security)
- [JWT Documentation](https://jwt.io/)

---

## Troubleshooting

### Common Issues

1. **Database Connection Issues**
   - Verify Oracle is running: `docker ps`
   - Check connection string in `application.yml`
   - Ensure user has correct permissions

2. **Sequence Not Found**
   - Run database scripts in correct order
   - Check sequences exist: `SELECT * FROM USER_SEQUENCES;`

3. **Authentication Errors**
   - Verify JWT secret is configured
   - Check user exists in database
   - Validate password hash matches

4. **CORS Issues**
   - Update allowed origins in `application.yml`
   - Check CorsConfig configuration

For more help, check the logs in `logs/ecommerce-backend.log`.
