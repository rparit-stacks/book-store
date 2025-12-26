# Payment Service Documentation

## Overview

The Payment Service handles payment processing, payment gateway integration (Razorpay and Stripe), webhook handling, and refund management. It uses PostgreSQL for ACID transactions to ensure financial data integrity and audit trails.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.payment.entity;

public enum PaymentMethod {
    RAZORPAY, STRIPE, CASH_ON_DELIVERY
}

public enum PaymentGateway {
    RAZORPAY, STRIPE
}

public enum PaymentStatus {
    PENDING, PROCESSING, SUCCESS, FAILED, REFUNDED, PARTIALLY_REFUNDED
}

public enum RefundStatus {
    PENDING, PROCESSING, SUCCESS, FAILED
}

public enum TransactionType {
    PAYMENT, REFUND, CAPTURE, VOID
}
```

### Payment Entity

```java
package com.bookstore.payment.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.annotations.Type;
import com.vladmihalcea.hibernate.type.json.JsonType;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Entity
@Table(name = "payments", indexes = {
    @Index(name = "idx_payments_payment_id", columnList = "payment_id"),
    @Index(name = "idx_payments_order_id", columnList = "order_id"),
    @Index(name = "idx_payments_user_id", columnList = "user_id"),
    @Index(name = "idx_payments_status", columnList = "status"),
    @Index(name = "idx_payments_gateway_payment_id", columnList = "gateway_payment_id")
})
public class Payment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "payment_id", unique = true, nullable = false, length = 50)
    private String paymentId; // Format: PAY-YYYYMMDD-XXXXX
    
    @Column(name = "order_id", nullable = false)
    private Long orderId; // Reference to Order Service order ID
    
    @Column(name = "user_id", nullable = false)
    private Long userId; // Reference to user
    
    @Column(name = "amount", nullable = false, precision = 10, scale = 2)
    private BigDecimal amount;
    
    @Column(name = "currency", length = 3)
    private String currency = "USD";
    
    @Enumerated(EnumType.STRING)
    @Column(name = "payment_method", nullable = false, length = 20)
    private PaymentMethod paymentMethod;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "payment_gateway", length = 20)
    private PaymentGateway paymentGateway;
    
    @Column(name = "gateway_payment_id", length = 100)
    private String gatewayPaymentId; // Payment ID from gateway
    
    @Column(name = "gateway_order_id", length = 100)
    private String gatewayOrderId; // Order ID from gateway (Razorpay)
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private PaymentStatus status = PaymentStatus.PENDING;
    
    @Column(name = "failure_reason", columnDefinition = "TEXT")
    private String failureReason;
    
    @Type(JsonType.class)
    @Column(name = "metadata", columnDefinition = "jsonb")
    private Map<String, Object> metadata = new HashMap<>(); // Additional gateway-specific data
    
    @Column(name = "initiated_at")
    private LocalDateTime initiatedAt;
    
    @Column(name = "completed_at")
    private LocalDateTime completedAt;
    
    @OneToMany(mappedBy = "payment", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Refund> refunds = new ArrayList<>();
    
    @OneToMany(mappedBy = "payment", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<PaymentTransaction> transactions = new ArrayList<>();
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Payment() {}
    
    // Getters and setters (abbreviated - include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getPaymentId() { return paymentId; }
    public void setPaymentId(String paymentId) { this.paymentId = paymentId; }
    
    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }
    
    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }
    
    public PaymentMethod getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(PaymentMethod paymentMethod) { this.paymentMethod = paymentMethod; }
    
    public PaymentGateway getPaymentGateway() { return paymentGateway; }
    public void setPaymentGateway(PaymentGateway paymentGateway) { this.paymentGateway = paymentGateway; }
    
    public String getGatewayPaymentId() { return gatewayPaymentId; }
    public void setGatewayPaymentId(String gatewayPaymentId) { this.gatewayPaymentId = gatewayPaymentId; }
    
    public String getGatewayOrderId() { return gatewayOrderId; }
    public void setGatewayOrderId(String gatewayOrderId) { this.gatewayOrderId = gatewayOrderId; }
    
    public PaymentStatus getStatus() { return status; }
    public void setStatus(PaymentStatus status) { this.status = status; }
    
    public String getFailureReason() { return failureReason; }
    public void setFailureReason(String failureReason) { this.failureReason = failureReason; }
    
    public Map<String, Object> getMetadata() { return metadata; }
    public void setMetadata(Map<String, Object> metadata) { this.metadata = metadata; }
    
    public LocalDateTime getInitiatedAt() { return initiatedAt; }
    public void setInitiatedAt(LocalDateTime initiatedAt) { this.initiatedAt = initiatedAt; }
    
    public LocalDateTime getCompletedAt() { return completedAt; }
    public void setCompletedAt(LocalDateTime completedAt) { this.completedAt = completedAt; }
    
    public List<Refund> getRefunds() { return refunds; }
    public void setRefunds(List<Refund> refunds) { this.refunds = refunds; }
    
    public List<PaymentTransaction> getTransactions() { return transactions; }
    public void setTransactions(List<PaymentTransaction> transactions) { this.transactions = transactions; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### Refund Entity

```java
package com.bookstore.payment.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "refunds", indexes = {
    @Index(name = "idx_refunds_refund_id", columnList = "refund_id"),
    @Index(name = "idx_refunds_payment_id", columnList = "payment_id"),
    @Index(name = "idx_refunds_order_id", columnList = "order_id"),
    @Index(name = "idx_refunds_status", columnList = "status")
})
public class Refund {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "refund_id", unique = true, nullable = false, length = 50)
    private String refundId; // Format: REF-YYYYMMDD-XXXXX
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "payment_id", nullable = false)
    private Payment payment;
    
    @Column(name = "order_id", nullable = false)
    private Long orderId;
    
    @Column(name = "amount", nullable = false, precision = 10, scale = 2)
    private BigDecimal amount;
    
    @Column(name = "currency", length = 3)
    private String currency = "USD";
    
    @Column(name = "reason", nullable = false, length = 100)
    private String reason;
    
    @Column(name = "gateway_refund_id", length = 100)
    private String gatewayRefundId; // Refund ID from gateway
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private RefundStatus status = RefundStatus.PENDING;
    
    @Column(name = "failure_reason", columnDefinition = "TEXT")
    private String failureReason;
    
    @Column(name = "processed_by")
    private Long processedBy; // User ID who initiated refund
    
    @Column(name = "initiated_at")
    private LocalDateTime initiatedAt;
    
    @Column(name = "processed_at")
    private LocalDateTime processedAt;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Refund() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getRefundId() { return refundId; }
    public void setRefundId(String refundId) { this.refundId = refundId; }
    
    public Payment getPayment() { return payment; }
    public void setPayment(Payment payment) { this.payment = payment; }
    
    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }
    
    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }
    
    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }
    
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    
    public String getGatewayRefundId() { return gatewayRefundId; }
    public void setGatewayRefundId(String gatewayRefundId) { this.gatewayRefundId = gatewayRefundId; }
    
    public RefundStatus getStatus() { return status; }
    public void setStatus(RefundStatus status) { this.status = status; }
    
    public String getFailureReason() { return failureReason; }
    public void setFailureReason(String failureReason) { this.failureReason = failureReason; }
    
    public Long getProcessedBy() { return processedBy; }
    public void setProcessedBy(Long processedBy) { this.processedBy = processedBy; }
    
    public LocalDateTime getInitiatedAt() { return initiatedAt; }
    public void setInitiatedAt(LocalDateTime initiatedAt) { this.initiatedAt = initiatedAt; }
    
    public LocalDateTime getProcessedAt() { return processedAt; }
    public void setProcessedAt(LocalDateTime processedAt) { this.processedAt = processedAt; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### PaymentTransaction Entity

```java
package com.bookstore.payment.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.Type;
import com.vladmihalcea.hibernate.type.json.JsonType;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@Entity
@Table(name = "payment_transactions", indexes = {
    @Index(name = "idx_payment_transactions_payment_id", columnList = "payment_id"),
    @Index(name = "idx_payment_transactions_gateway_transaction_id", columnList = "gateway_transaction_id")
})
public class PaymentTransaction {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "payment_id", nullable = false)
    private Payment payment;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "transaction_type", nullable = false, length = 20)
    private TransactionType transactionType;
    
    @Column(name = "gateway_transaction_id", length = 100)
    private String gatewayTransactionId;
    
    @Column(name = "amount", nullable = false, precision = 10, scale = 2)
    private BigDecimal amount;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private PaymentStatus status;
    
    @Type(JsonType.class)
    @Column(name = "gateway_response", columnDefinition = "jsonb")
    private Map<String, Object> gatewayResponse = new HashMap<>(); // Full response from gateway
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public PaymentTransaction() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Payment getPayment() { return payment; }
    public void setPayment(Payment payment) { this.payment = payment; }
    
    public TransactionType getTransactionType() { return transactionType; }
    public void setTransactionType(TransactionType transactionType) { this.transactionType = transactionType; }
    
    public String getGatewayTransactionId() { return gatewayTransactionId; }
    public void setGatewayTransactionId(String gatewayTransactionId) { this.gatewayTransactionId = gatewayTransactionId; }
    
    public BigDecimal getAmount() { return amount; }
    public void setAmount(BigDecimal amount) { this.amount = amount; }
    
    public PaymentStatus getStatus() { return status; }
    public void setStatus(PaymentStatus status) { this.status = status; }
    
    public Map<String, Object> getGatewayResponse() { return gatewayResponse; }
    public void setGatewayResponse(Map<String, Object> gatewayResponse) { this.gatewayResponse = gatewayResponse; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

### WebhookEvent Entity

```java
package com.bookstore.payment.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.Type;
import com.vladmihalcea.hibernate.type.json.JsonType;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@Entity
@Table(name = "webhook_events", indexes = {
    @Index(name = "idx_webhook_events_gateway", columnList = "gateway"),
    @Index(name = "idx_webhook_events_event_id", columnList = "event_id"),
    @Index(name = "idx_webhook_events_processed", columnList = "processed")
})
public class WebhookEvent {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "gateway", nullable = false, length = 20)
    private PaymentGateway gateway; // 'razorpay', 'stripe'
    
    @Column(name = "event_type", nullable = false, length = 50)
    private String eventType;
    
    @Column(name = "event_id", unique = true, nullable = false, length = 100)
    private String eventId; // Event ID from gateway
    
    @Type(JsonType.class)
    @Column(name = "payload", nullable = false, columnDefinition = "jsonb")
    private Map<String, Object> payload = new HashMap<>();
    
    @Column(name = "signature", length = 255)
    private String signature; // Webhook signature for verification
    
    @Column(name = "processed", nullable = false)
    private Boolean processed = false;
    
    @Column(name = "processing_error", columnDefinition = "TEXT")
    private String processingError;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @Column(name = "processed_at")
    private LocalDateTime processedAt;
    
    // Constructors, getters, and setters
    public WebhookEvent() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public PaymentGateway getGateway() { return gateway; }
    public void setGateway(PaymentGateway gateway) { this.gateway = gateway; }
    
    public String getEventType() { return eventType; }
    public void setEventType(String eventType) { this.eventType = eventType; }
    
    public String getEventId() { return eventId; }
    public void setEventId(String eventId) { this.eventId = eventId; }
    
    public Map<String, Object> getPayload() { return payload; }
    public void setPayload(Map<String, Object> payload) { this.payload = payload; }
    
    public String getSignature() { return signature; }
    public void setSignature(String signature) { this.signature = signature; }
    
    public Boolean getProcessed() { return processed; }
    public void setProcessed(Boolean processed) { this.processed = processed; }
    
    public String getProcessingError() { return processingError; }
    public void setProcessingError(String processingError) { this.processingError = processingError; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getProcessedAt() { return processedAt; }
    public void setProcessedAt(LocalDateTime processedAt) { this.processedAt = processedAt; }
}
```

## API Endpoints

### 1. Initiate Payment for Order

**Endpoint**: `POST /api/v1/payments/initiate`

**Description**: Initiate payment for an order. Creates payment record and returns payment link or gateway details.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "orderId": 1,
  "paymentMethod": "razorpay",
  "returnUrl": "https://bookstore.com/payment/return",
  "cancelUrl": "https://bookstore.com/payment/cancel"
}
```

**Response** (201 Created):
```json
{
  "paymentId": "PAY-20251226-00001",
  "orderId": 1,
  "amount": 57.79,
  "currency": "USD",
  "paymentMethod": "razorpay",
  "status": "PENDING",
  "paymentLink": "https://razorpay.com/payment/abc123",
  "gatewayOrderId": "order_abc123",
  "gatewayPaymentId": null,
  "expiresAt": "2025-12-26T19:00:00Z",
  "message": "Payment initiated successfully"
}
```

**Payment Initiation Flow**:
1. Validate order exists and is in valid state
2. Check if payment already exists for order
3. Create payment record
4. Call payment gateway API
5. Store gateway response
6. Return payment link/details

---

### 2. Get Payment Details

**Endpoint**: `GET /api/v1/payments/{paymentId}`

**Description**: Get detailed information about a payment.

**Authentication**: Required (API Key) - User can only view own payments, admin can view any

**Path Parameters**:
- `paymentId` (string): Payment ID

**Response** (200 OK):
```json
{
  "paymentId": "PAY-20251226-00001",
  "orderId": 1,
  "orderNumber": "ORD-20251226-00001",
  "userId": 1,
  "amount": 57.79,
  "currency": "USD",
  "paymentMethod": "razorpay",
  "paymentGateway": "razorpay",
  "gatewayPaymentId": "pay_abc123",
  "gatewayOrderId": "order_abc123",
  "status": "SUCCESS",
  "failureReason": null,
  "initiatedAt": "2025-12-26T18:30:00Z",
  "completedAt": "2025-12-26T18:31:00Z",
  "refunds": [
    {
      "refundId": "REF-20251226-00001",
      "amount": 57.79,
      "status": "SUCCESS",
      "initiatedAt": "2025-12-27T10:00:00Z"
    }
  ],
  "transactions": [
    {
      "transactionType": "payment",
      "amount": 57.79,
      "status": "SUCCESS",
      "createdAt": "2025-12-26T18:31:00Z"
    }
  ]
}
```

---

### 3. Verify Payment

**Endpoint**: `POST /api/v1/payments/{paymentId}/verify`

**Description**: Verify payment status with payment gateway (used for callbacks).

**Authentication**: Required (API Key) - Internal use

**Path Parameters**:
- `paymentId` (string): Payment ID

**Request Body**:
```json
{
  "gatewayPaymentId": "pay_abc123",
  "gatewaySignature": "signature_hash"
}
```

**Response** (200 OK):
```json
{
  "paymentId": "PAY-20251226-00001",
  "status": "SUCCESS",
  "verified": true,
  "message": "Payment verified successfully"
}
```

**Payment Verification Flow**:
1. Retrieve payment record
2. Call gateway API to verify payment
3. Verify signature (if applicable)
4. Update payment status
5. Update order status in Order Service
6. Send confirmation notification

---

### 4. Razorpay Webhook Handler

**Endpoint**: `POST /api/v1/payments/webhook/razorpay`

**Description**: Handle webhook events from Razorpay.

**Authentication**: Not required (verified via signature)

**Request Headers**:
- `X-Razorpay-Signature`: Webhook signature
- `X-Razorpay-Event-Id`: Event ID

**Request Body**: (Razorpay webhook payload)
```json
{
  "event": "payment.captured",
  "payload": {
    "payment": {
      "entity": {
        "id": "pay_abc123",
        "amount": 5779,
        "currency": "USD",
        "status": "captured",
        "order_id": "order_abc123"
      }
    }
  }
}
```

**Response** (200 OK):
```json
{
  "received": true,
  "eventId": "evt_abc123",
  "processed": true
}
```

**Webhook Processing**:
1. Verify webhook signature
2. Store webhook event
3. Process event based on type:
   - `payment.captured`: Update payment to SUCCESS
   - `payment.failed`: Update payment to FAILED
   - `refund.created`: Create refund record
   - `refund.processed`: Update refund status
4. Update order status
5. Send notifications

---

### 5. Stripe Webhook Handler

**Endpoint**: `POST /api/v1/payments/webhook/stripe`

**Description**: Handle webhook events from Stripe.

**Authentication**: Not required (verified via signature)

**Request Headers**:
- `Stripe-Signature`: Webhook signature

**Request Body**: (Stripe webhook payload)
```json
{
  "id": "evt_abc123",
  "type": "payment_intent.succeeded",
  "data": {
    "object": {
      "id": "pi_abc123",
      "amount": 5779,
      "currency": "usd",
      "status": "succeeded"
    }
  }
}
```

**Response** (200 OK):
```json
{
  "received": true,
  "eventId": "evt_abc123",
  "processed": true
}
```

**Webhook Processing**: Similar to Razorpay webhook processing

---

### 6. Get Payment for Order

**Endpoint**: `GET /api/v1/payments/order/{orderId}`

**Description**: Get payment information for a specific order.

**Authentication**: Required (API Key)

**Path Parameters**:
- `orderId` (Long): Order ID

**Response** (200 OK):
```json
{
  "paymentId": "PAY-20251226-00001",
  "orderId": 1,
  "amount": 57.79,
  "currency": "USD",
  "status": "SUCCESS",
  "paymentMethod": "razorpay",
  "initiatedAt": "2025-12-26T18:30:00Z",
  "completedAt": "2025-12-26T18:31:00Z"
}
```

---

### 7. Process Refund

**Endpoint**: `POST /api/v1/payments/{paymentId}/refund`

**Description**: Process a refund for a payment (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `paymentId` (string): Payment ID

**Request Body**:
```json
{
  "amount": 57.79,
  "reason": "Customer request",
  "notes": "Full refund for cancelled order"
}
```

**Response** (201 Created):
```json
{
  "refundId": "REF-20251226-00001",
  "paymentId": "PAY-20251226-00001",
  "orderId": 1,
  "amount": 57.79,
  "currency": "USD",
  "status": "PENDING",
  "gatewayRefundId": null,
  "reason": "Customer request",
  "initiatedAt": "2025-12-27T10:00:00Z",
  "message": "Refund initiated successfully"
}
```

**Refund Processing Flow**:
1. Verify payment exists and is refundable
2. Check refund amount doesn't exceed payment amount
3. Create refund record
4. Call gateway API to process refund
5. Update refund status based on gateway response
6. Update payment status if fully refunded
7. Update order status
8. Send refund notification

---

### 8. Get Refund Status

**Endpoint**: `GET /api/v1/payments/{paymentId}/refund-status`

**Description**: Get refund status for a payment.

**Authentication**: Required (API Key)

**Path Parameters**:
- `paymentId` (string): Payment ID

**Response** (200 OK):
```json
{
  "paymentId": "PAY-20251226-00001",
  "originalAmount": 57.79,
  "refundedAmount": 57.79,
  "remainingAmount": 0.00,
  "refunds": [
    {
      "refundId": "REF-20251226-00001",
      "amount": 57.79,
      "status": "SUCCESS",
      "reason": "Customer request",
      "initiatedAt": "2025-12-27T10:00:00Z",
      "processedAt": "2025-12-27T10:05:00Z"
    }
  ],
  "isFullyRefunded": true,
  "isPartiallyRefunded": false
}
```

---

### 9. Get Payment History

**Endpoint**: `GET /api/v1/payments/history`

**Description**: Get payment history for the current user.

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
      "paymentId": "PAY-20251226-00001",
      "orderId": 1,
      "orderNumber": "ORD-20251226-00001",
      "amount": 57.79,
      "status": "SUCCESS",
      "paymentMethod": "razorpay",
      "initiatedAt": "2025-12-26T18:30:00Z",
      "completedAt": "2025-12-26T18:31:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 15,
  "totalPages": 1
}
```

