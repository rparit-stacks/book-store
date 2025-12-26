# BookStore Microservices Architecture

## System Overview

The BookStore platform is a comprehensive e-commerce solution built using a microservices architecture. The system is designed to handle book catalog management, inventory tracking, order processing, payments, customer support chat with AI recommendations, and comprehensive analytics.

### Technology Stack

- **Framework**: Spring Boot (Java)
- **API Style**: REST
- **Authentication**: API Keys with RBAC (Role-Based Access Control)
- **Message Queue**: Apache Kafka (for Chat Service)
- **Databases**: 
  - MongoDB (for flexible schemas)
  - PostgreSQL (for transactional data)
- **Search Engine**: Elasticsearch/OpenSearch
- **API Gateway**: Spring Cloud Gateway
- **Payment Gateways**: Razorpay, Stripe

## Architecture Diagram

```mermaid
graph TB
    Client[Client Applications] --> Gateway[API Gateway]
    
    Gateway --> AuthService[Auth/User Service<br/>PostgreSQL]
    Gateway --> CatalogService[Catalog/Book Service<br/>MongoDB]
    Gateway --> InventoryService[Inventory Service<br/>PostgreSQL]
    Gateway --> CartService[Cart Service<br/>MongoDB]
    Gateway --> OrderService[Order Service<br/>PostgreSQL]
    Gateway --> PaymentService[Payment Service<br/>PostgreSQL]
    Gateway --> NotificationService[Notification Service<br/>MongoDB]
    Gateway --> SearchService[Search Service<br/>Elasticsearch]
    Gateway --> ReviewService[Review Service<br/>MongoDB]
    Gateway --> AdminService[Admin Service<br/>PostgreSQL]
    Gateway --> AnalyticsService[Analytics Service<br/>PostgreSQL]
    Gateway --> ChatService[Chat Service<br/>MongoDB + Kafka]
    
    CatalogService --> SearchService
    OrderService --> InventoryService
    OrderService --> PaymentService
    OrderService --> NotificationService
    PaymentService --> NotificationService
    ChatService --> CatalogService
    ChatService --> KafkaQueue[Kafka Topics]
    
    PaymentService --> Razorpay[Razorpay]
    PaymentService --> Stripe[Stripe]
    NotificationService --> EmailService[Email Service]
    NotificationService --> SMSService[SMS Service]
    NotificationService --> PushService[Push Service]
```

## Microservices Overview

### Core Services

1. **Auth/User Service** (PostgreSQL)
   - User registration and authentication
   - API key management
   - RBAC role and permission management
   - User profile management

2. **Catalog/Book Service** (MongoDB)
   - Book catalog management
   - Author and category management
   - Book image handling
   - Search-ready data preparation

3. **Inventory Service** (PostgreSQL)
   - Stock count management
   - Stock reservation and release
   - Availability checks
   - Low stock alerts

4. **Cart Service** (MongoDB)
   - Shopping cart management
   - Price calculation
   - Coupon application
   - Cart validation

5. **Order Service** (PostgreSQL)
   - Order creation and management
   - Order status tracking (PLACED, SHIPPED, DELIVERED)
   - Order history
   - Tracking information

6. **Payment Service** (PostgreSQL)
   - Payment initiation
   - Payment gateway integration (Razorpay/Stripe)
   - Webhook handling
   - Refund processing

### Supporting Services

7. **Notification Service** (MongoDB)
   - Email notifications
   - SMS notifications
   - Push notifications
   - Notification history

8. **Search Service** (Elasticsearch/OpenSearch)
   - Full-text search
   - Advanced filtering
   - Search suggestions
   - Trending searches

9. **Review & Rating Service** (MongoDB)
   - Book reviews
   - Ratings
   - Review moderation
   - Rating aggregation

### Admin & Operations Services

10. **Admin Service** (PostgreSQL)
    - Book approval workflow
    - Price management
    - Coupon management
    - Audit logging
    - System settings

11. **Analytics/Reporting Service** (PostgreSQL)
    - Sales reports
    - Revenue metrics
    - Popular books analysis
    - Category and author performance
    - Custom report generation

12. **Chat Service** (MongoDB + Kafka)
    - Customer support chat
    - AI-powered product recommendations
    - Real-time messaging via Kafka
    - Chat session management

## Data Flow

### Order Placement Flow

```mermaid
sequenceDiagram
    participant Client
    participant Gateway
    participant CartService
    participant InventoryService
    participant OrderService
    participant PaymentService
    participant NotificationService
    
    Client->>Gateway: POST /api/v1/orders
    Gateway->>CartService: Get cart items
    CartService-->>Gateway: Cart data
    Gateway->>InventoryService: Check availability
    InventoryService-->>Gateway: Availability status
    Gateway->>InventoryService: Reserve stock
    InventoryService-->>Gateway: Stock reserved
    Gateway->>OrderService: Create order
    OrderService-->>Gateway: Order created
    Gateway->>PaymentService: Initiate payment
    PaymentService-->>Gateway: Payment initiated
    Gateway->>NotificationService: Send order confirmation
    NotificationService-->>Gateway: Notification sent
    Gateway-->>Client: Order created with payment link
```

### Payment Processing Flow

```mermaid
sequenceDiagram
    participant Client
    participant Gateway
    participant PaymentService
    participant PaymentGateway[Razorpay/Stripe]
    participant OrderService
    participant InventoryService
    participant NotificationService
    
    Client->>Gateway: Complete payment
    Gateway->>PaymentService: Verify payment
    PaymentService->>PaymentGateway: Verify transaction
    PaymentGateway-->>PaymentService: Payment verified
    PaymentService->>OrderService: Update order status
    OrderService->>InventoryService: Deduct stock
    InventoryService-->>OrderService: Stock deducted
    PaymentService->>NotificationService: Send payment confirmation
    NotificationService-->>PaymentService: Notification sent
    PaymentService-->>Gateway: Payment confirmed
    Gateway-->>Client: Payment successful
```

