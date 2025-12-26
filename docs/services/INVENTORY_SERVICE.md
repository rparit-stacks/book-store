# Inventory Service Documentation

## Overview

The Inventory Service manages stock counts, availability, and stock reservations for books. It uses PostgreSQL for ACID transactions to ensure data consistency in critical stock management operations.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.inventory.entity;

public enum ReservationStatus {
    RESERVED, CONFIRMED, RELEASED, EXPIRED
}

public enum TransactionType {
    RESTOCK, SALE, RESERVATION, RELEASE, ADJUSTMENT
}

public enum AdjustmentType {
    INCREASE, DECREASE, SET
}
```

### Inventory Entity

```java
package com.bookstore.inventory.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "inventory", 
    uniqueConstraints = @UniqueConstraint(columnNames = "book_id"),
    indexes = {
        @Index(name = "idx_inventory_book_id", columnList = "book_id"),
        @Index(name = "idx_inventory_available_stock", columnList = "available_stock")
    }
)
public class Inventory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "book_id", unique = true, nullable = false, length = 50)
    private String bookId; // Reference to Catalog Service book ID
    
    @Column(name = "total_stock", nullable = false)
    private Integer totalStock = 0;
    
    @Column(name = "available_stock", nullable = false)
    private Integer availableStock = 0;
    
    @Column(name = "reserved_stock", nullable = false)
    private Integer reservedStock = 0;
    
    @Column(name = "sold_stock", nullable = false)
    private Integer soldStock = 0;
    
    @Column(name = "low_stock_threshold")
    private Integer lowStockThreshold = 10;
    
    @Column(name = "reorder_point")
    private Integer reorderPoint = 5;
    
    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
    
    @OneToMany(mappedBy = "inventory", cascade = CascadeType.ALL, orphanRemoval = true)
    private java.util.List<StockReservation> reservations = new java.util.ArrayList<>();
    
    @OneToMany(mappedBy = "inventory", cascade = CascadeType.ALL, orphanRemoval = true)
    private java.util.List<StockHistory> history = new java.util.ArrayList<>();
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Inventory() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public Integer getTotalStock() { return totalStock; }
    public void setTotalStock(Integer totalStock) { this.totalStock = totalStock; }
    
    public Integer getAvailableStock() { return availableStock; }
    public void setAvailableStock(Integer availableStock) { this.availableStock = availableStock; }
    
    public Integer getReservedStock() { return reservedStock; }
    public void setReservedStock(Integer reservedStock) { this.reservedStock = reservedStock; }
    
    public Integer getSoldStock() { return soldStock; }
    public void setSoldStock(Integer soldStock) { this.soldStock = soldStock; }
    
    public Integer getLowStockThreshold() { return lowStockThreshold; }
    public void setLowStockThreshold(Integer lowStockThreshold) { this.lowStockThreshold = lowStockThreshold; }
    
    public Integer getReorderPoint() { return reorderPoint; }
    public void setReorderPoint(Integer reorderPoint) { this.reorderPoint = reorderPoint; }
    
    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
    
    public java.util.List<StockReservation> getReservations() { return reservations; }
    public void setReservations(java.util.List<StockReservation> reservations) { this.reservations = reservations; }
    
    public java.util.List<StockHistory> getHistory() { return history; }
    public void setHistory(java.util.List<StockHistory> history) { this.history = history; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### StockReservation Entity

```java
package com.bookstore.inventory.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "stock_reservations", indexes = {
    @Index(name = "idx_reservations_book_id", columnList = "book_id"),
    @Index(name = "idx_reservations_order_id", columnList = "order_id"),
    @Index(name = "idx_reservations_status", columnList = "status"),
    @Index(name = "idx_reservations_expires_at", columnList = "expires_at"),
    @Index(name = "idx_reservations_token", columnList = "reservation_token")
})
public class StockReservation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "book_id", nullable = false)
    private Inventory inventory;
    
    @Column(name = "order_id", length = 50)
    private String orderId; // Reference to Order Service order ID
    
    @Column(name = "quantity", nullable = false)
    private Integer quantity;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private ReservationStatus status = ReservationStatus.RESERVED;
    
    @CreationTimestamp
    @Column(name = "reserved_at", nullable = false, updatable = false)
    private LocalDateTime reservedAt;
    
    @Column(name = "expires_at", nullable = false)
    private LocalDateTime expiresAt;
    
    @Column(name = "confirmed_at")
    private LocalDateTime confirmedAt;
    
    @Column(name = "released_at")
    private LocalDateTime releasedAt;
    
    @Column(name = "reservation_token", unique = true, nullable = false, length = 100)
    private String reservationToken;
    
    // Constructors, getters, and setters
    public StockReservation() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Inventory getInventory() { return inventory; }
    public void setInventory(Inventory inventory) { this.inventory = inventory; }
    
    public String getOrderId() { return orderId; }
    public void setOrderId(String orderId) { this.orderId = orderId; }
    
    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    
    public ReservationStatus getStatus() { return status; }
    public void setStatus(ReservationStatus status) { this.status = status; }
    
    public LocalDateTime getReservedAt() { return reservedAt; }
    public void setReservedAt(LocalDateTime reservedAt) { this.reservedAt = reservedAt; }
    
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public void setExpiresAt(LocalDateTime expiresAt) { this.expiresAt = expiresAt; }
    
    public LocalDateTime getConfirmedAt() { return confirmedAt; }
    public void setConfirmedAt(LocalDateTime confirmedAt) { this.confirmedAt = confirmedAt; }
    
    public LocalDateTime getReleasedAt() { return releasedAt; }
    public void setReleasedAt(LocalDateTime releasedAt) { this.releasedAt = releasedAt; }
    
    public String getReservationToken() { return reservationToken; }
    public void setReservationToken(String reservationToken) { this.reservationToken = reservationToken; }
}
```

### StockHistory Entity

```java
package com.bookstore.inventory.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "stock_history", indexes = {
    @Index(name = "idx_stock_history_book_id", columnList = "book_id"),
    @Index(name = "idx_stock_history_created_at", columnList = "created_at"),
    @Index(name = "idx_stock_history_transaction_type", columnList = "transaction_type")
})
public class StockHistory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "book_id", nullable = false)
    private Inventory inventory;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "transaction_type", nullable = false, length = 20)
    private TransactionType transactionType;
    
    @Column(name = "quantity", nullable = false)
    private Integer quantity;
    
    @Column(name = "previous_stock", nullable = false)
    private Integer previousStock;
    
    @Column(name = "new_stock", nullable = false)
    private Integer newStock;
    
    @Column(name = "reference_id", length = 50)
    private String referenceId; // Order ID, reservation ID, etc.
    
    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;
    
    @Column(name = "performed_by")
    private Long performedBy; // User ID
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public StockHistory() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Inventory getInventory() { return inventory; }
    public void setInventory(Inventory inventory) { this.inventory = inventory; }
    
    public TransactionType getTransactionType() { return transactionType; }
    public void setTransactionType(TransactionType transactionType) { this.transactionType = transactionType; }
    
    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    
    public Integer getPreviousStock() { return previousStock; }
    public void setPreviousStock(Integer previousStock) { this.previousStock = previousStock; }
    
    public Integer getNewStock() { return newStock; }
    public void setNewStock(Integer newStock) { this.newStock = newStock; }
    
    public String getReferenceId() { return referenceId; }
    public void setReferenceId(String referenceId) { this.referenceId = referenceId; }
    
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    
    public Long getPerformedBy() { return performedBy; }
    public void setPerformedBy(Long performedBy) { this.performedBy = performedBy; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

### StockAdjustment Entity

```java
package com.bookstore.inventory.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "stock_adjustments", indexes = {
    @Index(name = "idx_adjustments_book_id", columnList = "book_id"),
    @Index(name = "idx_adjustments_created_at", columnList = "created_at")
})
public class StockAdjustment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "book_id", nullable = false, length = 50)
    private String bookId;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "adjustment_type", nullable = false, length = 20)
    private AdjustmentType adjustmentType;
    
    @Column(name = "quantity", nullable = false)
    private Integer quantity;
    
    @Column(name = "reason", nullable = false, length = 100)
    private String reason;
    
    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;
    
    @Column(name = "adjusted_by", nullable = false)
    private Long adjustedBy; // User ID
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public StockAdjustment() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public AdjustmentType getAdjustmentType() { return adjustmentType; }
    public void setAdjustmentType(AdjustmentType adjustmentType) { this.adjustmentType = adjustmentType; }
    
    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    
    public Long getAdjustedBy() { return adjustedBy; }
    public void setAdjustedBy(Long adjustedBy) { this.adjustedBy = adjustedBy; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

## API Endpoints

### 1. Get Inventory for Book

**Endpoint**: `GET /api/v1/inventory/books/{bookId}`

**Description**: Get current inventory status for a specific book.

**Authentication**: Not required (for public availability check)

**Path Parameters**:
- `bookId` (string): Book ID

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "totalStock": 100,
  "availableStock": 75,
  "reservedStock": 10,
  "soldStock": 15,
  "lowStockThreshold": 10,
  "reorderPoint": 5,
  "isLowStock": false,
  "isInStock": true,
  "lastUpdated": "2025-12-26T15:30:00Z"
}
```

**Error Response** (404 Not Found):
```json
{
  "error": {
    "code": "INVENTORY_NOT_FOUND",
    "message": "Inventory record not found for book"
  }
}
```

---

### 2. Get Inventory for Multiple Books (Bulk)

**Endpoint**: `GET /api/v1/inventory/books`

**Description**: Get inventory status for multiple books in a single request.

**Authentication**: Not required

**Query Parameters**:
- `bookIds` (string, required): Comma-separated list of book IDs

**Response** (200 OK):
```json
{
  "inventory": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "availableStock": 75,
      "isInStock": true,
      "isLowStock": false
    },
    {
      "bookId": "507f1f77bcf86cd799439012",
      "availableStock": 5,
      "isInStock": true,
      "isLowStock": true
    }
  ]
}
```

---

### 3. Update Stock Count

**Endpoint**: `PUT /api/v1/inventory/books/{bookId}/stock`

**Description**: Update total stock count for a book (admin/seller only).

**Authentication**: Required (API Key with ADMIN or SELLER role)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "totalStock": 150,
  "lowStockThreshold": 15,
  "reorderPoint": 10
}
```

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "totalStock": 150,
  "availableStock": 150,
  "message": "Stock updated successfully"
}
```

**Note**: Updating total stock automatically adjusts available stock if no reservations exist.

---

### 4. Reserve Stock for Order

**Endpoint**: `POST /api/v1/inventory/books/{bookId}/reserve`

**Description**: Reserve stock for an order. Stock is reserved for a limited time (default: 15 minutes).

**Authentication**: Required (API Key)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "quantity": 2,
  "orderId": "ORD123456",
  "expiresInMinutes": 15
}
```