---

### 10. Get All Payments (Admin)

**Endpoint**: `GET /api/v1/payments/all`

**Description**: Get all payments with pagination and filters (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `status` (string, optional)
- `userId` (long, optional): Filter by user
- `paymentMethod` (string, optional): Filter by payment method
- `startDate` (date, optional)
- `endDate` (date, optional)

**Response** (200 OK): Same format as Get Payment History with additional user information

---

### 11. Retry Failed Payment

**Endpoint**: `POST /api/v1/payments/{paymentId}/retry`

**Description**: Retry a failed payment.

**Authentication**: Required (API Key)

**Path Parameters**:
- `paymentId` (string): Payment ID

**Request Body**:
```json
{
  "paymentMethod": "stripe"
}
```

**Response** (200 OK):
```json
{
  "paymentId": "PAY-20251226-00002",
  "originalPaymentId": "PAY-20251226-00001",
  "orderId": 1,
  "amount": 57.79,
  "status": "PENDING",
  "paymentLink": "https://stripe.com/payment/xyz789",
  "message": "Payment retry initiated"
}
```

**Retry Logic**:
1. Verify original payment failed
2. Create new payment record
3. Initiate payment with gateway
4. Link new payment to order
5. Return new payment details

---

### 12. Get Payment Statistics

**Endpoint**: `GET /api/v1/payments/statistics`

**Description**: Get payment statistics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)
- `groupBy` (string, optional): "day", "week", "month"

