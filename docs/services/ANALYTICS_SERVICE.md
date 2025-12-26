# Analytics/Reporting Service Documentation

## Overview

The Analytics/Reporting Service provides comprehensive analytics and reporting capabilities including sales reports, revenue metrics, popular books analysis, category and author performance, and custom report generation. It uses PostgreSQL for structured reporting data and aggregations.

## Database Schema (JPA Entities)

### BookSales Entity

```java
package com.bookstore.analytics.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "book_sales", indexes = {
    @Index(name = "idx_book_sales_book_id", columnList = "book_id"),
    @Index(name = "idx_book_sales_order_date", columnList = "order_date"),
    @Index(name = "idx_book_sales_order_id", columnList = "order_id")
})
public class BookSales {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "book_id", nullable = false, length = 50)
    private String bookId;
    
    @Column(name = "order_id", nullable = false)
    private Long orderId;
    
    @Column(name = "quantity", nullable = false)
    private Integer quantity;
    
    @Column(name = "unit_price", nullable = false, precision = 10, scale = 2)
    private BigDecimal unitPrice;
    
    @Column(name = "subtotal", nullable = false, precision = 10, scale = 2)
    private BigDecimal subtotal;
    
    @Column(name = "order_date", nullable = false)
    private LocalDate orderDate;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public BookSales() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public Long getOrderId() { return orderId; }
    public void setOrderId(Long orderId) { this.orderId = orderId; }
    
    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    
    public BigDecimal getUnitPrice() { return unitPrice; }
    public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }
    
    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }
    
    public LocalDate getOrderDate() { return orderDate; }
    public void setOrderDate(LocalDate orderDate) { this.orderDate = orderDate; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

**Note**: Materialized views (sales_reports, category_performance, author_performance) are typically handled as database views or computed at runtime using JPA queries. For reporting purposes, these can be created as separate entity classes that map to views, or computed using native queries and projection DTOs.

## API Endpoints

### 1. Get Sales Report

**Endpoint**: `GET /api/v1/analytics/sales/report`

**Description**: Get sales report for a date range (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, required): Start date
- `endDate` (date, required): End date
- `groupBy` (string, optional): Group by ("day", "week", "month", default: "day")
- `format` (string, optional): Response format ("json", "csv", default: "json")

**Response** (200 OK):
```json
{
  "startDate": "2025-12-01",
  "endDate": "2025-12-31",
  "groupBy": "day",
  "summary": {
    "totalOrders": 500,
    "totalRevenue": 25000.00,
    "totalSubtotal": 24000.00,
    "totalDiscount": 2000.00,
    "totalTax": 2000.00,
    "totalShipping": 1000.00,
    "averageOrderValue": 50.00
  },
  "data": [
    {
      "date": "2025-12-01",
      "orderCount": 20,
      "revenue": 1000.00,
      "averageOrderValue": 50.00
    },
    {
      "date": "2025-12-02",
      "orderCount": 25,
      "revenue": 1250.00,
      "averageOrderValue": 50.00
    }
  ],
  "trends": {
    "revenueGrowth": 15.5,
    "orderGrowth": 12.3
  }
}
```

---

### 2. Get Revenue Metrics

**Endpoint**: `GET /api/v1/analytics/sales/revenue`

**Description**: Get detailed revenue metrics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)
- `compareWithPrevious` (boolean, optional): Compare with previous period

**Response** (200 OK):
```json
{
  "period": {
    "startDate": "2025-12-01",
    "endDate": "2025-12-31"
  },
  "revenue": {
    "total": 25000.00,
    "subtotal": 24000.00,
    "discount": 2000.00,
    "tax": 2000.00,
    "shipping": 1000.00
  },
  "orders": {
    "total": 500,
    "averageOrderValue": 50.00,
    "medianOrderValue": 45.00
  },
  "comparison": {
    "previousPeriod": {
      "startDate": "2025-11-01",
      "endDate": "2025-11-30",
      "totalRevenue": 22000.00,
      "totalOrders": 450
    },
    "revenueChange": 13.64,
    "orderChange": 11.11
  },
  "breakdown": {
    "byPaymentMethod": {
      "razorpay": 15000.00,
      "stripe": 10000.00
    },
    "byDayOfWeek": {
      "Monday": 3500.00,
      "Tuesday": 3800.00,
      "Wednesday": 4000.00,
      "Thursday": 4200.00,
      "Friday": 4500.00,
      "Saturday": 3000.00,
      "Sunday": 2000.00
    }
  }
}
```

---

### 3. Get Popular Books

**Endpoint**: `GET /api/v1/analytics/books/popular`

**Description**: Get popular books based on sales and views (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `limit` (int, default: 10): Number of books to return
- `period` (string, optional): Time period ("day", "week", "month", "year", "all")
- `metric` (string, optional): Sort by ("sales", "revenue", "views", default: "sales")

**Response** (200 OK):
```json
{
  "period": "month",
  "books": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "The Great Book",
      "isbn": "9780123456789",
      "sales": 500,
      "revenue": 14995.00,
      "views": 5000,
      "rating": 4.5,
      "rank": 1
    },
    {
      "bookId": "507f1f77bcf86cd799439012",
      "title": "Another Great Book",
      "isbn": "9780123456790",
      "sales": 400,
      "revenue": 11996.00,
      "views": 4000,
      "rating": 4.3,
      "rank": 2
    }
  ]
}
```

---

### 4. Get Bestsellers

**Endpoint**: `GET /api/v1/analytics/books/bestsellers`

**Description**: Get bestseller books (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `limit` (int, default: 10)
- `period` (string, optional): Time period
- `category` (string, optional): Filter by category ID

**Response** (200 OK):
```json
{
  "period": "month",
  "bestsellers": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "The Great Book",
      "isbn": "9780123456789",
      "quantitySold": 500,
      "revenue": 14995.00,
      "rank": 1,
      "previousRank": 2,
      "rankChange": 1
    }
  ]
}
```

---

### 5. Get Category Performance

**Endpoint**: `GET /api/v1/analytics/categories/performance`

**Description**: Get performance metrics by category (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)
- `limit` (int, optional): Number of top categories

**Response** (200 OK):
```json
{
  "categories": [
    {
      "categoryId": "507f1f77bcf86cd799439013",
      "categoryName": "Fiction",
      "orderCount": 200,
      "quantitySold": 1000,
      "totalRevenue": 30000.00,
      "averagePrice": 30.00,
      "percentageOfTotalRevenue": 40.0,
      "rank": 1
    },
    {
      "categoryId": "507f1f77bcf86cd799439014",
      "categoryName": "Mystery",
      "orderCount": 150,
      "quantitySold": 750,
      "totalRevenue": 22500.00,
      "averagePrice": 30.00,
      "percentageOfTotalRevenue": 30.0,
      "rank": 2
    }
  ],
  "summary": {
    "totalCategories": 10,
    "totalRevenue": 75000.00,
    "totalOrders": 500
  }
}
```

---

### 6. Get Author Performance

**Endpoint**: `GET /api/v1/analytics/authors/performance`

**Description**: Get performance metrics by author (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)
- `limit` (int, optional): Number of top authors

**Response** (200 OK):
```json
{
  "authors": [
    {
      "authorId": "507f1f77bcf86cd799439012",
      "authorName": "John Author",
      "orderCount": 100,
      "quantitySold": 500,
      "totalRevenue": 15000.00,
      "bookCount": 5,
      "averageRevenuePerBook": 3000.00,
      "rank": 1
    }
  ],
  "summary": {
    "totalAuthors": 50,
    "totalRevenue": 25000.00
  }
}
```

---

### 7. Get User Activity Metrics

**Endpoint**: `GET /api/v1/analytics/users/activity`

**Description**: Get user activity metrics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)
- `groupBy` (string, optional): Group by ("day", "week", "month")

**Response** (200 OK):
```json
{
  "period": {
    "startDate": "2025-12-01",
    "endDate": "2025-12-31"
  },
  "summary": {
    "totalUsers": 1000,
    "activeUsers": 800,
    "newUsers": 50,
    "returningUsers": 750,
    "averageOrdersPerUser": 0.5,
    "averageRevenuePerUser": 25.00
  },
  "activity": {
    "registrations": [
      {
        "date": "2025-12-01",
        "count": 5
      }
    ],
    "logins": [
      {
        "date": "2025-12-01",
        "count": 100
      }
    ],
    "orders": [
      {
        "date": "2025-12-01",
        "count": 20
      }
    ]
  },
  "userSegments": {
    "highValue": 50,
    "mediumValue": 200,
    "lowValue": 750
  }
}
```

---

### 8. Get Order Trends

**Endpoint**: `GET /api/v1/analytics/orders/trends`

**Description**: Get order trends and patterns (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)
- `groupBy` (string, optional): Group by ("day", "week", "month")

**Response** (200 OK):
```json
{
  "period": {
    "startDate": "2025-12-01",
    "endDate": "2025-12-31"
  },
  "trends": {
    "orderCount": {
      "current": 500,
      "previous": 450,
      "change": 11.11,
      "trend": "up"
    },
    "averageOrderValue": {
      "current": 50.00,
      "previous": 48.00,
      "change": 4.17,
      "trend": "up"
    },
    "cancellationRate": {
      "current": 2.0,
      "previous": 2.5,
      "change": -20.0,
      "trend": "down"
    }
  },
  "data": [
    {
      "date": "2025-12-01",
      "orderCount": 20,
      "revenue": 1000.00,
      "averageOrderValue": 50.00
    }
  ],
  "patterns": {
    "peakDay": "Friday",
    "peakHour": "18:00",
    "seasonalTrend": "increasing"
  }
}
```

---

### 9. Get Inventory Turnover

**Endpoint**: `GET /api/v1/analytics/inventory/turnover`

**Description**: Get inventory turnover metrics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)

**Response** (200 OK):
```json
{
  "period": {
    "startDate": "2025-12-01",
    "endDate": "2025-12-31"
  },
  "summary": {
    "totalStock": 250000,
    "soldStock": 40000,
    "turnoverRate": 16.0,
    "averageDaysToSell": 22.8
  },
  "byCategory": [
    {
      "categoryId": "507f1f77bcf86cd799439013",
      "categoryName": "Fiction",
      "turnoverRate": 20.0,
      "averageDaysToSell": 18.25
    }
  ],
  "slowMoving": [
    {
      "bookId": "507f1f77bcf86cd799439015",
      "title": "Slow Book",
      "daysInStock": 365,
      "quantitySold": 10
    }
  ],
  "fastMoving": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "Fast Book",
      "daysInStock": 5,
      "quantitySold": 500
    }
  ]
}
```

---

### 10. Get Payment Method Distribution

**Endpoint**: `GET /api/v1/analytics/payments/methods`

**Description**: Get payment method distribution and statistics (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `startDate` (date, optional)
- `endDate` (date, optional)

**Response** (200 OK):
```json
{
  "period": {
    "startDate": "2025-12-01",
    "endDate": "2025-12-31"
  },
  "distribution": {
    "razorpay": {
      "count": 300,
      "amount": 15000.00,
      "percentage": 60.0,
      "averageAmount": 50.00,
      "successRate": 96.0
    },
    "stripe": {
      "count": 200,
      "amount": 10000.00,
      "percentage": 40.0,
      "averageAmount": 50.00,
      "successRate": 94.0
    }
  },
  "summary": {
    "totalPayments": 500,
    "totalAmount": 25000.00,
    "overallSuccessRate": 95.2
  }
}
```

---

### 11. Get Analytics Dashboard Data

**Endpoint**: `GET /api/v1/analytics/dashboard`

**Description**: Get comprehensive dashboard data (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `period` (string, optional): Time period ("day", "week", "month", "year", default: "month")

**Response** (200 OK):
```json
{
  "period": "month",
  "overview": {
    "revenue": {
      "current": 25000.00,
      "previous": 22000.00,
      "change": 13.64
    },
    "orders": {
      "current": 500,
      "previous": 450,
      "change": 11.11
    },
    "users": {
      "current": 1000,
      "previous": 950,
      "change": 5.26
    },
    "books": {
      "current": 5000,
      "previous": 4800,
      "change": 4.17
    }
  },
  "charts": {
    "revenue": {
      "labels": ["Week 1", "Week 2", "Week 3", "Week 4"],
      "data": [6000, 6500, 7000, 5500]
    },
    "orders": {
      "labels": ["Week 1", "Week 2", "Week 3", "Week 4"],
      "data": [120, 130, 140, 110]
    }
  },
  "topProducts": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "The Great Book",
      "sales": 500,
      "revenue": 14995.00
    }
  ],
  "alerts": [
    {
      "type": "low_stock",
      "message": "25 books have low stock",
      "count": 25
    }
  ]
}
```

---

### 12. Generate Custom Report

**Endpoint**: `POST /api/v1/analytics/reports/generate`

**Description**: Generate a custom analytics report (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Request Body**:
```json
{
  "name": "Monthly Sales Report",
  "startDate": "2025-12-01",
  "endDate": "2025-12-31",
  "metrics": [
    "revenue",
    "orders",
    "top_books",
    "category_performance"
  ],
  "filters": {
    "categories": ["507f1f77bcf86cd799439013"],
    "paymentMethods": ["razorpay"]
  },
  "format": "pdf",
  "emailTo": "admin@bookstore.com"
}
```

**Response** (202 Accepted):
```json
{
  "reportId": "RPT-20251226-00001",
  "status": "generating",
  "estimatedCompletionTime": "2025-12-26T19:00:00Z",
  "message": "Report generation started"
}
```

**Report Formats**:
- `json`: JSON format
- `csv`: CSV format
- `pdf`: PDF format
- `excel`: Excel format

## Materialized Views Refresh

Materialized views are refreshed:
- Daily at midnight
- On-demand via admin API
- After significant data changes

## Integration Points

### With Order Service

- **Order Data**: Aggregate order statistics
- **Revenue Data**: Calculate revenue metrics

### With Catalog Service

- **Book Data**: Get book information for reports
- **Category Data**: Get category information

### With Payment Service

- **Payment Data**: Aggregate payment statistics
- **Payment Methods**: Get payment method distribution

## Performance Optimization

### Caching

- Cache dashboard data (TTL: 5 minutes)
- Cache popular reports (TTL: 1 hour)
- Cache materialized view results

### Database Optimization

- Materialized views for common queries
- Indexes on aggregated fields
- Partitioning by date for time-series data

## Monitoring

### Metrics

- Report generation time
- Query performance
- Cache hit rate
- Materialized view refresh time

### Alerts

- Slow report generation
- Materialized view refresh failures
- High query latency

