package com.ecommerce;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

/**
 * Main Spring Boot Application Class
 *
 * This is the entry point for the E-Commerce backend application.
 * It's configured to work with Oracle Database and includes:
 * - REST API endpoints
 * - JWT-based authentication
 * - JPA/Hibernate ORM
 * - Custom PL/SQL procedure integration
 *
 * @author E-Commerce Team
 * @version 1.0.0
 */
@SpringBootApplication
@EnableJpaAuditing
public class EcommerceApplication {

    public static void main(String[] args) {
        SpringApplication.run(EcommerceApplication.class, args);
    }
}