**Response** (200 OK):
```json
{
  "totalPayments": 1000,
  "totalAmount": 50000.00,
  "successfulPayments": 950,
  "failedPayments": 50,
  "totalRefunds": 20,
  "refundAmount": 1000.00,
  "successRate": 95.0,
  "averagePaymentAmount": 50.00,
  "paymentMethodBreakdown": {
    "razorpay": {
      "count": 600,
      "amount": 30000.00,
      "successRate": 96.0
    },
    "stripe": {
      "count": 400,
      "amount": 20000.00,
      "successRate": 94.0
    }
  },
  "statusBreakdown": {
    "SUCCESS": 950,
    "FAILED": 50,
    "PENDING": 10,
    "REFUNDED": 20
  },
  "trends": {
    "daily": [
      {
        "date": "2025-12-26",
        "payments": 25,
        "amount": 1250.00,
        "successful": 24,
        "failed": 1
      }
    ]
  }
}
```

## Payment Gateway Integration

### Razorpay Integration

**Configuration**:
```yaml
razorpay:
  key-id: ${RAZORPAY_KEY_ID}
  key-secret: ${RAZORPAY_KEY_SECRET}
  webhook-secret: ${RAZORPAY_WEBHOOK_SECRET}
  environment: production # or sandbox
```

**Payment Flow**:
1. Create Razorpay order
2. Get payment link
3. User completes payment
4. Webhook notification received
5. Verify signature
6. Update payment status

