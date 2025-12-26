# Admin Service Documentation

## Overview

The Admin Service provides administrative operations including book approval, price management, coupon management, audit logging, and system settings. It uses PostgreSQL for structured admin operations and comprehensive audit trails.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.admin.entity;

public enum ApprovalStatus {
    PENDING, APPROVED, REJECTED
}

public enum DiscountType {
    PERCENTAGE, FIXED
}

public enum SettingType {
    STRING, NUMBER, BOOLEAN, JSON
}

public enum ActionType {
    BOOK_APPROVE, BOOK_REJECT, PRICE_UPDATE, COUPON_CREATE, COUPON_UPDATE, 
    COUPON_DELETE, USER_ROLE_CHANGE, SYSTEM_SETTING_UPDATE, ORDER_STATUS_CHANGE, 
    PAYMENT_REFUND
}
```

### BookApproval Entity

```java
package com.bookstore.admin.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "book_approvals", indexes = {
    @Index(name = "idx_book_approvals_book_id", columnList = "book_id"),
    @Index(name = "idx_book_approvals_status", columnList = "status"),
    @Index(name = "idx_book_approvals_seller_id", columnList = "seller_id")
})
public class BookApproval {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "book_id", nullable = false, length = 50)
    private String bookId; // Reference to Catalog Service book ID
    
    @Column(name = "seller_id", nullable = false)
    private Long sellerId; // Reference to user (seller)
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private ApprovalStatus status = ApprovalStatus.PENDING;
    
    @CreationTimestamp
    @Column(name = "submitted_at", nullable = false, updatable = false)
    private LocalDateTime submittedAt;
    
    @Column(name = "reviewed_by")
    private Long reviewedBy; // Admin who reviewed
    
    @Column(name = "reviewed_at")
    private LocalDateTime reviewedAt;
    
    @Column(name = "rejection_reason", columnDefinition = "TEXT")
    private String rejectionReason;
    
    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public BookApproval() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public Long getSellerId() { return sellerId; }
    public void setSellerId(Long sellerId) { this.sellerId = sellerId; }
    
    public ApprovalStatus getStatus() { return status; }
    public void setStatus(ApprovalStatus status) { this.status = status; }
    
    public LocalDateTime getSubmittedAt() { return submittedAt; }
    public void setSubmittedAt(LocalDateTime submittedAt) { this.submittedAt = submittedAt; }
    
    public Long getReviewedBy() { return reviewedBy; }
    public void setReviewedBy(Long reviewedBy) { this.reviewedBy = reviewedBy; }
    
    public LocalDateTime getReviewedAt() { return reviewedAt; }
    public void setReviewedAt(LocalDateTime reviewedAt) { this.reviewedAt = reviewedAt; }
    
    public String getRejectionReason() { return rejectionReason; }
    public void setRejectionReason(String rejectionReason) { this.rejectionReason = rejectionReason; }
    
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### Coupon Entity

