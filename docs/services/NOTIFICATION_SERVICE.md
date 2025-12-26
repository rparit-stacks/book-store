# Notification Service Documentation

## Overview

The Notification Service handles sending notifications via email, SMS, and push notifications. It uses MongoDB for flexible message formats, templates, and delivery status tracking. The service supports multiple notification channels and provides delivery status tracking.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.notification.entity;

public enum NotificationType {
    EMAIL, SMS, PUSH, IN_APP
}

public enum NotificationStatus {
    PENDING, SENT, DELIVERED, FAILED, READ
}

public enum NotificationCategory {
    ORDER, PAYMENT, SHIPPING, PROMOTION, SYSTEM
}
```

### RecipientInfo Embeddable

```java
package com.bookstore.notification.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class RecipientInfo {
    private String email;
    private String phone;
    private String pushToken;
    
    // Constructors, getters, and setters
    public RecipientInfo() {}
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public String getPushToken() { return pushToken; }
    public void setPushToken(String pushToken) { this.pushToken = pushToken; }
}
```

### Notification Entity

```java
package com.bookstore.notification.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.annotations.Type;
import com.vladmihalcea.hibernate.type.json.JsonType;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@Entity
@Table(name = "notifications", indexes = {
    @Index(name = "idx_notifications_user_id_created_at", columnList = "user_id, created_at"),
    @Index(name = "idx_notifications_status", columnList = "status"),
    @Index(name = "idx_notifications_type_status", columnList = "type, status"),
    @Index(name = "idx_notifications_scheduled_at", columnList = "scheduled_at")
})
public class Notification {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "user_id")
    private Long userId; // Reference to user (null for system notifications)
    
    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false, length = 20)
    private NotificationType type; // "email", "sms", "push", "in_app"
    
    @Enumerated(EnumType.STRING)
    @Column(name = "category", length = 50)
    private NotificationCategory category; // "order", "payment", "shipping", "promotion", "system"
    
    @Column(name = "title", length = 255)
    private String title;
    
    @Column(name = "message", columnDefinition = "TEXT")
    private String message;
    
    @Type(JsonType.class)
    @Column(name = "content", columnDefinition = "jsonb")
    private Map<String, Object> content = new HashMap<>(); // Rich content for email/push
    
    @Embedded
    private RecipientInfo recipient;
    
    @Column(name = "template_id", length = 100)
    private String templateId; // Reference to notification template
    
    @Type(JsonType.class)
    @Column(name = "template_data", columnDefinition = "jsonb")
    private Map<String, Object> templateData = new HashMap<>(); // Data for template rendering
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private NotificationStatus status = NotificationStatus.PENDING;
    
    @Column(name = "delivery_attempts", nullable = false)
    private Integer deliveryAttempts = 0;
    
    @Column(name = "scheduled_at")
    private LocalDateTime scheduledAt; // For scheduled notifications
    
    @Column(name = "sent_at")
    private LocalDateTime sentAt;
    
    @Column(name = "delivered_at")
    private LocalDateTime deliveredAt;
    
    @Column(name = "read_at")
    private LocalDateTime readAt;
    
    @Column(name = "error", columnDefinition = "TEXT")
    private String error; // Error message if failed
    
    @Type(JsonType.class)
    @Column(name = "metadata", columnDefinition = "jsonb")
    private Map<String, Object> metadata = new HashMap<>(); // Additional metadata
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public Notification() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public NotificationType getType() { return type; }
    public void setType(NotificationType type) { this.type = type; }
    
    public NotificationCategory getCategory() { return category; }
    public void setCategory(NotificationCategory category) { this.category = category; }
    
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
    
    public Map<String, Object> getContent() { return content; }
    public void setContent(Map<String, Object> content) { this.content = content; }
    
    public RecipientInfo getRecipient() { return recipient; }
    public void setRecipient(RecipientInfo recipient) { this.recipient = recipient; }
    
    public String getTemplateId() { return templateId; }
    public void setTemplateId(String templateId) { this.templateId = templateId; }
    
    public Map<String, Object> getTemplateData() { return templateData; }
    public void setTemplateData(Map<String, Object> templateData) { this.templateData = templateData; }
    
    public NotificationStatus getStatus() { return status; }
    public void setStatus(NotificationStatus status) { this.status = status; }
    
    public Integer getDeliveryAttempts() { return deliveryAttempts; }
    public void setDeliveryAttempts(Integer deliveryAttempts) { this.deliveryAttempts = deliveryAttempts; }
    
    public LocalDateTime getScheduledAt() { return scheduledAt; }
    public void setScheduledAt(LocalDateTime scheduledAt) { this.scheduledAt = scheduledAt; }
    
    public LocalDateTime getSentAt() { return sentAt; }
    public void setSentAt(LocalDateTime sentAt) { this.sentAt = sentAt; }
    
    public LocalDateTime getDeliveredAt() { return deliveredAt; }
    public void setDeliveredAt(LocalDateTime deliveredAt) { this.deliveredAt = deliveredAt; }
    
    public LocalDateTime getReadAt() { return readAt; }
    public void setReadAt(LocalDateTime readAt) { this.readAt = readAt; }
    
    public String getError() { return error; }
    public void setError(String error) { this.error = error; }
    
    public Map<String, Object> getMetadata() { return metadata; }
    public void setMetadata(Map<String, Object> metadata) { this.metadata = metadata; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### NotificationTemplate Entity

```java
package com.bookstore.notification.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "notification_templates", indexes = {
    @Index(name = "idx_notification_templates_template_id", columnList = "template_id", unique = true),
    @Index(name = "idx_notification_templates_type_category", columnList = "type, category")
})
public class NotificationTemplate {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "template_id", unique = true, nullable = false, length = 100)
    private String templateId; // Unique template identifier
    
    @Column(name = "name", nullable = false, length = 255)
    private String name;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false, length = 20)
    private NotificationType type; // "email", "sms", "push"
    
    @Enumerated(EnumType.STRING)
    @Column(name = "category", length = 50)
    private NotificationCategory category;
    
    @Column(name = "subject", length = 255)
    private String subject; // For email
    
    @Column(name = "body", columnDefinition = "TEXT")
    private String body; // Template body with placeholders
    
    @Column(name = "html_body", columnDefinition = "TEXT")
    private String htmlBody; // HTML version for email
    
    @ElementCollection
    @CollectionTable(name = "template_variables", joinColumns = @JoinColumn(name = "template_id"))
    @Column(name = "variable")
    private List<String> variables = new ArrayList<>(); // List of required variables
    
    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public NotificationTemplate() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getTemplateId() { return templateId; }
    public void setTemplateId(String templateId) { this.templateId = templateId; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public NotificationType getType() { return type; }
    public void setType(NotificationType type) { this.type = type; }
    
    public NotificationCategory getCategory() { return category; }
    public void setCategory(NotificationCategory category) { this.category = category; }
    
    public String getSubject() { return subject; }
    public void setSubject(String subject) { this.subject = subject; }
    
    public String getBody() { return body; }
    public void setBody(String body) { this.body = body; }
    
    public String getHtmlBody() { return htmlBody; }
    public void setHtmlBody(String htmlBody) { this.htmlBody = htmlBody; }
    
    public List<String> getVariables() { return variables; }
    public void setVariables(List<String> variables) { this.variables = variables; }
    
    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### Notification Preferences Collection

```javascript
{
  _id: ObjectId,
  userId: ObjectId,
  preferences: {
    email: {
      enabled: Boolean,
      categories: [String] // Categories user wants to receive
    },
    sms: {
      enabled: Boolean,
      categories: [String]
    },
    push: {
      enabled: Boolean,
      categories: [String]
    },
    inApp: {
      enabled: Boolean,
      categories: [String]
    }
  },
  updatedAt: Date
}

// Indexes
db.notification_preferences.createIndex({ userId: 1 }, { unique: true });
```

## API Endpoints

### 1. Send Notification (Internal)

**Endpoint**: `POST /api/v1/notifications/send`

**Description**: Send a notification (internal service use).

**Authentication**: Required (API Key - Internal services)

**Request Body**:
```json
{
  "userId": "507f1f77bcf86cd799439012",
  "type": "email",
  "category": "order",
  "templateId": "order_confirmation",
  "templateData": {
    "orderNumber": "ORD-20251226-00001",
    "total": 57.79,
    "items": [
      {
        "title": "The Great Book",
        "quantity": 2
      }
    ]
  },
  "recipient": {
    "email": "user@example.com"
  },
  "scheduledAt": null
}
```

**Response** (201 Created):
```json
{
  "notificationId": "507f1f77bcf86cd799439011",
  "status": "pending",
  "message": "Notification queued for sending"
}
```

---

### 2. Send Email Notification

**Endpoint**: `POST /api/v1/notifications/email`

**Description**: Send an email notification directly.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "to": "user@example.com",
  "subject": "Order Confirmation",
  "body": "Your order has been confirmed.",
  "htmlBody": "<html><body><h1>Order Confirmed</h1><p>Your order ORD-20251226-00001 has been confirmed.</p></body></html>",
  "templateId": "order_confirmation",
  "templateData": {
    "orderNumber": "ORD-20251226-00001"
  }
}
```

**Response** (201 Created):
```json
{
  "notificationId": "507f1f77bcf86cd799439011",
  "type": "email",
  "status": "sent",
  "sentAt": "2025-12-26T18:30:00Z"
}
```

---

### 3. Send SMS Notification

**Endpoint**: `POST /api/v1/notifications/sms`

**Description**: Send an SMS notification.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "to": "+1234567890",
  "message": "Your order ORD-20251226-00001 has been confirmed. Total: $57.79",
  "templateId": "order_confirmation_sms",
  "templateData": {
    "orderNumber": "ORD-20251226-00001",
    "total": 57.79
  }
}
```

**Response** (201 Created):
```json
{
  "notificationId": "507f1f77bcf86cd799439011",
  "type": "sms",
  "status": "sent",
  "sentAt": "2025-12-26T18:30:00Z"
}
```

---

### 4. Send Push Notification

**Endpoint**: `POST /api/v1/notifications/push`

**Description**: Send a push notification.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "userId": "507f1f77bcf86cd799439012",
  "title": "Order Confirmed",
  "body": "Your order ORD-20251226-00001 has been confirmed",
  "data": {
    "orderId": 1,
    "orderNumber": "ORD-20251226-00001",
    "type": "order_confirmation"
  },
  "image": "https://example.com/notification-image.jpg",
  "actionUrl": "https://bookstore.com/orders/1"
}
```