### Stripe Integration

**Configuration**:
```yaml
stripe:
  api-key: ${STRIPE_API_KEY}
  webhook-secret: ${STRIPE_WEBHOOK_SECRET}
  environment: production # or test
```

**Payment Flow**:
1. Create payment intent
2. Get client secret
3. User completes payment
4. Webhook notification received
5. Verify signature
6. Update payment status

## Webhook Security

### Signature Verification

**Razorpay**:
```java
String signature = request.getHeader("X-Razorpay-Signature");
String payload = request.getBody();
boolean isValid = RazorpaySignature.verify(payload, signature, webhookSecret);
```

**Stripe**:
```java
String signature = request.getHeader("Stripe-Signature");
String payload = request.getBody();
Event event = Webhook.constructEvent(payload, signature, webhookSecret);
```

## Integration Points

### With Order Service

- **Order Creation**: Create payment when order is created
- **Payment Confirmation**: Update order status on payment success
- **Refund Processing**: Update order status on refund

### With Notification Service

- **Payment Success**: Send payment confirmation
- **Payment Failure**: Send payment failure notification
- **Refund Processed**: Send refund confirmation

## Error Handling

### Common Error Codes

- `PAYMENT_NOT_FOUND`: Payment not found
- `PAYMENT_ALREADY_PROCESSED`: Payment already completed
- `INVALID_PAYMENT_AMOUNT`: Payment amount mismatch
- `PAYMENT_GATEWAY_ERROR`: Gateway API error
- `REFUND_NOT_ALLOWED`: Refund not allowed for this payment
- `INSUFFICIENT_REFUND_AMOUNT`: Refund amount exceeds payment
- `WEBHOOK_SIGNATURE_INVALID`: Invalid webhook signature

## Performance Optimization

### Caching

- Cache payment status (TTL: 1 minute)
- Cache gateway configurations (TTL: 1 hour)
- Invalidate cache on status updates

### Database Optimization

- Indexes on frequently queried fields
- Partitioning payment history by date
- Archive old payments to separate table

## Monitoring

### Metrics

- Payment success rate
- Average payment processing time
- Gateway response times
- Refund processing time
- Webhook processing latency

### Alerts

- High payment failure rate
- Gateway API errors
- Webhook processing failures
- Refund processing delays

