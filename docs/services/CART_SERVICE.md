# Cart Service Documentation

## Overview

The Cart Service manages user shopping carts, including adding/removing items, price calculations, coupon application, and cart validation. It uses MongoDB for flexible cart structures that can accommodate varying user preferences and session data.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.cart.entity;

public enum DiscountType {
    PERCENTAGE, FIXED
}

public enum CartAction {
    CREATED, UPDATED, ABANDONED, CONVERTED
}
```

### CartItem Embeddable

```java
package com.bookstore.cart.entity;

import jakarta.persistence.Embeddable;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Embeddable
public class CartItem {
    private String bookId; // Reference to book
    private Integer quantity;
    private BigDecimal price; // Price at time of adding to cart
    
    @CreationTimestamp
    private LocalDateTime addedAt;
    
    @UpdateTimestamp
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public CartItem() {}
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    
    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }
    
    public LocalDateTime getAddedAt() { return addedAt; }
    public void setAddedAt(LocalDateTime addedAt) { this.addedAt = addedAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### CouponInfo Embeddable

```java
package com.bookstore.cart.entity;

import jakarta.persistence.Embeddable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Embeddable
public class CouponInfo {
    private String code;
    
    @Enumerated(EnumType.STRING)
    private DiscountType discountType;
    
    private BigDecimal discountValue;
    private LocalDateTime appliedAt;
    private LocalDateTime expiresAt;
    
    // Constructors, getters, and setters
    public CouponInfo() {}
    
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    
    public DiscountType getDiscountType() { return discountType; }
    public void setDiscountType(DiscountType discountType) { this.discountType = discountType; }
    
    public BigDecimal getDiscountValue() { return discountValue; }
    public void setDiscountValue(BigDecimal discountValue) { this.discountValue = discountValue; }
    
    public LocalDateTime getAppliedAt() { return appliedAt; }
    public void setAppliedAt(LocalDateTime appliedAt) { this.appliedAt = appliedAt; }
    
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public void setExpiresAt(LocalDateTime expiresAt) { this.expiresAt = expiresAt; }
}
```

### Cart Entity

```java
package com.bookstore.cart.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "carts", indexes = {
    @Index(name = "idx_carts_user_id", columnList = "user_id"),
    @Index(name = "idx_carts_session_id", columnList = "session_id"),
    @Index(name = "idx_carts_expires_at", columnList = "expires_at")
})
public class Cart {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "user_id")
    private Long userId; // Reference to user (null for guest carts)
    
    @Column(name = "session_id", length = 100)
    private String sessionId; // For guest carts
    
    @ElementCollection
    @CollectionTable(name = "cart_items", joinColumns = @JoinColumn(name = "cart_id"))
    private List<CartItem> items = new ArrayList<>();
    
    @Embedded
    private CouponInfo coupon;
    
    @Column(name = "subtotal", precision = 10, scale = 2)
    private BigDecimal subtotal; // Sum of all item prices
    
    @Column(name = "discount", precision = 10, scale = 2)
    private BigDecimal discount; // Discount amount from coupon
    
    @Column(name = "tax", precision = 10, scale = 2)
    private BigDecimal tax; // Calculated tax
    
    @Column(name = "shipping", precision = 10, scale = 2)
    private BigDecimal shipping; // Shipping cost
    
    @Column(name = "total", precision = 10, scale = 2)
    private BigDecimal total; // Final total
    
    @Column(name = "currency", length = 3)
    private String currency = "USD"; // "USD", "EUR", etc.
    
    @Column(name = "expires_at")
    private LocalDateTime expiresAt; // Cart expiration (30 days for users, 7 days for guests)
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Cart() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public String getSessionId() { return sessionId; }
    public void setSessionId(String sessionId) { this.sessionId = sessionId; }
    
    public List<CartItem> getItems() { return items; }
    public void setItems(List<CartItem> items) { this.items = items; }
    
    public CouponInfo getCoupon() { return coupon; }
    public void setCoupon(CouponInfo coupon) { this.coupon = coupon; }
    
    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }
    
    public BigDecimal getDiscount() { return discount; }
    public void setDiscount(BigDecimal discount) { this.discount = discount; }
    
    public BigDecimal getTax() { return tax; }
    public void setTax(BigDecimal tax) { this.tax = tax; }
    
    public BigDecimal getShipping() { return shipping; }
    public void setShipping(BigDecimal shipping) { this.shipping = shipping; }
    
    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }
    
    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }
    
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public void setExpiresAt(LocalDateTime expiresAt) { this.expiresAt = expiresAt; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### CartHistory Entity

```java
package com.bookstore.cart.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.Type;
import com.vladmihalcea.hibernate.type.json.JsonType;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "cart_history", indexes = {
    @Index(name = "idx_cart_history_user_id", columnList = "user_id, created_at"),
    @Index(name = "idx_cart_history_cart_id", columnList = "cart_id")
})
public class CartHistory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "user_id")
    private Long userId;
    
    @Column(name = "cart_id")
    private Long cartId;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "action", nullable = false, length = 20)
    private CartAction action;
    
    @Type(JsonType.class)
    @Column(name = "items", columnDefinition = "jsonb")
    private List<CartItem> items = new ArrayList<>();
    
    @Column(name = "total", precision = 10, scale = 2)
    private BigDecimal total;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public CartHistory() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public Long getCartId() { return cartId; }
    public void setCartId(Long cartId) { this.cartId = cartId; }
    
    public CartAction getAction() { return action; }
    public void setAction(CartAction action) { this.action = action; }
    
    public List<CartItem> getItems() { return items; }
    public void setItems(List<CartItem> items) { this.items = items; }
    
    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

