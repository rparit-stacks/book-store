# Order Service Documentation

## Overview

The Order Service manages order creation, status tracking, order history, and tracking information. It uses PostgreSQL for ACID transactions to ensure order data integrity and consistency.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.order.entity;

public enum OrderStatus {
    PLACED, CONFIRMED, PROCESSING, SHIPPED, DELIVERED, CANCELLED, REFUNDED
}

public enum PaymentStatus {
    PENDING, PAID, FAILED, REFUNDED
}

public enum TrackingStatus {
    IN_TRANSIT, OUT_FOR_DELIVERY, DELIVERED, PENDING, EXCEPTION
}
```

### Address Embeddable

```java
package com.bookstore.order.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class Address {
    private String firstName;
    private String lastName;
    private String street;
    private String city;
    private String state;
    private String postalCode;
    private String country;
    private String phone;
    
    // Constructors, getters, and setters
    public Address() {}
    
    // Getters and setters
    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }
    
    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }
    
    public String getStreet() { return street; }
    public void setStreet(String street) { this.street = street; }
    
    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }
    
    public String getState() { return state; }
    public void setState(String state) { this.state = state; }
    
    public String getPostalCode() { return postalCode; }
    public void setPostalCode(String postalCode) { this.postalCode = postalCode; }
    
    public String getCountry() { return country; }
    public void setCountry(String country) { this.country = country; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
}
```

### Order Entity

```java
package com.bookstore.order.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.annotations.Type;
import com.vladmihalcea.hibernate.type.json.JsonType;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "orders", indexes = {
    @Index(name = "idx_orders_user_id", columnList = "user_id"),
    @Index(name = "idx_orders_order_number", columnList = "order_number"),
    @Index(name = "idx_orders_status", columnList = "status"),
    @Index(name = "idx_orders_placed_at", columnList = "placed_at"),
    @Index(name = "idx_orders_payment_id", columnList = "payment_id")
})
public class Order {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "order_number", unique = true, nullable = false, length = 50)
    private String orderNumber; // Format: ORD-YYYYMMDD-XXXXX
    
    @Column(name = "user_id", nullable = false)
    private Long userId; // Reference to user
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private OrderStatus status = OrderStatus.PLACED;
    
    @Column(name = "subtotal", nullable = false, precision = 10, scale = 2)
    private BigDecimal subtotal;
    
    @Column(name = "discount", precision = 10, scale = 2)
    private BigDecimal discount = BigDecimal.ZERO;
    
    @Column(name = "tax", nullable = false, precision = 10, scale = 2)
    private BigDecimal tax;
    
    @Column(name = "shipping_cost", nullable = false, precision = 10, scale = 2)
    private BigDecimal shippingCost;
    
    @Column(name = "total", nullable = false, precision = 10, scale = 2)
    private BigDecimal total;
    
    @Column(name = "currency", length = 3)
    private String currency = "USD";
    
    @Column(name = "coupon_code", length = 50)
    private String couponCode;
    
    @Embedded
    @AttributeOverrides({
        @AttributeOverride(name = "firstName", column = @Column(name = "shipping_first_name")),
        @AttributeOverride(name = "lastName", column = @Column(name = "shipping_last_name")),
        @AttributeOverride(name = "street", column = @Column(name = "shipping_street")),
        @AttributeOverride(name = "city", column = @Column(name = "shipping_city")),
        @AttributeOverride(name = "state", column = @Column(name = "shipping_state")),
        @AttributeOverride(name = "postalCode", column = @Column(name = "shipping_postal_code")),
        @AttributeOverride(name = "country", column = @Column(name = "shipping_country")),
        @AttributeOverride(name = "phone", column = @Column(name = "shipping_phone"))
    })
    private Address shippingAddress;
    
    @Embedded
    @AttributeOverrides({
        @AttributeOverride(name = "firstName", column = @Column(name = "billing_first_name")),
        @AttributeOverride(name = "lastName", column = @Column(name = "billing_last_name")),
        @AttributeOverride(name = "street", column = @Column(name = "billing_street")),
        @AttributeOverride(name = "city", column = @Column(name = "billing_city")),
        @AttributeOverride(name = "state", column = @Column(name = "billing_state")),
        @AttributeOverride(name = "postalCode", column = @Column(name = "billing_postal_code")),
        @AttributeOverride(name = "country", column = @Column(name = "billing_country")),
        @AttributeOverride(name = "phone", column = @Column(name = "billing_phone"))
    })
    private Address billingAddress;
    
    @Column(name = "payment_id", length = 50)
    private String paymentId; // Reference to Payment Service
    
    @Enumerated(EnumType.STRING)
    @Column(name = "payment_status", length = 20)
    private PaymentStatus paymentStatus = PaymentStatus.PENDING;
    
    @Column(name = "placed_at")
    private LocalDateTime placedAt;
    
    @Column(name = "confirmed_at")
    private LocalDateTime confirmedAt;
    
    @Column(name = "shipped_at")
    private LocalDateTime shippedAt;
    
    @Column(name = "delivered_at")
    private LocalDateTime deliveredAt;
    
    @Column(name = "cancelled_at")
    private LocalDateTime cancelledAt;
    
    @Column(name = "cancellation_reason", columnDefinition = "TEXT")
    private String cancellationReason;
    
    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;
    
    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<OrderItem> items = new ArrayList<>();
    
    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<OrderStatusHistory> statusHistory = new ArrayList<>();
    
    @OneToOne(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    private OrderTracking tracking;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Order() {}
    
    // Getters and setters (abbreviated for brevity - include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getOrderNumber() { return orderNumber; }
    public void setOrderNumber(String orderNumber) { this.orderNumber = orderNumber; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public OrderStatus getStatus() { return status; }
    public void setStatus(OrderStatus status) { this.status = status; }
    
    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }
    
    public BigDecimal getDiscount() { return discount; }
    public void setDiscount(BigDecimal discount) { this.discount = discount; }
    
    public BigDecimal getTax() { return tax; }
    public void setTax(BigDecimal tax) { this.tax = tax; }
    
    public BigDecimal getShippingCost() { return shippingCost; }
    public void setShippingCost(BigDecimal shippingCost) { this.shippingCost = shippingCost; }
    
    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }
    
    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }
    
    public String getCouponCode() { return couponCode; }
    public void setCouponCode(String couponCode) { this.couponCode = couponCode; }
    
    public Address getShippingAddress() { return shippingAddress; }
    public void setShippingAddress(Address shippingAddress) { this.shippingAddress = shippingAddress; }
    
    public Address getBillingAddress() { return billingAddress; }
    public void setBillingAddress(Address billingAddress) { this.billingAddress = billingAddress; }
    
    public String getPaymentId() { return paymentId; }
    public void setPaymentId(String paymentId) { this.paymentId = paymentId; }
    
    public PaymentStatus getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(PaymentStatus paymentStatus) { this.paymentStatus = paymentStatus; }
    
    public LocalDateTime getPlacedAt() { return placedAt; }
    public void setPlacedAt(LocalDateTime placedAt) { this.placedAt = placedAt; }
    
    public LocalDateTime getConfirmedAt() { return confirmedAt; }
    public void setConfirmedAt(LocalDateTime confirmedAt) { this.confirmedAt = confirmedAt; }
    
    public LocalDateTime getShippedAt() { return shippedAt; }
    public void setShippedAt(LocalDateTime shippedAt) { this.shippedAt = shippedAt; }
    
    public LocalDateTime getDeliveredAt() { return deliveredAt; }
    public void setDeliveredAt(LocalDateTime deliveredAt) { this.deliveredAt = deliveredAt; }
    
    public LocalDateTime getCancelledAt() { return cancelledAt; }
    public void setCancelledAt(LocalDateTime cancelledAt) { this.cancelledAt = cancelledAt; }
    
    public String getCancellationReason() { return cancellationReason; }
    public void setCancellationReason(String cancellationReason) { this.cancellationReason = cancellationReason; }
    
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    
    public List<OrderItem> getItems() { return items; }
    public void setItems(List<OrderItem> items) { this.items = items; }
    
    public List<OrderStatusHistory> getStatusHistory() { return statusHistory; }
    public void setStatusHistory(List<OrderStatusHistory> statusHistory) { this.statusHistory = statusHistory; }
    
    public OrderTracking getTracking() { return tracking; }
    public void setTracking(OrderTracking tracking) { this.tracking = tracking; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### OrderItem Entity

```java
package com.bookstore.order.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "order_items", indexes = {
    @Index(name = "idx_order_items_order_id", columnList = "order_id"),
    @Index(name = "idx_order_items_book_id", columnList = "book_id")
})
public class OrderItem {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;
    
    @Column(name = "book_id", nullable = false, length = 50)
    private String bookId; // Reference to Catalog Service book ID
    
    @Column(name = "book_title", nullable = false, length = 255)
    private String bookTitle;
    
    @Column(name = "isbn", length = 20)
    private String isbn;
    
    @Column(name = "quantity", nullable = false)
    private Integer quantity;
    
    @Column(name = "unit_price", nullable = false, precision = 10, scale = 2)
    private BigDecimal unitPrice;
    
    @Column(name = "subtotal", nullable = false, precision = 10, scale = 2)
    private BigDecimal subtotal;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public OrderItem() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Order getOrder() { return order; }
    public void setOrder(Order order) { this.order = order; }
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public String getBookTitle() { return bookTitle; }
    public void setBookTitle(String bookTitle) { this.bookTitle = bookTitle; }
    
    public String getIsbn() { return isbn; }
    public void setIsbn(String isbn) { this.isbn = isbn; }
    
    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    
    public BigDecimal getUnitPrice() { return unitPrice; }
    public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }
    
    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

### OrderStatusHistory Entity

```java
package com.bookstore.order.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "order_status_history", indexes = {
    @Index(name = "idx_order_status_history_order_id", columnList = "order_id"),
    @Index(name = "idx_order_status_history_created_at", columnList = "created_at")
})
public class OrderStatusHistory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private OrderStatus status;
    
    @Column(name = "changed_by")
    private Long changedBy; // User ID who changed status
    
    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public OrderStatusHistory() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Order getOrder() { return order; }
    public void setOrder(Order order) { this.order = order; }
    
    public OrderStatus getStatus() { return status; }
    public void setStatus(OrderStatus status) { this.status = status; }
    
    public Long getChangedBy() { return changedBy; }
    public void setChangedBy(Long changedBy) { this.changedBy = changedBy; }
    
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

