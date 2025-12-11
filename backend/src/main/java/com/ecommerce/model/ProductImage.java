package com.ecommerce.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

/**
 * ProductImage Entity
 * Maps to PRODUCT_IMAGES table in Oracle database
 */
@Entity
@Table(name = "PRODUCT_IMAGES")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ProductImage {

    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "product_image_seq_gen")
    @SequenceGenerator(name = "product_image_seq_gen", sequenceName = "PRODUCT_IMAGE_SEQ", allocationSize = 1)
    @Column(name = "IMAGE_ID")
    private Long imageId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "PRODUCT_ID", nullable = false)
    private Product product;

    @Column(name = "IMAGE_URL", nullable = false, length = 500)
    private String imageUrl;

    @Column(name = "IS_PRIMARY", nullable = false, length = 1)
    private Character isPrimary = '0';

    @Column(name = "DISPLAY_ORDER")
    private Integer displayOrder = 0;

    @CreationTimestamp
    @Column(name = "CREATED_AT", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    public boolean isPrimary() {
        return isPrimary != null && isPrimary == '1';
    }

    public void setPrimary(boolean primary) {
        this.isPrimary = primary ? '1' : '0';
    }
}