## API Endpoints

### 1. Get User Cart

**Endpoint**: `GET /api/v1/cart`

**Description**: Get the current user's shopping cart.

**Authentication**: Required (API Key) - User cart, or session-based for guest

**Response** (200 OK):
```json
{
  "cartId": "507f1f77bcf86cd799439011",
  "userId": "507f1f77bcf86cd799439012",
  "items": [
    {
      "itemId": "item1",
      "bookId": "507f1f77bcf86cd799439013",
      "bookTitle": "The Great Book",
      "isbn": "9780123456789",
      "quantity": 2,
      "price": 29.99,
      "subtotal": 59.98,
      "image": "https://example.com/book.jpg"
    }
  ],
  "coupon": {
    "code": "SAVE20",
    "discountType": "percentage",
    "discountValue": 20,
    "discountAmount": 11.99
  },
  "subtotal": 59.98,
  "discount": 11.99,
  "tax": 4.80,
  "shipping": 5.00,
  "total": 57.79,
  "currency": "USD",
  "itemCount": 2,
  "updatedAt": "2025-12-26T18:30:00Z"
}
```

**Response** (200 OK - Empty Cart):
```json
{
  "cartId": "507f1f77bcf86cd799439011",
  "userId": "507f1f77bcf86cd799439012",
  "items": [],
  "subtotal": 0.00,
  "discount": 0.00,
  "tax": 0.00,
  "shipping": 0.00,
  "total": 0.00,
  "itemCount": 0
}
```

---

### 2. Add Item to Cart

**Endpoint**: `POST /api/v1/cart/items`

**Description**: Add a book to the cart or update quantity if already present.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "bookId": "507f1f77bcf86cd799439013",
  "quantity": 2
}
```

**Response** (200 OK):
```json
{
  "cartId": "507f1f77bcf86cd799439011",
  "item": {
    "itemId": "item1",
    "bookId": "507f1f77bcf86cd799439013",
    "bookTitle": "The Great Book",
    "quantity": 2,
    "price": 29.99,
    "subtotal": 59.98
  },
  "message": "Item added to cart successfully",
  "cartTotal": 57.79
}
```

**Error Responses**:
- `400 Bad Request`: Invalid quantity or book ID
- `404 Not Found`: Book not found
- `409 Conflict`: Book out of stock or insufficient stock

**Add Item Logic**:
1. Validate book exists and is available
2. Check inventory availability
3. If item exists in cart, update quantity
4. If new item, add to cart
5. Recalculate cart totals
6. Return updated cart

---

### 3. Update Cart Item Quantity

**Endpoint**: `PUT /api/v1/cart/items/{itemId}`

**Description**: Update the quantity of an item in the cart.

**Authentication**: Required (API Key)

**Path Parameters**:
- `itemId` (string): Cart item ID

**Request Body**:
```json
{
  "quantity": 3
}
```

**Response** (200 OK):
```json
{
  "itemId": "item1",
  "quantity": 3,
  "subtotal": 89.97,
  "message": "Item quantity updated successfully",
  "cartTotal": 87.78
}
```

**Error Responses**:
- `400 Bad Request`: Invalid quantity
- `404 Not Found`: Item not found in cart
- `409 Conflict`: Insufficient stock available

---

### 4. Remove Item from Cart

**Endpoint**: `DELETE /api/v1/cart/items/{itemId}`

**Description**: Remove an item from the cart.

**Authentication**: Required (API Key)

**Path Parameters**:
- `itemId` (string): Cart item ID

**Response** (200 OK):
```json
{
  "itemId": "item1",
  "message": "Item removed from cart successfully",
  "cartTotal": 0.00
}
```

---

### 5. Clear Entire Cart

**Endpoint**: `DELETE /api/v1/cart/items`

**Description**: Remove all items from the cart.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "message": "Cart cleared successfully",
  "cartTotal": 0.00
}
```