```java
package com.bookstore.admin.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.annotations.Type;
import com.vladmihalcea.hibernate.type.json.JsonType;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "coupons", indexes = {
    @Index(name = "idx_coupons_code", columnList = "code"),
    @Index(name = "idx_coupons_is_active", columnList = "is_active"),
    @Index(name = "idx_coupons_valid_dates", columnList = "valid_from, valid_to")
})
public class Coupon {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "code", unique = true, nullable = false, length = 50)
    private String code;
    
    @Column(name = "name", nullable = false, length = 100)
    private String name;
    
    @Column(name = "description", columnDefinition = "TEXT")
    private String description;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "discount_type", nullable = false, length = 20)
    private DiscountType discountType;
    
    @Column(name = "discount_value", nullable = false, precision = 10, scale = 2)
    private BigDecimal discountValue;
    
    @Column(name = "min_purchase_amount", precision = 10, scale = 2)
    private BigDecimal minPurchaseAmount;
    
    @Column(name = "max_discount_amount", precision = 10, scale = 2)
    private BigDecimal maxDiscountAmount; // For percentage discounts
    
    @Type(JsonType.class)
    @Column(name = "applicable_categories", columnDefinition = "jsonb")
    private List<String> applicableCategories = new ArrayList<>(); // Category IDs
    
    @Type(JsonType.class)
    @Column(name = "applicable_books", columnDefinition = "jsonb")
    private List<String> applicableBooks = new ArrayList<>(); // Book IDs
    
    @Column(name = "usage_limit")
    private Integer usageLimit; // Total usage limit
    
    @Column(name = "usage_count", nullable = false)
    private Integer usageCount = 0;
    
    @Column(name = "user_limit", nullable = false)
    private Integer userLimit = 1; // Per user usage limit
    
    @Column(name = "valid_from", nullable = false)
    private LocalDateTime validFrom;
    
    @Column(name = "valid_to", nullable = false)
    private LocalDateTime validTo;
    
    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
    
    @Column(name = "created_by", nullable = false)
    private Long createdBy; // Admin who created
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Coupon() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public DiscountType getDiscountType() { return discountType; }
    public void setDiscountType(DiscountType discountType) { this.discountType = discountType; }
    
    public BigDecimal getDiscountValue() { return discountValue; }
    public void setDiscountValue(BigDecimal discountValue) { this.discountValue = discountValue; }
    
    public BigDecimal getMinPurchaseAmount() { return minPurchaseAmount; }
    public void setMinPurchaseAmount(BigDecimal minPurchaseAmount) { this.minPurchaseAmount = minPurchaseAmount; }
    
    public BigDecimal getMaxDiscountAmount() { return maxDiscountAmount; }
    public void setMaxDiscountAmount(BigDecimal maxDiscountAmount) { this.maxDiscountAmount = maxDiscountAmount; }
    
    public List<String> getApplicableCategories() { return applicableCategories; }
    public void setApplicableCategories(List<String> applicableCategories) { this.applicableCategories = applicableCategories; }
    
    public List<String> getApplicableBooks() { return applicableBooks; }
    public void setApplicableBooks(List<String> applicableBooks) { this.applicableBooks = applicableBooks; }
    
    public Integer getUsageLimit() { return usageLimit; }
    public void setUsageLimit(Integer usageLimit) { this.usageLimit = usageLimit; }
    
    public Integer getUsageCount() { return usageCount; }
    public void setUsageCount(Integer usageCount) { this.usageCount = usageCount; }
    
    public Integer getUserLimit() { return userLimit; }
    public void setUserLimit(Integer userLimit) { this.userLimit = userLimit; }
    
    public LocalDateTime getValidFrom() { return validFrom; }
    public void setValidFrom(LocalDateTime validFrom) { this.validFrom = validFrom; }
    
    public LocalDateTime getValidTo() { return validTo; }
    public void setValidTo(LocalDateTime validTo) { this.validTo = validTo; }
    
    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
    
    public Long getCreatedBy() { return createdBy; }
    public void setCreatedBy(Long createdBy) { this.createdBy = createdBy; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### AuditLog Entity

```java
package com.bookstore.admin.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.Type;
import com.vladmihalcea.hibernate.type.json.JsonType;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@Entity
@Table(name = "audit_logs", indexes = {
    @Index(name = "idx_audit_logs_user_id", columnList = "user_id"),
    @Index(name = "idx_audit_logs_action", columnList = "action"),
    @Index(name = "idx_audit_logs_resource", columnList = "resource_type, resource_id"),
    @Index(name = "idx_audit_logs_created_at", columnList = "created_at")
})
public class AuditLog {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "user_id")
    private Long userId; // User who performed action
    
    @Enumerated(EnumType.STRING)
    @Column(name = "action", nullable = false, length = 50)
    private ActionType action;
    
    @Column(name = "resource_type", nullable = false, length = 50)
    private String resourceType; // 'book', 'coupon', 'user', etc.
    
    @Column(name = "resource_id", nullable = false, length = 50)
    private String resourceId;
    
    @Type(JsonType.class)
    @Column(name = "old_value", columnDefinition = "jsonb")
    private Map<String, Object> oldValue = new HashMap<>(); // Previous state
    
    @Type(JsonType.class)
    @Column(name = "new_value", columnDefinition = "jsonb")
    private Map<String, Object> newValue = new HashMap<>(); // New state
    
    @Column(name = "ip_address", length = 45)
    private String ipAddress;
    
    @Column(name = "user_agent", columnDefinition = "TEXT")
    private String userAgent;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public AuditLog() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public ActionType getAction() { return action; }
    public void setAction(ActionType action) { this.action = action; }
    
    public String getResourceType() { return resourceType; }
    public void setResourceType(String resourceType) { this.resourceType = resourceType; }
    
    public String getResourceId() { return resourceId; }
    public void setResourceId(String resourceId) { this.resourceId = resourceId; }
    
    public Map<String, Object> getOldValue() { return oldValue; }
    public void setOldValue(Map<String, Object> oldValue) { this.oldValue = oldValue; }
    
    public Map<String, Object> getNewValue() { return newValue; }
    public void setNewValue(Map<String, Object> newValue) { this.newValue = newValue; }
    
    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }
    
    public String getUserAgent() { return userAgent; }
    public void setUserAgent(String userAgent) { this.userAgent = userAgent; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

### SystemSetting Entity

```java
package com.bookstore.admin.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "system_settings", indexes = {
    @Index(name = "idx_system_settings_key", columnList = "key"),
    @Index(name = "idx_system_settings_category", columnList = "category")
})
public class SystemSetting {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "key", unique = true, nullable = false, length = 100)
    private String key;
    
    @Column(name = "value", nullable = false, columnDefinition = "TEXT")
    private String value;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false, length = 20)
    private SettingType type;
    
    @Column(name = "description", columnDefinition = "TEXT")
    private String description;
    
    @Column(name = "category", length = 50)
    private String category; // 'general', 'payment', 'shipping', 'email', etc.
    
    @Column(name = "is_public", nullable = false)
    private Boolean isPublic = false; // Can be accessed without admin role
    
    @Column(name = "updated_by")
    private Long updatedBy;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public SystemSetting() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getKey() { return key; }
    public void setKey(String key) { this.key = key; }
    
    public String getValue() { return value; }
    public void setValue(String value) { this.value = value; }
    
    public SettingType getType() { return type; }
    public void setType(SettingType type) { this.type = type; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    
    public Boolean getIsPublic() { return isPublic; }
    public void setIsPublic(Boolean isPublic) { this.isPublic = isPublic; }
    
    public Long getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(Long updatedBy) { this.updatedBy = updatedBy; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

## API Endpoints

### 1. Get Admin Dashboard

**Endpoint**: `GET /api/v1/admin/dashboard`

**Description**: Get admin dashboard statistics and overview.

**Authentication**: Required (API Key with ADMIN role)

**Response** (200 OK):
```json
{
  "summary": {
    "totalUsers": 1000,
    "totalBooks": 5000,
    "totalOrders": 500,
    "totalRevenue": 25000.00,
    "pendingApprovals": 15,
    "pendingReviews": 10
  },
  "recentActivity": [
    {
      "type": "book_approval",
      "description": "Book 'The Great Book' approved",
      "timestamp": "2025-12-26T18:30:00Z"
    },
    {
      "type": "order_placed",
      "description": "New order ORD-20251226-00001",
      "timestamp": "2025-12-26T18:25:00Z"
    }
  ],
  "charts": {
    "revenue": {
      "last7Days": [1000, 1200, 1500, 1300, 1400, 1600, 1800],
      "last30Days": 45000
    },
    "orders": {
      "last7Days": [20, 25, 30, 28, 32, 35, 40],
      "last30Days": 500
    }
  }
}
```

---

### 2. Approve Book Listing

**Endpoint**: `POST /api/v1/admin/books/{bookId}/approve`

**Description**: Approve a book listing (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "notes": "Book approved after review"
}
```

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "status": "approved",
  "approvedBy": 1,
  "approvedAt": "2025-12-26T18:30:00Z",
  "message": "Book approved successfully"
}
```

**Approval Flow**:
1. Update book status in Catalog Service
2. Create approval record
3. Log audit event
4. Send notification to seller
5. Index book in Search Service

---

### 3. Reject Book Listing

**Endpoint**: `POST /api/v1/admin/books/{bookId}/reject`

**Description**: Reject a book listing (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "reason": "Inappropriate content",
  "notes": "Book contains inappropriate content"
}
```

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "status": "rejected",
  "rejectedBy": 1,
  "rejectedAt": "2025-12-26T18:30:00Z",
  "reason": "Inappropriate content",
  "message": "Book rejected successfully"
}
```

---

### 4. Get Pending Book Approvals

**Endpoint**: `GET /api/v1/admin/books/pending`

**Description**: Get list of books pending approval (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `sellerId` (long, optional): Filter by seller

**Response** (200 OK):
```json
{
  "content": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "The Great Book",
      "isbn": "9780123456789",
      "sellerId": 2,
      "sellerName": "John Seller",
      "submittedAt": "2025-12-26T10:00:00Z",
      "status": "PENDING"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 15,
  "totalPages": 1
}
```

---

### 5. Update Book Price (Admin Override)

**Endpoint**: `PUT /api/v1/admin/books/{bookId}/price`

**Description**: Update book price with admin override (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `bookId` (string): Book ID

**Request Body**:
```json
{
  "price": 34.99,
  "originalPrice": 39.99,
  "reason": "Price correction",
  "notes": "Correcting pricing error"
}
```

**Response** (200 OK):
```json
{
  "bookId": "507f1f77bcf86cd799439011",
  "previousPrice": 29.99,
  "newPrice": 34.99,
  "message": "Book price updated successfully"
}
```

---

### 6. Get Inventory Overview

**Endpoint**: `GET /api/v1/admin/inventory/overview`

**Description**: Get inventory overview statistics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Response** (200 OK):
```json
{
  "totalBooks": 5000,
  "totalStock": 250000,
  "availableStock": 200000,
  "reservedStock": 10000,
  "soldStock": 40000,
  "lowStockBooks": 25,
  "outOfStockBooks": 5,
  "totalValue": 7500000.00,
  "topSellingBooks": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "The Great Book",
      "soldStock": 500
    }
  ]
}
```

---

### 7. Get Orders Overview

**Endpoint**: `GET /api/v1/admin/orders/overview`

**Description**: Get orders overview statistics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)

**Response** (200 OK):
```json
{
  "totalOrders": 500,
  "totalRevenue": 25000.00,
  "averageOrderValue": 50.00,
  "statusBreakdown": {
    "PLACED": 10,
    "CONFIRMED": 20,
    "PROCESSING": 15,
    "SHIPPED": 200,
    "DELIVERED": 250,
    "CANCELLED": 5
  },
  "recentOrders": 50,
  "pendingOrders": 45
}
```

---

### 8. Get Users Overview

**Endpoint**: `GET /api/v1/admin/users/overview`

**Description**: Get users overview statistics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Response** (200 OK):
```json
{
  "totalUsers": 1000,
  "activeUsers": 800,
  "inactiveUsers": 200,
  "roleBreakdown": {
    "CUSTOMER": 900,
    "SELLER": 80,
    "ADMIN": 10,
    "MODERATOR": 10
  },
  "newUsersLast30Days": 50,
  "verifiedUsers": 750
}
```

---

### 9. Create Coupon Code

**Endpoint**: `POST /api/v1/admin/coupons`

**Description**: Create a new coupon code (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Request Body**:
```json
{
  "code": "SAVE20",
  "name": "20% Off Sale",
  "description": "Get 20% off on all books",
  "discountType": "percentage",
  "discountValue": 20,
  "minPurchaseAmount": 50.00,
  "maxDiscountAmount": 100.00,
  "applicableCategories": ["507f1f77bcf86cd799439013"],
  "usageLimit": 1000,
  "userLimit": 1,
  "validFrom": "2025-12-26T00:00:00Z",
  "validTo": "2026-01-26T23:59:59Z",
  "isActive": true
}
```

**Response** (201 Created):
```json
{
  "couponId": 1,
  "code": "SAVE20",
  "name": "20% Off Sale",
  "message": "Coupon created successfully"
}
```

---

### 10. List All Coupons

**Endpoint**: `GET /api/v1/admin/coupons`

**Description**: Get list of all coupons (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `isActive` (boolean, optional): Filter by active status

**Response** (200 OK):
```json
{
  "content": [
    {
      "couponId": 1,
      "code": "SAVE20",
      "name": "20% Off Sale",
      "discountType": "percentage",
      "discountValue": 20,
      "usageCount": 150,
      "usageLimit": 1000,
      "validFrom": "2025-12-26T00:00:00Z",
      "validTo": "2026-01-26T23:59:59Z",
      "isActive": true,
      "createdAt": "2025-12-26T10:00:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 10,
  "totalPages": 1
}
```

---

### 11. Update Coupon

**Endpoint**: `PUT /api/v1/admin/coupons/{couponId}`

**Description**: Update coupon details (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `couponId` (Long): Coupon ID

**Request Body**: (Same as create, all fields optional)

**Response** (200 OK):
```json
{
  "couponId": 1,
  "code": "SAVE20",
  "message": "Coupon updated successfully"
}
```

---

### 12. Delete Coupon

**Endpoint**: `DELETE /api/v1/admin/coupons/{couponId}`

**Description**: Delete a coupon (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `couponId` (Long): Coupon ID

**Response** (200 OK):
```json
{
  "message": "Coupon deleted successfully"
}
```

---

### 13. Get Audit Logs

**Endpoint**: `GET /api/v1/admin/audit-logs`

**Description**: Get audit logs with pagination and filters (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `userId` (long, optional): Filter by user
- `action` (string, optional): Filter by action
- `resourceType` (string, optional): Filter by resource type
- `startDate` (date, optional)
- `endDate` (date, optional)

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": 1,
      "userId": 1,
      "userName": "Admin User",
      "action": "book_approve",
      "resourceType": "book",
      "resourceId": "507f1f77bcf86cd799439011",
      "oldValue": {
        "status": "pending"
      },
      "newValue": {
        "status": "approved"
      },
      "ipAddress": "192.168.1.1",
      "createdAt": "2025-12-26T18:30:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 500,
  "totalPages": 25
}
```

---

### 14. Update System Settings

**Endpoint**: `POST /api/v1/admin/settings`

**Description**: Update system settings (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Request Body**:
```json
{
  "settings": [
    {
      "key": "site_name",
      "value": "BookStore",
      "type": "string"
    },
    {
      "key": "max_cart_items",
      "value": "50",
      "type": "number"
    },
    {
      "key": "enable_registration",
      "value": "true",
      "type": "boolean"
    }
  ]
}
```

**Response** (200 OK):
```json
{
  "updated": 3,
  "message": "System settings updated successfully"
}
```

---

### 15. Get System Settings

**Endpoint**: `GET /api/v1/admin/settings`

**Description**: Get system settings (admin can see all, others see public only).

**Authentication**: Required (API Key)

**Query Parameters**:
- `category` (string, optional): Filter by category

**Response** (200 OK):
```json
{
  "settings": [
    {
      "key": "site_name",
      "value": "BookStore",
      "type": "string",
      "category": "general",
      "description": "Site name",
      "isPublic": true
    },
    {
      "key": "max_cart_items",
      "value": "50",
      "type": "number",
      "category": "cart",
      "description": "Maximum items in cart",
      "isPublic": false
    }
  ]
}
```

## Audit Logging

### Logged Actions

- Book approval/rejection
- Price updates
- Coupon creation/update/deletion
- User role changes
- System setting updates
- Order status changes
- Payment refunds

### Audit Log Format

Each audit log entry includes:
- User who performed action
- Action type
- Resource type and ID
- Old and new values
- Timestamp
- IP address and user agent

## Integration Points

### With Catalog Service

- **Book Approval**: Update book status
- **Price Updates**: Update book prices

### With Cart Service

- **Coupon Management**: Validate and apply coupons
- **Coupon Usage**: Track coupon usage

### With Auth Service

- **User Management**: Get user information
- **Role Validation**: Verify admin permissions

## Error Handling

### Common Error Codes

- `UNAUTHORIZED`: User lacks admin permissions
- `BOOK_NOT_FOUND`: Book not found
- `COUPON_ALREADY_EXISTS`: Coupon code already exists
- `INVALID_COUPON_DATES`: Invalid coupon validity dates
- `SETTING_NOT_FOUND`: System setting not found

## Performance Optimization

### Caching

- Cache system settings (TTL: 1 hour)
- Cache dashboard statistics (TTL: 5 minutes)
- Invalidate cache on updates

### Database Optimization

- Indexes on frequently queried fields
- Partitioning audit logs by date
- Archive old audit logs

## Monitoring

### Metrics

- Pending approvals count
- Coupon usage rate
- Audit log entries per day
- Admin actions per user

### Alerts

- High pending approval count
- Coupon expiration warnings
- Unusual admin activity
- System setting changes