### Chat with AI Recommendations Flow

```mermaid
sequenceDiagram
    participant Client
    participant Gateway
    participant ChatService
    participant Kafka
    participant AIService[AI Service]
    participant CatalogService
    
    Client->>Gateway: POST /api/v1/chat/sessions/{id}/ai-query
    Gateway->>ChatService: Process AI query
    ChatService->>Kafka: Publish to ai-queries topic
    Kafka->>AIService: Consume query
    AIService->>CatalogService: Get book recommendations
    CatalogService-->>AIService: Book data
    AIService->>Kafka: Publish to ai-responses topic
    Kafka->>ChatService: Consume response
    ChatService->>ChatService: Store in MongoDB
    ChatService-->>Gateway: AI recommendations
    Gateway-->>Client: Product suggestions
```

## Database Strategy

### PostgreSQL Services
Used for services requiring ACID transactions and structured data:
- **Auth/User Service**: User accounts, roles, permissions
- **Inventory Service**: Stock counts, reservations
- **Order Service**: Order transactions, history
- **Payment Service**: Financial transactions, audit trails
- **Admin Service**: Audit logs, system settings
- **Analytics Service**: Reporting data, aggregations

### MongoDB Services
Used for services requiring flexible schemas and document storage:
- **Catalog/Book Service**: Books with varying attributes
- **Cart Service**: User-specific cart structures
- **Notification Service**: Message templates and history
- **Review Service**: Review content, nested comments
- **Chat Service**: Chat messages and sessions

### Elasticsearch/OpenSearch
Used for full-text search and aggregations:
- **Search Service**: Book search, filters, suggestions

## Communication Patterns

### Synchronous Communication
- REST APIs for client-service communication
- Service-to-service calls via API Gateway
- Direct HTTP calls for critical operations

### Asynchronous Communication
- **Kafka** for Chat Service messaging
  - `chat-messages`: Real-time message delivery
  - `ai-queries`: AI processing requests
  - `ai-responses`: AI response delivery

### Event-Driven Patterns
- Order creation triggers inventory reservation
- Payment confirmation triggers order status update
- Order status changes trigger notifications

## Security Architecture

### Authentication
- API Key-based authentication
- Keys issued upon login
- Keys contain user ID, roles, and permissions
- Keys can be refreshed or revoked

### Authorization (RBAC)
- **Customer**: Browse, purchase, review, chat
- **Seller**: Manage own books, inventory, orders
- **Admin**: Full system access
- **Moderator**: Review moderation, content approval

### API Gateway Security
- API key validation
- RBAC enforcement
- Rate limiting per user/API key
- CORS handling
- Request/response logging

## Scalability Considerations

### Horizontal Scaling
- All services are stateless (except database connections)
- Services can be scaled independently
- Load balancing via API Gateway

### Database Scaling
- PostgreSQL: Read replicas for analytics queries
- MongoDB: Replica sets for high availability
- Elasticsearch: Cluster for search scalability

### Caching Strategy
- Redis for session management (optional)
- API Gateway caching for frequently accessed data
- Search service caching for popular queries

## Monitoring & Observability

### Logging
- Centralized logging for all services
- Request/response logging at API Gateway
- Error tracking and alerting

### Metrics
- Service health endpoints
- Performance metrics per service
- Database connection pool monitoring
- Kafka consumer lag monitoring

### Tracing
- Distributed tracing for request flows
- Service dependency mapping
- Performance bottleneck identification

## Deployment Architecture

### Containerization
- Each service containerized with Docker
- Kubernetes for orchestration (optional)

### Service Discovery
- Service registry for dynamic service discovery
- Health checks for service availability

### Configuration Management
- Externalized configuration
- Environment-specific properties
- Secrets management

## API Gateway Features

- **Routing**: Route requests to appropriate microservices
- **Authentication**: API key validation
- **Authorization**: RBAC enforcement
- **Rate Limiting**: Per user/API key limits
- **Load Balancing**: Distribute requests across service instances
- **Circuit Breaker**: Prevent cascade failures
- **Request/Response Transformation**: Data format conversion
- **CORS**: Cross-origin resource sharing
- **Logging**: Request/response logging

## Integration Points

### External Services
- **Payment Gateways**: Razorpay, Stripe
- **Email Service**: SMTP/SendGrid/AWS SES
- **SMS Service**: Twilio/AWS SNS
- **Push Notifications**: FCM/APNS
- **AI Service**: OpenAI/Claude for product recommendations

### Internal Integrations
- Catalog Service → Search Service (indexing)
- Order Service → Inventory Service (stock management)
- Order Service → Payment Service (payment processing)
- Payment Service → Notification Service (confirmations)
- Chat Service → Catalog Service (product recommendations)

## Error Handling

### Error Response Format
```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "timestamp": "2025-12-26T18:30:00Z",
    "path": "/api/v1/endpoint"
  }
}
```

### Common Error Codes
- `400`: Bad Request
- `401`: Unauthorized
- `403`: Forbidden
- `404`: Not Found
- `409`: Conflict
- `422`: Unprocessable Entity
- `500`: Internal Server Error
- `503`: Service Unavailable

## Future Enhancements

- GraphQL API layer
- gRPC for inter-service communication
- Event sourcing for audit trails
- CQRS pattern for read/write separation
- Multi-tenant support
- Internationalization
- Mobile app APIs
- WebSocket support for real-time updates