---

### 6. Get Cart Total

**Endpoint**: `GET /api/v1/cart/total`

**Description**: Get calculated cart total with breakdown.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "subtotal": 59.98,
  "discount": 11.99,
  "tax": 4.80,
  "shipping": 5.00,
  "total": 57.79,
  "currency": "USD",
  "breakdown": {
    "items": [
      {
        "bookId": "507f1f77bcf86cd799439013",
        "quantity": 2,
        "unitPrice": 29.99,
        "subtotal": 59.98
      }
    ],
    "coupon": {
      "code": "SAVE20",
      "discountAmount": 11.99
    },
    "taxRate": 0.08,
    "taxAmount": 4.80,
    "shippingMethod": "standard",
    "shippingCost": 5.00
  }
}
```

**Price Calculation Logic**:
1. Calculate subtotal (sum of all item prices × quantities)
2. Apply coupon discount (if applicable)
3. Calculate tax (based on subtotal after discount)
4. Calculate shipping (based on weight/quantity)
5. Calculate total (subtotal - discount + tax + shipping)

---

### 7. Apply Coupon Code

**Endpoint**: `POST /api/v1/cart/apply-coupon`

**Description**: Apply a coupon code to the cart.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "couponCode": "SAVE20"
}
```

**Response** (200 OK):
```json
{
  "coupon": {
    "code": "SAVE20",
    "discountType": "percentage",
    "discountValue": 20,
    "discountAmount": 11.99,
    "expiresAt": "2025-12-31T23:59:59Z"
  },
  "previousTotal": 71.78,
  "newTotal": 57.79,
  "savings": 11.99,
  "message": "Coupon applied successfully"
}
```

**Error Responses**:
- `400 Bad Request`: Invalid coupon code
- `404 Not Found`: Coupon not found
- `409 Conflict`: Coupon expired or already used
- `422 Unprocessable Entity`: Coupon doesn't apply to cart items

**Coupon Validation**:
1. Verify coupon exists and is active
2. Check expiration date
3. Verify usage limits (per user, total)
4. Check if coupon applies to cart items
5. Calculate discount amount
6. Apply to cart and recalculate totals

---

### 8. Remove Coupon

**Endpoint**: `DELETE /api/v1/cart/coupon`

**Description**: Remove applied coupon from cart.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "message": "Coupon removed successfully",
  "previousTotal": 57.79,
  "newTotal": 71.78
}
```

---

### 9. Validate Cart Before Checkout

**Endpoint**: `GET /api/v1/cart/validate`

**Description**: Validate cart items before proceeding to checkout. Checks availability, prices, and other constraints.

**Authentication**: Required (API Key)

**Response** (200 OK - Valid):
```json
{
  "isValid": true,
  "cartId": "507f1f77bcf86cd799439011",
  "validationResults": {
    "items": [
      {
        "bookId": "507f1f77bcf86cd799439013",
        "isAvailable": true,
        "priceMatch": true,
        "quantityAvailable": 10,
        "quantityRequested": 2
      }
    ],
    "coupon": {
      "isValid": true,
      "code": "SAVE20"
    },
    "shipping": {
      "isAvailable": true,
      "estimatedCost": 5.00
    }
  },
  "warnings": []
}
```

**Response** (200 OK - Invalid):
```json
{
  "isValid": false,
  "cartId": "507f1f77bcf86cd799439011",
  "validationResults": {
    "items": [
      {
        "bookId": "507f1f77bcf86cd799439013",
        "isAvailable": false,
        "priceMatch": true,
        "quantityAvailable": 0,
        "quantityRequested": 2,
        "errors": ["Item is out of stock"]
      },
      {
        "bookId": "507f1f77bcf86cd799439014",
        "isAvailable": true,
        "priceMatch": false,
        "currentPrice": 39.99,
        "cartPrice": 29.99,
        "errors": ["Price has changed"]
      }
    ],
    "coupon": {
      "isValid": false,
      "code": "SAVE20",
      "errors": ["Coupon has expired"]
    }
  },
  "errors": [
    "Some items are unavailable",
    "Price changes detected",
    "Coupon is invalid"
  ]
}
```

**Validation Checks**:
1. Verify all books exist and are active
2. Check inventory availability for each item
3. Verify prices haven't changed
4. Validate coupon (if applied)
5. Check shipping availability
6. Verify cart hasn't expired

---

### 10. Merge Guest Cart with User Cart

**Endpoint**: `POST /api/v1/cart/merge`

**Description**: Merge a guest cart (identified by session ID) with a user cart after login.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "sessionId": "guest_session_abc123"
}
```