### OrderTracking Entity

```java
package com.bookstore.order.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "order_tracking", indexes = {
    @Index(name = "idx_order_tracking_order_id", columnList = "order_id"),
    @Index(name = "idx_order_tracking_tracking_number", columnList = "tracking_number")
})
public class OrderTracking {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;
    
    @Column(name = "tracking_number", length = 100)
    private String trackingNumber;
    
    @Column(name = "carrier", length = 100)
    private String carrier; // "USPS", "FedEx", "UPS", etc.
    
    @Column(name = "tracking_url", columnDefinition = "TEXT")
    private String trackingUrl;
    
    @Column(name = "estimated_delivery_date")
    private LocalDate estimatedDeliveryDate;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "current_status", length = 50)
    private TrackingStatus currentStatus;
    
    @Column(name = "location", columnDefinition = "TEXT")
    private String location;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public OrderTracking() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Order getOrder() { return order; }
    public void setOrder(Order order) { this.order = order; }
    
    public String getTrackingNumber() { return trackingNumber; }
    public void setTrackingNumber(String trackingNumber) { this.trackingNumber = trackingNumber; }
    
    public String getCarrier() { return carrier; }
    public void setCarrier(String carrier) { this.carrier = carrier; }
    
    public String getTrackingUrl() { return trackingUrl; }
    public void setTrackingUrl(String trackingUrl) { this.trackingUrl = trackingUrl; }
    
    public LocalDate getEstimatedDeliveryDate() { return estimatedDeliveryDate; }
    public void setEstimatedDeliveryDate(LocalDate estimatedDeliveryDate) { this.estimatedDeliveryDate = estimatedDeliveryDate; }
    
    public TrackingStatus getCurrentStatus() { return currentStatus; }
    public void setCurrentStatus(TrackingStatus currentStatus) { this.currentStatus = currentStatus; }
    
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

## API Endpoints

### 1. Create Order from Cart

**Endpoint**: `POST /api/v1/orders`

**Description**: Create an order from the user's cart.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "shippingAddress": {
    "firstName": "John",
    "lastName": "Doe",
    "street": "123 Main St",
    "city": "New York",
    "state": "NY",
    "postalCode": "10001",
    "country": "USA",
    "phone": "+1234567890"
  },
  "billingAddress": {
    "firstName": "John",
    "lastName": "Doe",
    "street": "123 Main St",
    "city": "New York",
    "state": "NY",
    "postalCode": "10001",
    "country": "USA"
  },
  "shippingMethod": "standard",
  "notes": "Please leave at door"
}
```