**Response** (200 OK):
```json
{
  "reservationId": "RES789012",
  "reservationToken": "res_token_abc123",
  "bookId": "507f1f77bcf86cd799439011",
  "quantity": 2,
  "reservedAt": "2025-12-26T18:30:00Z",
  "expiresAt": "2025-12-26T18:45:00Z",
  "status": "reserved"
}
```

**Error Responses**:
- `400 Bad Request`: Insufficient stock available
- `409 Conflict`: Stock already reserved for this order

**Stock Reservation Logic**:
1. Check if available stock >= requested quantity
2. Create reservation record
3. Decrease available stock
4. Increase reserved stock
5. Return reservation token

---

### 5. Release Reserved Stock

**Endpoint**: `POST /api/v1/inventory/books/{bookId}/release`

**Description**: Release previously reserved stock (e.g., when order is cancelled or expires).

**Authentication**: Required (API Key)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "reservationToken": "res_token_abc123",
  "orderId": "ORD123456"
}
```

**Response** (200 OK):
```json
{
  "reservationId": "RES789012",
  "bookId": "507f1f77bcf86cd799439011",
  "quantity": 2,
  "releasedAt": "2025-12-26T18:35:00Z",
  "status": "released",
  "message": "Stock reservation released successfully"
}
```

**Stock Release Logic**:
1. Find reservation by token or order ID
2. Verify reservation status is "reserved"
3. Increase available stock
4. Decrease reserved stock
5. Update reservation status to "released"

---

### 6. Deduct Stock After Order Confirmation

**Endpoint**: `POST /api/v1/inventory/books/{bookId}/deduct`

**Description**: Deduct stock after order is confirmed and payment is successful.

**Authentication**: Required (API Key)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "quantity": 2,
  "orderId": "ORD123456",
  "reservationToken": "res_token_abc123"
}
```

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "quantity": 2,
  "availableStock": 73,
  "soldStock": 17,
  "message": "Stock deducted successfully"
}
```

**Stock Deduction Logic**:
1. Find reservation by token or order ID
2. Verify reservation status is "reserved"
3. Decrease reserved stock
4. Increase sold stock
5. Update reservation status to "confirmed"
6. Record in stock history

---

### 7. Check Availability

**Endpoint**: `GET /api/v1/inventory/availability/{bookId}`

**Description**: Quick check if a book is available in the requested quantity.

**Authentication**: Not required

**Path Parameters**:
- `bookId` (string): Book ID

**Query Parameters**:
- `quantity` (int, default: 1): Required quantity

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "requestedQuantity": 2,
  "availableStock": 75,
  "isAvailable": true,
  "canFulfill": true
}
```

