package com.ecommerce.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

/**
 * Address Entity
 * Maps to ADDRESSES table in Oracle database
 */
@Entity
@Table(name = "ADDRESSES")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Address {

    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "address_seq_gen")
    @SequenceGenerator(name = "address_seq_gen", sequenceName = "ADDRESS_SEQ", allocationSize = 1)
    @Column(name = "ADDRESS_ID")
    private Long addressId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "USER_ID", nullable = false)
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(name = "ADDRESS_TYPE", nullable = false, length = 20)
    private AddressType addressType = AddressType.SHIPPING;

    @Column(name = "STREET_ADDRESS", nullable = false, length = 200)
    private String streetAddress;

    @Column(name = "CITY", nullable = false, length = 100)
    private String city;

    @Column(name = "STATE_PROVINCE", nullable = false, length = 100)
    private String stateProvince;

    @Column(name = "POSTAL_CODE", nullable = false, length = 20)
    private String postalCode;

    @Column(name = "COUNTRY", nullable = false, length = 100)
    private String country = "USA";

    @Column(name = "IS_DEFAULT", nullable = false, length = 1)
    private Character isDefault = '0';

    @CreationTimestamp
    @Column(name = "CREATED_AT", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "UPDATED_AT", nullable = false)
    private LocalDateTime updatedAt;

    public enum AddressType {
        SHIPPING,
        BILLING,
        BOTH
    }

    public boolean isDefault() {
        return isDefault != null && isDefault == '1';
    }

    public void setDefault(boolean defaultAddress) {
        this.isDefault = defaultAddress ? '1' : '0';
    }
}