**Response** (201 Created):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "status": "PLACED",
  "items": [
    {
      "bookId": "507f1f77bcf86cd799439013",
      "bookTitle": "The Great Book",
      "quantity": 2,
      "unitPrice": 29.99,
      "subtotal": 59.98
    }
  ],
  "subtotal": 59.98,
  "discount": 11.99,
  "tax": 4.80,
  "shippingCost": 5.00,
  "total": 57.79,
  "paymentId": "PAY123456",
  "message": "Order created successfully. Please proceed to payment."
}
```

**Order Creation Flow**:
1. Validate cart and items
2. Reserve stock in Inventory Service
3. Create order record
4. Create order items
5. Clear cart
6. Initiate payment
7. Send order confirmation notification

---

### 2. Get Order Details

**Endpoint**: `GET /api/v1/orders/{orderId}`

**Description**: Get detailed information about an order.

**Authentication**: Required (API Key) - User can only view own orders, admin can view any

**Path Parameters**:
- `orderId` (Long): Order ID

**Response** (200 OK):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "status": "SHIPPED",
  "items": [
    {
      "bookId": "507f1f77bcf86cd799439013",
      "bookTitle": "The Great Book",
      "isbn": "9780123456789",
      "quantity": 2,
      "unitPrice": 29.99,
      "subtotal": 59.98
    }
  ],
  "subtotal": 59.98,
  "discount": 11.99,
  "tax": 4.80,
  "shippingCost": 5.00,
  "total": 57.79,
  "currency": "USD",
  "couponCode": "SAVE20",
  "shippingAddress": {
    "firstName": "John",
    "lastName": "Doe",
    "street": "123 Main St",
    "city": "New York",
    "state": "NY",
    "postalCode": "10001",
    "country": "USA",
    "phone": "+1234567890"
  },
  "billingAddress": {
    "firstName": "John",
    "lastName": "Doe",
    "street": "123 Main St",
    "city": "New York",
    "state": "NY",
    "postalCode": "10001",
    "country": "USA"
  },
  "paymentStatus": "PAID",
  "paymentId": "PAY123456",
  "tracking": {
    "trackingNumber": "1Z999AA10123456784",
    "carrier": "UPS",
    "trackingUrl": "https://www.ups.com/track?tracknum=1Z999AA10123456784",
    "estimatedDeliveryDate": "2025-12-30",
    "currentStatus": "in_transit"
  },
  "placedAt": "2025-12-26T18:30:00Z",
  "confirmedAt": "2025-12-26T18:31:00Z",
  "shippedAt": "2025-12-27T10:00:00Z",
  "deliveredAt": null
}
```