**Response** (201 Created):
```json
{
  "notificationId": "507f1f77bcf86cd799439011",
  "type": "push",
  "status": "sent",
  "sentAt": "2025-12-26T18:30:00Z"
}
```

---

### 5. Get User Notifications

**Endpoint**: `GET /api/v1/notifications`

**Description**: Get paginated list of notifications for the current user.

**Authentication**: Required (API Key)

**Query Parameters**:
- `page` (int, default: 0): Page number
- `size` (int, default: 20): Page size
- `type` (string, optional): Filter by type (email, sms, push, in_app)
- `category` (string, optional): Filter by category
- `status` (string, optional): Filter by status
- `unreadOnly` (boolean, optional): Show only unread notifications

**Response** (200 OK):
```json
{
  "content": [
    {
      "notificationId": "507f1f77bcf86cd799439011",
      "type": "email",
      "category": "order",
      "title": "Order Confirmation",
      "message": "Your order ORD-20251226-00001 has been confirmed",
      "status": "delivered",
      "read": false,
      "createdAt": "2025-12-26T18:30:00Z",
      "readAt": null
    },
    {
      "notificationId": "507f1f77bcf86cd799439012",
      "type": "push",
      "category": "shipping",
      "title": "Order Shipped",
      "message": "Your order has been shipped",
      "status": "delivered",
      "read": true,
      "createdAt": "2025-12-27T10:00:00Z",
      "readAt": "2025-12-27T10:05:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 50,
  "totalPages": 3
}
```

