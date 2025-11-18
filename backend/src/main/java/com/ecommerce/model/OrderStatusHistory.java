package com.ecommerce.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

/**
 * OrderStatusHistory Entity
 * Maps to ORDER_STATUS_HISTORY table in Oracle database
 * Tracks all order status changes for audit purposes
 */
@Entity
@Table(name = "ORDER_STATUS_HISTORY")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class OrderStatusHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "order_status_history_seq_gen")
    @SequenceGenerator(name = "order_status_history_seq_gen", sequenceName = "ORDER_STATUS_HISTORY_SEQ", allocationSize = 1)
    @Column(name = "HISTORY_ID")
    private Long historyId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ORDER_ID", nullable = false)
    private Order order;

    @Column(name = "OLD_STATUS", length = 20)
    private String oldStatus;

    @Column(name = "NEW_STATUS", nullable = false, length = 20)
    private String newStatus;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "CHANGED_BY")
    private User changedBy;

    @CreationTimestamp
    @Column(name = "CHANGED_AT", nullable = false, updatable = false)
    private LocalDateTime changedAt;

    @Column(name = "NOTES", length = 500)
    private String notes;
}