---

### 3. Get User Orders

**Endpoint**: `GET /api/v1/orders`

**Description**: Get paginated list of orders for the current user.

**Authentication**: Required (API Key)

**Query Parameters**:
- `page` (int, default: 0): Page number
- `size` (int, default: 20): Page size
- `status` (string, optional): Filter by status
- `startDate` (date, optional): Filter from date
- `endDate` (date, optional): Filter to date

**Response** (200 OK):
```json
{
  "content": [
    {
      "orderId": 1,
      "orderNumber": "ORD-20251226-00001",
      "status": "DELIVERED",
      "total": 57.79,
      "itemCount": 2,
      "placedAt": "2025-12-26T18:30:00Z",
      "deliveredAt": "2025-12-30T14:00:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 15,
  "totalPages": 1
}
```

---

### 4. Get Order Status

**Endpoint**: `GET /api/v1/orders/{orderId}/status`

**Description**: Get current status of an order.

**Authentication**: Required (API Key)

**Path Parameters**:
- `orderId` (Long): Order ID

**Response** (200 OK):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "status": "SHIPPED",
  "statusHistory": [
    {
      "status": "PLACED",
      "changedAt": "2025-12-26T18:30:00Z"
    },
    {
      "status": "CONFIRMED",
      "changedAt": "2025-12-26T18:31:00Z"
    },
    {
      "status": "SHIPPED",
      "changedAt": "2025-12-27T10:00:00Z"
    }
  ],
  "estimatedDeliveryDate": "2025-12-30"
}
```

---

### 5. Update Order Status

**Endpoint**: `PUT /api/v1/orders/{orderId}/status`

**Description**: Update order status (admin/seller only).

**Authentication**: Required (API Key with ADMIN or SELLER role)

**Path Parameters**:
- `orderId` (Long): Order ID

**Request Body**:
```json
{
  "status": "SHIPPED",
  "notes": "Order shipped via UPS"
}
```

**Response** (200 OK):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "previousStatus": "CONFIRMED",
  "newStatus": "SHIPPED",
  "message": "Order status updated successfully"
}
```