---

### 6. Mark Notification as Read

**Endpoint**: `PUT /api/v1/notifications/{notificationId}/read`

**Description**: Mark a notification as read.

**Authentication**: Required (API Key)

**Path Parameters**:
- `notificationId` (string): Notification ID

**Response** (200 OK):
```json
{
  "notificationId": "507f1f77bcf86cd799439011",
  "read": true,
  "readAt": "2025-12-26T19:00:00Z",
  "message": "Notification marked as read"
}
```

---

### 7. Mark All Notifications as Read

**Endpoint**: `PUT /api/v1/notifications/read-all`

**Description**: Mark all unread notifications as read for the current user.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "markedCount": 15,
  "message": "All notifications marked as read"
}
```

---

### 8. Get Unread Count

**Endpoint**: `GET /api/v1/notifications/unread-count`

**Description**: Get count of unread notifications for the current user.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "unreadCount": 5,
  "breakdown": {
    "email": 2,
    "push": 2,
    "in_app": 1
  }
}
```

---

### 9. Get Notification Details

**Endpoint**: `GET /api/v1/notifications/{notificationId}`

**Description**: Get detailed information about a notification.

**Authentication**: Required (API Key)

**Path Parameters**:
- `notificationId` (string): Notification ID

**Response** (200 OK):
```json
{
  "notificationId": "507f1f77bcf86cd799439011",
  "type": "email",
  "category": "order",
  "title": "Order Confirmation",
  "message": "Your order ORD-20251226-00001 has been confirmed",
  "content": {
    "html": "<html>...</html>",
    "text": "Plain text version"
  },
  "status": "delivered",
  "read": false,
  "createdAt": "2025-12-26T18:30:00Z",
  "sentAt": "2025-12-26T18:30:05Z",
  "deliveredAt": "2025-12-26T18:30:10Z",
  "readAt": null
}
```