**Response** (200 OK):
```json
{
  "message": "Cart merged successfully",
  "mergedItems": 2,
  "removedItems": 0,
  "cart": {
    "cartId": "507f1f77bcf86cd799439011",
    "itemCount": 3,
    "total": 87.78
  }
}
```

**Merge Logic**:
1. Find guest cart by session ID
2. For each item in guest cart:
   - If same book exists in user cart, update quantity
   - If different book, add to user cart
3. Apply best coupon (if both have coupons)
4. Delete guest cart
5. Recalculate totals

## Price Calculation Details

### Subtotal Calculation

```
subtotal = Σ(item.price × item.quantity)
```

### Discount Calculation

**Percentage Discount**:
```
discount = subtotal × (discountValue / 100)
```

**Fixed Discount**:
```
discount = min(discountValue, subtotal)
```

### Tax Calculation

```
tax = (subtotal - discount) × taxRate
```

Tax rate varies by location (state/country).

### Shipping Calculation

Shipping cost depends on:
- Total weight of items
- Shipping method (standard, express, overnight)
- Destination address
- Free shipping thresholds

```
if (subtotal - discount) >= freeShippingThreshold:
    shipping = 0
else:
    shipping = calculateShipping(weight, method, destination)
```

### Total Calculation

```
total = subtotal - discount + tax + shipping
```

## Cart Expiration

### User Carts
- Expiration: 30 days of inactivity
- Auto-cleanup of expired carts
- Items removed from expired carts

### Guest Carts
- Expiration: 7 days
- TTL index automatically removes expired carts
- Session-based identification

## Integration Points

### With Catalog Service

- **Get Book Details**: Fetch book information for cart items
- **Price Verification**: Verify current prices match cart prices
- **Book Availability**: Check if books are still available

### With Inventory Service

- **Stock Check**: Verify stock availability before checkout
- **Reservation**: Reserve stock when proceeding to checkout
- **Availability Updates**: Real-time stock status

### With Order Service

- **Cart to Order**: Convert cart to order
- **Order Creation**: Clear cart after successful order
- **Order Failure**: Restore cart items if order fails

### With Admin Service

- **Coupon Validation**: Validate coupon codes
- **Coupon Application**: Apply discount rules
- **Coupon Usage Tracking**: Track coupon usage

## Error Handling

### Common Error Codes

- `CART_NOT_FOUND`: Cart not found for user
- `ITEM_NOT_FOUND`: Item not found in cart
- `INVALID_QUANTITY`: Quantity must be positive
- `INSUFFICIENT_STOCK`: Not enough stock available
- `PRICE_CHANGED`: Book price has changed
- `COUPON_INVALID`: Coupon code is invalid or expired
- `COUPON_ALREADY_APPLIED`: Coupon already applied
- `CART_EXPIRED`: Cart has expired

## Performance Optimization

### Caching

- Cache cart data (TTL: 5 minutes)
- Cache book prices (TTL: 1 hour)
- Invalidate cache on cart updates

### Database Optimization

- Indexes on userId and sessionId
- TTL index for automatic expiration
- Denormalized book data in cart items

## Monitoring

### Metrics

- Cart abandonment rate
- Average items per cart
- Average cart value
- Coupon usage rate
- Cart-to-order conversion rate

### Alerts

- High cart abandonment rate
- Frequent price mismatch errors
- Coupon validation failures