**Valid Status Transitions**:
- PLACED → CONFIRMED, CANCELLED
- CONFIRMED → PROCESSING, CANCELLED
- PROCESSING → SHIPPED, CANCELLED
- SHIPPED → DELIVERED
- DELIVERED → (final state)
- CANCELLED → (final state)
- Any → REFUNDED (via payment service)

---

### 6. Cancel Order

**Endpoint**: `POST /api/v1/orders/{orderId}/cancel`

**Description**: Cancel an order (user can cancel before shipping, admin can cancel any).

**Authentication**: Required (API Key)

**Path Parameters**:
- `orderId` (Long): Order ID

**Request Body**:
```json
{
  "reason": "Changed my mind",
  "notes": "Please cancel this order"
}
```

**Response** (200 OK):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "status": "CANCELLED",
  "cancelledAt": "2025-12-26T19:00:00Z",
  "message": "Order cancelled successfully"
}
```

**Cancellation Logic**:
1. Verify order can be cancelled (not already shipped/delivered)
2. Release reserved stock in Inventory Service
3. Update order status to CANCELLED
4. Initiate refund if payment was made
5. Send cancellation notification

---

### 7. Get Order Items

**Endpoint**: `GET /api/v1/orders/{orderId}/items`

**Description**: Get all items in an order.

**Authentication**: Required (API Key)

**Path Parameters**:
- `orderId` (Long): Order ID

**Response** (200 OK):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "items": [
    {
      "bookId": "507f1f77bcf86cd799439013",
      "bookTitle": "The Great Book",
      "isbn": "9780123456789",
      "quantity": 2,
      "unitPrice": 29.99,
      "subtotal": 59.98
    }
  ],
  "totalItems": 2,
  "subtotal": 59.98
}
```

---

### 8. Get Order History