---

### 10. Delete Notification

**Endpoint**: `DELETE /api/v1/notifications/{notificationId}`

**Description**: Delete a notification.

**Authentication**: Required (API Key)

**Path Parameters**:
- `notificationId` (string): Notification ID

**Response** (200 OK):
```json
{
  "message": "Notification deleted successfully"
}
```

## Notification Templates

### Template Variables

Templates support variable substitution using `{{variableName}}` syntax:

**Email Template Example**:
```
Subject: Order Confirmation - {{orderNumber}}

Hello {{customerName}},

Your order {{orderNumber}} has been confirmed.

Items:
{{#items}}
- {{title}} x {{quantity}} - ${{price}}
{{/items}}

Total: ${{total}}

Thank you for your purchase!
```

### Predefined Templates

- `order_confirmation`: Order confirmation email
- `order_shipped`: Order shipped notification
- `order_delivered`: Order delivered notification
- `payment_success`: Payment success notification
- `payment_failed`: Payment failure notification
- `password_reset`: Password reset email
- `welcome`: Welcome email for new users

## Integration with External Services

### Email Service Integration

**SMTP Configuration**:
```yaml
email:
  smtp:
    host: smtp.gmail.com
    port: 587
    username: ${EMAIL_USERNAME}
    password: ${EMAIL_PASSWORD}
    from: noreply@bookstore.com
```

**Alternative Providers**:
- SendGrid
- AWS SES
- Mailgun
- Postmark

### SMS Service Integration

**Twilio Configuration**:
```yaml
sms:
  provider: twilio
  account-sid: ${TWILIO_ACCOUNT_SID}
  auth-token: ${TWILIO_AUTH_TOKEN}
  from-number: ${TWILIO_PHONE_NUMBER}
```

**Alternative Providers**:
- AWS SNS
- MessageBird
- Nexmo

### Push Notification Integration

**Firebase Cloud Messaging (FCM)**:
```yaml
push:
  provider: fcm
  server-key: ${FCM_SERVER_KEY}
  project-id: ${FCM_PROJECT_ID}
```

**Alternative Providers**:
- Apple Push Notification Service (APNS)
- OneSignal

## Notification Delivery Flow

```mermaid
sequenceDiagram
    participant Service
    participant NotificationService
    participant Queue
    participant EmailProvider
    participant SMSProvider
    participant PushProvider
    
    Service->>NotificationService: Send notification request
    NotificationService->>NotificationService: Create notification record
    NotificationService->>NotificationService: Check user preferences
    NotificationService->>Queue: Queue notification
    Queue->>NotificationService: Process notification
    alt Email
        NotificationService->>EmailProvider: Send email
        EmailProvider-->>NotificationService: Delivery status
    else SMS
        NotificationService->>SMSProvider: Send SMS
        SMSProvider-->>NotificationService: Delivery status
    else Push
        NotificationService->>PushProvider: Send push
        PushProvider-->>NotificationService: Delivery status
    end
    NotificationService->>NotificationService: Update status
```

## Integration Points

### With Order Service

- **Order Confirmation**: Send confirmation email/SMS
- **Order Shipped**: Send shipping notification
- **Order Delivered**: Send delivery confirmation

### With Payment Service

- **Payment Success**: Send payment confirmation
- **Payment Failed**: Send failure notification
- **Refund Processed**: Send refund confirmation

### With Auth Service

- **Welcome Email**: Send to new users
- **Password Reset**: Send reset link
- **Account Verification**: Send verification email

## Error Handling

### Common Error Codes

- `NOTIFICATION_NOT_FOUND`: Notification not found
- `INVALID_RECIPIENT`: Invalid email/phone/push token
- `TEMPLATE_NOT_FOUND`: Notification template not found
- `SEND_FAILED`: Failed to send notification
- `USER_PREFERENCES_DISABLED`: User has disabled this notification type

## Performance Optimization

### Queue Processing

- Use message queue (RabbitMQ/Kafka) for async processing
- Batch notifications when possible
- Retry failed notifications with exponential backoff

### Caching

- Cache notification templates (TTL: 1 hour)
- Cache user preferences (TTL: 30 minutes)
- Invalidate cache on updates

## Monitoring

### Metrics

- Notifications sent per type
- Delivery success rate
- Average delivery time
- Failed notification count
- Template usage statistics

### Alerts

- High failure rate
- Provider API errors
- Queue backlog
- Delivery delays