**Response** (200 OK - Not Available):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "requestedQuantity": 100,
  "availableStock": 75,
  "isAvailable": false,
  "canFulfill": false,
  "shortage": 25
}
```

---

### 8. Get Low Stock Alerts

**Endpoint**: `GET /api/v1/inventory/low-stock`

**Description**: Get list of books with low stock (admin/seller only).

**Authentication**: Required (API Key with ADMIN or SELLER role)

**Query Parameters**:
- `threshold` (int, optional): Override default low stock threshold
- `page` (int, default: 0): Page number
- `size` (int, default: 20): Page size

**Response** (200 OK):
```json
{
  "content": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "availableStock": 5,
      "lowStockThreshold": 10,
      "reorderPoint": 5,
      "needsReorder": true,
      "lastUpdated": "2025-12-26T15:30:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 15,
  "totalPages": 1
}
```

---

### 9. Bulk Stock Update

**Endpoint**: `POST /api/v1/inventory/bulk-update`

**Description**: Update stock for multiple books at once (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Request Body**:
```json
{
  "updates": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "totalStock": 200
    },
    {
      "bookId": "507f1f77bcf86cd799439012",
      "totalStock": 150,
      "lowStockThreshold": 20
    }
  ]
}
```

**Response** (200 OK):
```json
{
  "updated": 2,
  "failed": 0,
  "results": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "status": "success",
      "newStock": 200
    },
    {
      "bookId": "507f1f77bcf86cd799439012",
      "status": "success",
      "newStock": 150
    }
  ]
}
```

---

### 10. Get Stock History

**Endpoint**: `GET /api/v1/inventory/history/{bookId}`

**Description**: Get stock transaction history for a book (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `bookId` (string): Book ID

**Query Parameters**:
- `page` (int, default: 0): Page number
- `size` (int, default: 20): Page size
- `transactionType` (string, optional): Filter by transaction type
- `startDate` (date, optional): Filter from date
- `endDate` (date, optional): Filter to date

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": 1,
      "transactionType": "restock",
      "quantity": 50,
      "previousStock": 25,
      "newStock": 75,
      "referenceId": "RESTOCK001",
      "notes": "Initial restock",
      "performedBy": 1,
      "createdAt": "2025-12-26T10:00:00Z"
    },
    {
      "id": 2,
      "transactionType": "sale",
      "quantity": -2,
      "previousStock": 75,
      "newStock": 73,
      "referenceId": "ORD123456",
      "notes": "Order confirmed",
      "performedBy": null,
      "createdAt": "2025-12-26T15:30:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 50,
  "totalPages": 3
}
```