**Endpoint**: `GET /api/v1/orders/history`

**Description**: Get complete order history for the current user.

**Authentication**: Required (API Key)

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `status` (string, optional)
- `year` (int, optional): Filter by year
- `month` (int, optional): Filter by month

**Response** (200 OK): Same format as Get User Orders

---

### 9. Get All Orders (Admin)

**Endpoint**: `GET /api/v1/orders/all`

**Description**: Get all orders with pagination and filters (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `status` (string, optional)
- `userId` (long, optional): Filter by user
- `startDate` (date, optional)
- `endDate` (date, optional)
- `orderNumber` (string, optional): Search by order number

**Response** (200 OK): Same format as Get User Orders with additional user information

---

### 10. Mark Order as Shipped

**Endpoint**: `POST /api/v1/orders/{orderId}/ship`

**Description**: Mark order as shipped and add tracking information (admin/seller only).

**Authentication**: Required (API Key with ADMIN or SELLER role)

**Path Parameters**:
- `orderId` (Long): Order ID

**Request Body**:
```json
{
  "trackingNumber": "1Z999AA10123456784",
  "carrier": "UPS",
  "estimatedDeliveryDate": "2025-12-30"
}
```

**Response** (200 OK):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "status": "SHIPPED",
  "shippedAt": "2025-12-27T10:00:00Z",
  "tracking": {
    "trackingNumber": "1Z999AA10123456784",
    "carrier": "UPS",
    "trackingUrl": "https://www.ups.com/track?tracknum=1Z999AA10123456784",
    "estimatedDeliveryDate": "2025-12-30"
  },
  "message": "Order marked as shipped"
}
```

---

### 11. Mark Order as Delivered

**Endpoint**: `POST /api/v1/orders/{orderId}/deliver`

**Description**: Mark order as delivered (admin/seller only).

**Authentication**: Required (API Key with ADMIN or SELLER role)

**Path Parameters**:
- `orderId` (Long): Order ID

**Response** (200 OK):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "status": "DELIVERED",
  "deliveredAt": "2025-12-30T14:00:00Z",
  "message": "Order marked as delivered"
}
```

---

### 12. Get Order Statistics

**Endpoint**: `GET /api/v1/orders/statistics`

**Description**: Get order statistics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)
- `groupBy` (string, optional): "day", "week", "month"

**Response** (200 OK):
```json
{
  "totalOrders": 1000,
  "totalRevenue": 50000.00,
  "averageOrderValue": 50.00,
  "statusBreakdown": {
    "PLACED": 10,
    "CONFIRMED": 20,
    "PROCESSING": 15,
    "SHIPPED": 200,
    "DELIVERED": 700,
    "CANCELLED": 50,
    "REFUNDED": 5
  },
  "recentOrders": 50,
  "pendingOrders": 45,
  "trends": {
    "daily": [
      {
        "date": "2025-12-26",
        "orders": 25,
        "revenue": 1250.00
      }
    ]
  }
}
```

---

### 13. Initiate Refund

**Endpoint**: `POST /api/v1/orders/{orderId}/refund`

