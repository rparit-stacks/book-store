# Chat Service Documentation

## Overview

The Chat Service provides customer support chat functionality with AI-powered product recommendations. It uses MongoDB for flexible message storage and Apache Kafka for real-time messaging. The service integrates with AI services to provide intelligent product suggestions based on customer queries.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.chat.entity;

public enum MessageType {
    TEXT, IMAGE, FILE, PRODUCT_SUGGESTION
}

public enum SessionStatus {
    ACTIVE, RESOLVED, CLOSED
}

public enum SessionType {
    CUSTOMER_SUPPORT, PRODUCT_INQUIRY
}

public enum SenderType {
    USER, AGENT, AI, SYSTEM
}

public enum Priority {
    LOW, MEDIUM, HIGH, URGENT
}

public enum Sentiment {
    POSITIVE, NEUTRAL, NEGATIVE
}
```

### SessionMetadata Embeddable

```java
package com.bookstore.chat.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class SessionMetadata {
    private String userAgent;
    private String ipAddress;
    private String referrer;
    
    // Constructors, getters, and setters
    public SessionMetadata() {}
    
    public String getUserAgent() { return userAgent; }
    public void setUserAgent(String userAgent) { this.userAgent = userAgent; }
    
    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }
    
    public String getReferrer() { return referrer; }
    public void setReferrer(String referrer) { this.referrer = referrer; }
}
```

### Attachment Embeddable

```java
package com.bookstore.chat.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class Attachment {
    private String type; // "image", "file"
    private String url;
    private String name;
    private Long size;
    
    // Constructors, getters, and setters
    public Attachment() {}
    
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    
    public String getUrl() { return url; }
    public void setUrl(String url) { this.url = url; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public Long getSize() { return size; }
    public void setSize(Long size) { this.size = size; }
}
```

### ProductSuggestion Embeddable

```java
package com.bookstore.chat.entity;

import jakarta.persistence.Embeddable;

@Embeddable
public class ProductSuggestion {
    private String bookId;
    private String title;
    private String reason; // Why this product was suggested
    private Double confidence; // AI confidence score (0-1)
    
    // Constructors, getters, and setters
    public ProductSuggestion() {}
    
    public String getBookId() { return bookId; }
    public void setBookId(String bookId) { this.bookId = bookId; }
    
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    
    public Double getConfidence() { return confidence; }
    public void setConfidence(Double confidence) { this.confidence = confidence; }
}
```

### AIContext Embeddable

```java
package com.bookstore.chat.entity;

import jakarta.persistence.Embeddable;
import java.util.ArrayList;
import java.util.List;

@Embeddable
public class AIContext {
    private String intent; // Detected intent
    private List<String> entities = new ArrayList<>(); // Extracted entities
    private Sentiment sentiment; // "positive", "neutral", "negative"
    private String category; // Product category interest
    
    // Constructors, getters, and setters
    public AIContext() {}
    
    public String getIntent() { return intent; }
    public void setIntent(String intent) { this.intent = intent; }
    
    public List<String> getEntities() { return entities; }
    public void setEntities(List<String> entities) { this.entities = entities; }
    
    public Sentiment getSentiment() { return sentiment; }
    public void setSentiment(Sentiment sentiment) { this.sentiment = sentiment; }
    
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
}
```

### ChatSession Entity

```java
package com.bookstore.chat.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "chat_sessions", indexes = {
    @Index(name = "idx_chat_sessions_user_id_created_at", columnList = "user_id, created_at"),
    @Index(name = "idx_chat_sessions_session_id", columnList = "session_id", unique = true),
    @Index(name = "idx_chat_sessions_status", columnList = "status"),
    @Index(name = "idx_chat_sessions_assigned_to", columnList = "assigned_to")
})
public class ChatSession {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "user_id")
    private Long userId; // Reference to user (null for guest sessions)
    
    @Column(name = "session_id", unique = true, nullable = false, length = 100)
    private String sessionId; // Unique session identifier
    
    @Enumerated(EnumType.STRING)
    @Column(name = "type", length = 50)
    private SessionType type;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", length = 20)
    private SessionStatus status = SessionStatus.ACTIVE;
    
    @Column(name = "assigned_to")
    private Long assignedTo; // Support agent (if assigned)
    
    @Embedded
    private SessionMetadata metadata;
    
    @ElementCollection
    @CollectionTable(name = "chat_session_tags", joinColumns = @JoinColumn(name = "session_id"))
    @Column(name = "tag")
    private List<String> tags = new ArrayList<>();
    
    @Enumerated(EnumType.STRING)
    @Column(name = "priority", length = 20)
    private Priority priority;
    
    @Column(name = "resolved_at")
    private LocalDateTime resolvedAt;
    
    @Column(name = "closed_at")
    private LocalDateTime closedAt;
    
    @OneToMany(mappedBy = "session", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<ChatMessage> messages = new ArrayList<>();
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public ChatSession() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public String getSessionId() { return sessionId; }
    public void setSessionId(String sessionId) { this.sessionId = sessionId; }
    
    public SessionType getType() { return type; }
    public void setType(SessionType type) { this.type = type; }
    
    public SessionStatus getStatus() { return status; }
    public void setStatus(SessionStatus status) { this.status = status; }
    
    public Long getAssignedTo() { return assignedTo; }
    public void setAssignedTo(Long assignedTo) { this.assignedTo = assignedTo; }
    
    public SessionMetadata getMetadata() { return metadata; }
    public void setMetadata(SessionMetadata metadata) { this.metadata = metadata; }
    
    public List<String> getTags() { return tags; }
    public void setTags(List<String> tags) { this.tags = tags; }
    
    public Priority getPriority() { return priority; }
    public void setPriority(Priority priority) { this.priority = priority; }
    
    public LocalDateTime getResolvedAt() { return resolvedAt; }
    public void setResolvedAt(LocalDateTime resolvedAt) { this.resolvedAt = resolvedAt; }
    
    public LocalDateTime getClosedAt() { return closedAt; }
    public void setClosedAt(LocalDateTime closedAt) { this.closedAt = closedAt; }
    
    public List<ChatMessage> getMessages() { return messages; }
    public void setMessages(List<ChatMessage> messages) { this.messages = messages; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### ChatMessage Entity

```java
package com.bookstore.chat.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "chat_messages", indexes = {
    @Index(name = "idx_chat_messages_session_id_created_at", columnList = "session_id, created_at"),
    @Index(name = "idx_chat_messages_message_id", columnList = "message_id", unique = true),
    @Index(name = "idx_chat_messages_sender_id", columnList = "sender_id")
})
public class ChatMessage {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "session_id", nullable = false)
    private ChatSession session;
    
    @Column(name = "message_id", unique = true, nullable = false, length = 100)
    private String messageId; // Unique message ID
    
    @Column(name = "sender_id")
    private Long senderId; // User ID (null for system/AI)
    
    @Enumerated(EnumType.STRING)
    @Column(name = "sender_type", length = 20)
    private SenderType senderType;
    
    @Column(name = "content", columnDefinition = "TEXT")
    private String content; // Message text
    
    @Enumerated(EnumType.STRING)
    @Column(name = "message_type", length = 20)
    private MessageType messageType;
    
    @ElementCollection
    @CollectionTable(name = "chat_message_attachments", joinColumns = @JoinColumn(name = "message_id"))
    private List<Attachment> attachments = new ArrayList<>();
    
    @ElementCollection
    @CollectionTable(name = "chat_message_product_suggestions", joinColumns = @JoinColumn(name = "message_id"))
    private List<ProductSuggestion> productSuggestions = new ArrayList<>();
    
    @Embedded
    private AIContext aiContext;
    
    @Column(name = "read", nullable = false)
    private Boolean read = false;
    
    @Column(name = "read_at")
    private LocalDateTime readAt;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public ChatMessage() {}
    
    // Getters and setters (include all fields)
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public ChatSession getSession() { return session; }
    public void setSession(ChatSession session) { this.session = session; }
    
    public String getMessageId() { return messageId; }
    public void setMessageId(String messageId) { this.messageId = messageId; }
    
    public Long getSenderId() { return senderId; }
    public void setSenderId(Long senderId) { this.senderId = senderId; }
    
    public SenderType getSenderType() { return senderType; }
    public void setSenderType(SenderType senderType) { this.senderType = senderType; }
    
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    
    public MessageType getMessageType() { return messageType; }
    public void setMessageType(MessageType messageType) { this.messageType = messageType; }
    
    public List<Attachment> getAttachments() { return attachments; }
    public void setAttachments(List<Attachment> attachments) { this.attachments = attachments; }
    
    public List<ProductSuggestion> getProductSuggestions() { return productSuggestions; }
    public void setProductSuggestions(List<ProductSuggestion> productSuggestions) { this.productSuggestions = productSuggestions; }
    
    public AIContext getAiContext() { return aiContext; }
    public void setAiContext(AIContext aiContext) { this.aiContext = aiContext; }
    
    public Boolean getRead() { return read; }
    public void setRead(Boolean read) { this.read = read; }
    
    public LocalDateTime getReadAt() { return readAt; }
    public void setReadAt(LocalDateTime readAt) { this.readAt = readAt; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### AI Query History Collection

```javascript
{
  _id: ObjectId,
  sessionId: ObjectId,
  query: String, // User query
  intent: String, // Detected intent
  entities: [String],
  aiResponse: {
    suggestions: [{
      bookId: ObjectId,
      title: String,
      isbn: String,
      price: Number,
      rating: Number,
      reason: String,
      confidence: Number
    }],
    responseText: String,
    model: String, // AI model used
    processingTime: Number // milliseconds
  },
  userFeedback: {
    helpful: Boolean,
    selectedBook: ObjectId, // If user clicked on suggestion
    feedback: String
  },
  createdAt: Date
}

// Indexes
db.ai_query_history.createIndex({ sessionId: 1, createdAt: -1 });
db.ai_query_history.createIndex({ "aiResponse.suggestions.bookId": 1 });
```

## Kafka Topics Configuration

### Topic: chat-messages

**Purpose**: Real-time message delivery between users and support agents

**Partitions**: 3
**Replication Factor**: 2

**Message Format**:
```json
{
  "messageId": "msg_abc123",
  "sessionId": "session_xyz789",
  "senderId": "507f1f77bcf86cd799439012",
  "senderType": "user",
  "content": "I'm looking for a good mystery novel",
  "timestamp": "2025-12-26T18:30:00Z"
}
```

### Topic: ai-queries

**Purpose**: Send user queries to AI service for processing

**Partitions**: 3
**Replication Factor**: 2

**Message Format**:
```json
{
  "queryId": "query_abc123",
  "sessionId": "session_xyz789",
  "userId": "507f1f77bcf86cd799439012",
  "query": "I'm looking for a good mystery novel",
  "context": {
    "previousMessages": [...],
    "userPreferences": {...},
    "purchaseHistory": [...]
  },
  "timestamp": "2025-12-26T18:30:00Z"
}
```

### Topic: ai-responses

**Purpose**: Receive AI-generated product recommendations

**Partitions**: 3
**Replication Factor**: 2

**Message Format**:
```json
{
  "queryId": "query_abc123",
  "sessionId": "session_xyz789",
  "suggestions": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "The Great Mystery",
      "isbn": "9780123456789",
      "price": 29.99,
      "rating": 4.5,
      "reason": "Highly rated mystery novel matching your interest",
      "confidence": 0.92
    }
  ],
  "responseText": "Based on your interest in mystery novels, I recommend...",
  "timestamp": "2025-12-26T18:30:05Z"
}
```

## API Endpoints

### 1. Create Chat Session

**Endpoint**: `POST /api/v1/chat/sessions`

**Description**: Create a new chat session.

**Authentication**: Required (API Key) - User session, or session-based for guest

**Request Body**:
```json
{
  "type": "product_inquiry",
  "initialMessage": "I'm looking for a good book",
  "tags": ["product_search"]
}
```

**Response** (201 Created):
```json
{
  "sessionId": "507f1f77bcf86cd799439011",
  "userId": "507f1f77bcf86cd799439012",
  "type": "product_inquiry",
  "status": "active",
  "createdAt": "2025-12-26T18:30:00Z",
  "message": "Chat session created successfully"
}
```

---

### 2. Get User Chat Sessions

**Endpoint**: `GET /api/v1/chat/sessions`

**Description**: Get list of chat sessions for the current user.

**Authentication**: Required (API Key)

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 20)
- `status` (string, optional): Filter by status
- `type` (string, optional): Filter by type

**Response** (200 OK):
```json
{
  "content": [
    {
      "sessionId": "507f1f77bcf86cd799439011",
      "type": "product_inquiry",
      "status": "active",
      "lastMessage": {
        "content": "I'm looking for a good book",
        "createdAt": "2025-12-26T18:30:00Z"
      },
      "unreadCount": 2,
      "createdAt": "2025-12-26T18:30:00Z",
      "updatedAt": "2025-12-26T18:35:00Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 5,
  "totalPages": 1
}
```

---

### 3. Get Chat Session Details

**Endpoint**: `GET /api/v1/chat/sessions/{sessionId}`

**Description**: Get detailed information about a chat session.

**Authentication**: Required (API Key)

**Path Parameters**:
- `sessionId` (string): Session ID

**Response** (200 OK):
```json
{
  "sessionId": "507f1f77bcf86cd799439011",
  "userId": "507f1f77bcf86cd799439012",
  "type": "product_inquiry",
  "status": "active",
  "assignedTo": null,
  "tags": ["product_search"],
  "priority": "medium",
  "metadata": {
    "userAgent": "Mozilla/5.0...",
    "ipAddress": "192.168.1.1"
  },
  "createdAt": "2025-12-26T18:30:00Z",
  "updatedAt": "2025-12-26T18:35:00Z"
}
```

---

### 4. Send Message

**Endpoint**: `POST /api/v1/chat/sessions/{sessionId}/messages`

**Description**: Send a message in a chat session.

**Authentication**: Required (API Key)

**Path Parameters**:
- `sessionId` (string): Session ID

**Request Body**:
```json
{
  "content": "I'm looking for a good mystery novel",
  "messageType": "text",
  "attachments": []
}
```

**Response** (201 Created):
```json
{
  "messageId": "msg_abc123",
  "sessionId": "507f1f77bcf86cd799439011",
  "content": "I'm looking for a good mystery novel",
  "senderType": "user",
  "createdAt": "2025-12-26T18:30:00Z",
  "message": "Message sent successfully"
}
```

**Message Sending Flow**:
1. Create message record in MongoDB
2. Publish message to `chat-messages` Kafka topic
3. If message contains product inquiry, publish to `ai-queries` topic
4. Return message details

---

### 5. Get Messages

**Endpoint**: `GET /api/v1/chat/sessions/{sessionId}/messages`

**Description**: Get paginated list of messages in a chat session.

**Authentication**: Required (API Key)

**Path Parameters**:
- `sessionId` (string): Session ID

**Query Parameters**:
- `page` (int, default: 0)
- `size` (int, default: 50)
- `before` (timestamp, optional): Get messages before this timestamp
- `after` (timestamp, optional): Get messages after this timestamp

**Response** (200 OK):
```json
{
  "sessionId": "507f1f77bcf86cd799439011",
  "messages": [
    {
      "messageId": "msg_abc123",
      "senderId": "507f1f77bcf86cd799439012",
      "senderType": "user",
      "content": "I'm looking for a good mystery novel",
      "messageType": "text",
      "read": true,
      "createdAt": "2025-12-26T18:30:00Z"
    },
    {
      "messageId": "msg_def456",
      "senderId": null,
      "senderType": "ai",
      "content": "Based on your interest in mystery novels, I recommend...",
      "messageType": "text",
      "productSuggestions": [
        {
          "bookId": "507f1f77bcf86cd799439011",
          "title": "The Great Mystery",
          "isbn": "9780123456789",
          "price": 29.99,
          "rating": 4.5,
          "reason": "Highly rated mystery novel",
          "confidence": 0.92
        }
      ],
      "read": false,
      "createdAt": "2025-12-26T18:30:05Z"
    }
  ],
  "page": 0,
  "size": 50,
  "totalElements": 2,
  "totalPages": 1
}
```

---

### 6. Send AI Query

**Endpoint**: `POST /api/v1/chat/sessions/{sessionId}/ai-query`

**Description**: Send a query to AI for product recommendations.

**Authentication**: Required (API Key)

**Path Parameters**:
- `sessionId` (string): Session ID

**Request Body**:
```json
{
  "query": "I'm looking for a good mystery novel under $30",
  "context": {
    "preferences": ["mystery", "thriller"],
    "priceRange": {
      "min": 0,
      "max": 30
    }
  }
}
```

**Response** (202 Accepted):
```json
{
  "queryId": "query_abc123",
  "sessionId": "507f1f77bcf86cd799439011",
  "status": "processing",
  "message": "AI query submitted successfully"
}
```

**AI Query Processing Flow**:
1. Create query record
2. Publish query to `ai-queries` Kafka topic
3. AI service consumes query
4. AI service queries Catalog Service for books
5. AI service generates recommendations
6. AI service publishes response to `ai-responses` topic
7. Chat Service consumes response
8. Create message with product suggestions
9. Publish message to `chat-messages` topic

---

### 7. Get AI Product Suggestions

**Endpoint**: `GET /api/v1/chat/sessions/{sessionId}/suggestions`

**Description**: Get AI-generated product suggestions for a session.

**Authentication**: Required (API Key)

**Path Parameters**:
- `sessionId` (string): Session ID

**Query Parameters**:
- `limit` (int, default: 5): Number of suggestions

**Response** (200 OK):
```json
{
  "sessionId": "507f1f77bcf86cd799439011",
  "suggestions": [
    {
      "bookId": "507f1f77bcf86cd799439011",
      "title": "The Great Mystery",
      "isbn": "9780123456789",
      "price": 29.99,
      "originalPrice": 39.99,
      "discount": 25,
      "rating": {
        "average": 4.5,
        "count": 120
      },
      "reason": "Highly rated mystery novel matching your interest",
      "confidence": 0.92,
      "suggestedAt": "2025-12-26T18:30:05Z"
    }
  ],
  "totalSuggestions": 5
}
```

---

### 8. Mark Session as Resolved

**Endpoint**: `PUT /api/v1/chat/sessions/{sessionId}/resolve`

**Description**: Mark a chat session as resolved.

**Authentication**: Required (API Key)

**Path Parameters**:
- `sessionId` (string): Session ID

**Request Body**:
```json
{
  "resolution": "customer_satisfied",
  "notes": "Customer found the book they were looking for"
}
```

**Response** (200 OK):
```json
{
  "sessionId": "507f1f77bcf86cd799439011",
  "status": "resolved",
  "resolvedAt": "2025-12-26T19:00:00Z",
  "message": "Session marked as resolved"
}
```

---

### 9. Delete Chat Session

**Endpoint**: `DELETE /api/v1/chat/sessions/{sessionId}`

**Description**: Delete a chat session and all its messages.

**Authentication**: Required (API Key)

**Path Parameters**:
- `sessionId` (string): Session ID

**Response** (200 OK):
```json
{
  "message": "Chat session deleted successfully"
}
```

---

### 10. Get Chat History

**Endpoint**: `GET /api/v1/chat/sessions/{sessionId}/history`

**Description**: Get complete chat history for a session.

**Authentication**: Required (API Key)

**Path Parameters**:
- `sessionId` (string): Session ID

**Response** (200 OK):
```json
{
  "sessionId": "507f1f77bcf86cd799439011",
  "session": {
    "sessionId": "507f1f77bcf86cd799439011",
    "type": "product_inquiry",
    "status": "resolved",
    "createdAt": "2025-12-26T18:30:00Z",
    "resolvedAt": "2025-12-26T19:00:00Z"
  },
  "messages": [
    {
      "messageId": "msg_abc123",
      "senderType": "user",
      "content": "I'm looking for a good mystery novel",
      "createdAt": "2025-12-26T18:30:00Z"
    },
    {
      "messageId": "msg_def456",
      "senderType": "ai",
      "content": "Based on your interest...",
      "productSuggestions": [...],
      "createdAt": "2025-12-26T18:30:05Z"
    }
  ],
  "aiQueries": [
    {
      "queryId": "query_abc123",
      "query": "I'm looking for a good mystery novel",
      "suggestions": [...],
      "createdAt": "2025-12-26T18:30:05Z"
    }
  ]
}
```

## AI Integration

### AI Service Integration

The Chat Service integrates with AI services (OpenAI, Claude, etc.) to provide intelligent product recommendations.

**AI Query Processing**:
1. Extract intent and entities from user query
2. Analyze user preferences and purchase history
3. Query Catalog Service for matching books
4. Rank books by relevance and confidence
5. Generate natural language response
6. Return product suggestions with explanations

### Intent Detection

Common intents:
- `product_search`: User looking for specific product
- `price_inquiry`: User asking about prices
- `recommendation`: User asking for recommendations
- `comparison`: User comparing products
- `general_inquiry`: General questions

### Entity Extraction

Extracted entities:
- Book genres/categories
- Price ranges
- Author names
- Book titles
- Features/attributes

## Real-Time Messaging Flow

```mermaid
sequenceDiagram
    participant User
    participant ChatService
    participant Kafka
    participant AIService
    participant CatalogService
    
    User->>ChatService: Send message
    ChatService->>ChatService: Store in MongoDB
    ChatService->>Kafka: Publish to chat-messages
    ChatService->>Kafka: Publish to ai-queries
    Kafka->>AIService: Consume ai-queries
    AIService->>CatalogService: Get book recommendations
    CatalogService-->>AIService: Book data
    AIService->>AIService: Generate recommendations
    AIService->>Kafka: Publish to ai-responses
    Kafka->>ChatService: Consume ai-responses
    ChatService->>ChatService: Create message with suggestions
    ChatService->>Kafka: Publish to chat-messages
    ChatService-->>User: Return AI response
```

## Integration Points

### With Catalog Service

- **Book Recommendations**: Query books based on AI analysis
- **Book Details**: Get detailed book information for suggestions
- **Search**: Use search service for finding relevant books

### With Order Service

- **Purchase History**: Analyze user purchase history for recommendations
- **Order Context**: Consider recent orders in recommendations

### With Auth Service

- **User Information**: Get user details for personalization
- **User Preferences**: Access user preferences and interests

## Error Handling

### Common Error Codes

- `SESSION_NOT_FOUND`: Chat session not found
- `MESSAGE_SEND_FAILED`: Failed to send message
- `AI_QUERY_FAILED`: AI query processing failed
- `KAFKA_ERROR`: Kafka communication error
- `INVALID_SESSION_STATUS`: Session is not in valid state

## Performance Optimization

### Caching

- Cache recent messages (TTL: 5 minutes)
- Cache AI suggestions (TTL: 10 minutes)
- Cache session metadata (TTL: 1 hour)

### Kafka Optimization

- Batch message processing
- Consumer group management
- Message retention policies
- Partition strategy for load distribution

## Monitoring

### Metrics

- Messages per session
- AI query response time
- Kafka consumer lag
- Session resolution rate
- AI suggestion click-through rate

### Alerts

- High Kafka consumer lag
- AI service errors
- Message delivery failures
- High session abandonment rate