---

### 11. Restock Book

**Endpoint**: `POST /api/v1/inventory/books/{bookId}/restock`

**Description**: Add stock to a book (admin/seller only).

**Authentication**: Required (API Key with ADMIN or SELLER role)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "quantity": 50,
  "notes": "New shipment received"
}
```

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "quantityAdded": 50,
  "previousStock": 75,
  "newStock": 125,
  "totalStock": 125,
  "availableStock": 125,
  "message": "Stock restocked successfully"
}
```

**Restock Logic**:
1. Increase total stock by quantity
2. Increase available stock by quantity
3. Record in stock history
4. Check if low stock alert should be cleared

---

### 12. Get Inventory Statistics

**Endpoint**: `GET /api/v1/inventory/statistics`

**Description**: Get overall inventory statistics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional): Filter from date
- `endDate` (date, optional): Filter to date

**Response** (200 OK):
```json
{
  "totalBooks": 1000,
  "totalStock": 50000,
  "availableStock": 35000,
  "reservedStock": 5000,
  "soldStock": 10000,
  "lowStockBooks": 25,
  "outOfStockBooks": 5,
  "totalValue": 1500000.00,
  "averageStockPerBook": 50,
  "topSellingBooks": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "soldStock": 500,
      "bookTitle": "The Great Book"
    }
  ],
  "lowStockAlerts": [
    {
      "bookId": "507f1f77bcf86cd799439012",
      "availableStock": 3,
      "lowStockThreshold": 10
    }
  ]
}
```