**Description**: Initiate refund for an order (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `orderId` (Long): Order ID

**Request Body**:
```json
{
  "reason": "Customer request",
  "amount": 57.79,
  "notes": "Full refund requested"
}
```

**Response** (200 OK):
```json
{
  "orderId": 1,
  "refundId": "REF123456",
  "amount": 57.79,
  "status": "PENDING",
  "message": "Refund initiated successfully"
}
```

**Note**: This creates a refund request in Payment Service.

---

### 14. Get Tracking Information

**Endpoint**: `GET /api/v1/orders/{orderId}/tracking`

**Description**: Get tracking information for a shipped order.

**Authentication**: Required (API Key)

**Path Parameters**:
- `orderId` (Long): Order ID

**Response** (200 OK):
```json
{
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "tracking": {
    "trackingNumber": "1Z999AA10123456784",
    "carrier": "UPS",
    "trackingUrl": "https://www.ups.com/track?tracknum=1Z999AA10123456784",
    "estimatedDeliveryDate": "2025-12-30",
    "currentStatus": "in_transit",
    "location": "New York Distribution Center",
    "history": [
      {
        "status": "Label Created",
        "location": "Warehouse",
        "timestamp": "2025-12-27T10:00:00Z"
      },
      {
        "status": "In Transit",
        "location": "New York Distribution Center",
        "timestamp": "2025-12-28T14:00:00Z"
      }
    ],
    "lastUpdated": "2025-12-28T14:00:00Z"
  }
}
```

---

### 15. Update Tracking Information

**Endpoint**: `POST /api/v1/orders/{orderId}/tracking`

**Description**: Update tracking information for an order (admin/seller only).

**Authentication**: Required (API Key with ADMIN or SELLER role)

**Path Parameters**:
- `orderId` (Long): Order ID

**Request Body**:
```json
{
  "trackingNumber": "1Z999AA10123456784",
  "carrier": "UPS",
  "estimatedDeliveryDate": "2025-12-30",
  "currentStatus": "out_for_delivery",
  "location": "Local Delivery Facility"
}
```

**Response** (200 OK):
```json
{
  "orderId": 1,
  "tracking": {
    "trackingNumber": "1Z999AA10123456784",
    "carrier": "UPS",
    "estimatedDeliveryDate": "2025-12-30",
    "currentStatus": "out_for_delivery",
    "location": "Local Delivery Facility",
    "lastUpdated": "2025-12-29T10:00:00Z"
  },
  "message": "Tracking information updated successfully"
}
```

## Order Status Workflow

```mermaid
stateDiagram-v2
    [*] --> PLACED: Order Created
    PLACED --> CONFIRMED: Payment Confirmed
    PLACED --> CANCELLED: User Cancels
    CONFIRMED --> PROCESSING: Order Processing
    CONFIRMED --> CANCELLED: User/Admin Cancels
    PROCESSING --> SHIPPED: Order Shipped
    PROCESSING --> CANCELLED: Admin Cancels
    SHIPPED --> DELIVERED: Delivery Confirmed
    DELIVERED --> [*]
    CANCELLED --> [*]
    Any --> REFUNDED: Refund Initiated
    REFUNDED --> [*]
```

## Integration Points

### With Cart Service

- **Order Creation**: Convert cart to order
- **Cart Clearing**: Clear cart after order creation

### With Inventory Service

- **Stock Reservation**: Reserve stock when order is placed
- **Stock Deduction**: Deduct stock when payment is confirmed
- **Stock Release**: Release stock on cancellation

### With Payment Service

- **Payment Initiation**: Create payment when order is created
- **Payment Confirmation**: Update order status on payment success
- **Refund Processing**: Process refunds for cancelled orders

### With Notification Service

- **Order Confirmation**: Send confirmation email
- **Status Updates**: Notify on status changes
- **Shipping Notifications**: Send tracking information
- **Delivery Confirmation**: Notify on delivery

## Error Handling

### Common Error Codes

- `ORDER_NOT_FOUND`: Order not found
- `INVALID_STATUS_TRANSITION`: Cannot transition to requested status
- `ORDER_ALREADY_CANCELLED`: Order is already cancelled
- `ORDER_ALREADY_SHIPPED`: Cannot cancel shipped order
- `UNAUTHORIZED_ORDER_ACCESS`: User cannot access this order

## Performance Optimization

### Caching

- Cache recent orders (TTL: 5 minutes)
- Cache order statistics (TTL: 1 hour)
- Invalidate cache on status updates

### Database Optimization

- Indexes on frequently queried fields
- Partitioning order history by date
- Archive old orders to separate table

## Monitoring

### Metrics

- Orders per day/hour
- Average order value
- Order status distribution
- Cancellation rate
- Time to ship/deliver

### Alerts

- High cancellation rate
- Delayed shipments
- Failed order creations