## Stock Reservation Expiration

### Automatic Expiration

Reservations expire after a configurable time (default: 15 minutes). A background job:
1. Finds expired reservations
2. Releases reserved stock
3. Updates reservation status to "expired"
4. Records in stock history

### Expiration Job Configuration

```yaml
inventory:
  reservation:
    expiration-minutes: 15
    cleanup-interval: 5 # minutes
```

## Integration Points

### With Order Service

- **Order Creation**: Reserve stock when order is created
- **Payment Confirmation**: Deduct stock when payment is confirmed
- **Order Cancellation**: Release reserved stock

### With Catalog Service

- **Book Creation**: Create inventory record when book is created
- **Book Deletion**: Mark inventory as inactive when book is deleted
- **Stock Status**: Update book stock status in catalog

### With Notification Service

- **Low Stock Alerts**: Send notifications when stock is low
- **Out of Stock**: Notify when book goes out of stock
- **Restock Notifications**: Notify when out-of-stock books are restocked

## Transaction Management

### ACID Guarantees

All stock operations use database transactions to ensure:
- **Atomicity**: All or nothing
- **Consistency**: Stock counts always accurate
- **Isolation**: Concurrent reservations don't conflict
- **Durability**: Changes are persisted

### Concurrency Control

- Pessimistic locking for critical operations
- Optimistic locking with version numbers
- Deadlock detection and retry logic

## Error Handling

### Common Error Codes

- `INVENTORY_NOT_FOUND`: Inventory record not found for book
- `INSUFFICIENT_STOCK`: Not enough stock available
- `RESERVATION_NOT_FOUND`: Reservation token or order ID not found
- `RESERVATION_EXPIRED`: Reservation has expired
- `RESERVATION_ALREADY_CONFIRMED`: Reservation already confirmed
- `INVALID_QUANTITY`: Quantity must be positive

## Performance Optimization

### Caching

- Cache inventory status (TTL: 1 minute)
- Cache availability checks (TTL: 30 seconds)
- Invalidate cache on stock updates

### Database Optimization

- Indexes on frequently queried fields
- Partitioning stock history by date
- Materialized views for statistics

## Monitoring

### Metrics

- Stock levels per book
- Reservation success/failure rate
- Average reservation time
- Low stock alerts count
- Stock turnover rate

### Alerts

- Critical low stock (below reorder point)
- High reservation failure rate
- Stock discrepancies detected

