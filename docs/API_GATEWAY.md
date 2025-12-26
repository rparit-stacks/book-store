# API Gateway Documentation

## Overview

The API Gateway serves as the single entry point for all client requests to the BookStore microservices platform. Built using Spring Cloud Gateway, it handles routing, authentication, authorization, rate limiting, and other cross-cutting concerns.

## Architecture

### Components

- **Route Definitions**: Configure routes to backend services
- **Authentication Filter**: Validates API keys
- **Authorization Filter**: Enforces RBAC permissions
- **Rate Limiting Filter**: Implements per-user rate limits
- **Circuit Breaker**: Prevents cascade failures
- **Request/Response Logging**: Logs all requests and responses
- **CORS Handler**: Manages cross-origin requests

## Routing Configuration

### Route Mappings

| Path Pattern | Target Service | Service Port | Description |
|--------------|----------------|--------------|-------------|
| `/api/v1/auth/**` | Auth Service | 8081 | Authentication and user management |
| `/api/v1/users/**` | Auth Service | 8081 | User profile and management |
| `/api/v1/books/**` | Catalog Service | 8082 | Book catalog operations |
| `/api/v1/authors/**` | Catalog Service | 8082 | Author management |
| `/api/v1/categories/**` | Catalog Service | 8082 | Category management |
| `/api/v1/inventory/**` | Inventory Service | 8083 | Inventory management |
| `/api/v1/cart/**` | Cart Service | 8084 | Shopping cart operations |
| `/api/v1/orders/**` | Order Service | 8085 | Order management |
| `/api/v1/payments/**` | Payment Service | 8086 | Payment processing |
| `/api/v1/notifications/**` | Notification Service | 8087 | Notification operations |
| `/api/v1/search/**` | Search Service | 8088 | Search operations |
| `/api/v1/reviews/**` | Review Service | 8089 | Review and rating operations |
| `/api/v1/admin/**` | Admin Service | 8090 | Admin operations |
| `/api/v1/analytics/**` | Analytics Service | 8091 | Analytics and reporting |
| `/api/v1/chat/**` | Chat Service | 8092 | Chat operations |

### Route Configuration Example

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: auth-service
          uri: lb://auth-service
          predicates:
            - Path=/api/v1/auth/**, /api/v1/users/**
          filters:
            - name: RequestRateLimiter
              args:
                redis-rate-limiter.replenishRate: 10
                redis-rate-limiter.burstCapacity: 20
            - name: CircuitBreaker
              args:
                name: authServiceCircuitBreaker
                fallbackUri: forward:/fallback/auth
```

## Authentication

### API Key Authentication

All requests (except public endpoints) must include an API key in the request header:

```
X-API-Key: <api-key>
```

### API Key Validation Flow

1. Extract API key from `X-API-Key` header
2. Validate key format and signature
3. Query Auth Service to verify key validity
4. Extract user ID, roles, and permissions
5. Attach user context to request
6. Proceed with request routing

### Public Endpoints (No Authentication Required)

- `POST /api/v1/auth/register` - User registration
- `POST /api/v1/auth/login` - User login

### Authenticated Endpoints

All other endpoints require a valid API key.

## Authorization (RBAC)

### Role-Based Access Control

The gateway enforces RBAC based on user roles and permissions:

#### Roles

- **CUSTOMER**: Basic user access
- **SELLER**: Seller-specific operations
- **ADMIN**: Full system access
- **MODERATOR**: Content moderation access

#### Permission Matrix

| Endpoint Pattern | Customer | Seller | Admin | Moderator |
|------------------|----------|--------|-------|-----------|
| `/api/v1/books` (GET) | ✅ | ✅ | ✅ | ✅ |
| `/api/v1/books` (POST) | ❌ | ✅ | ✅ | ❌ |
| `/api/v1/books/{id}` (PUT) | ❌ | ✅* | ✅ | ❌ |
| `/api/v1/admin/**` | ❌ | ❌ | ✅ | ❌ |
| `/api/v1/reviews/pending` | ❌ | ❌ | ✅ | ✅ |
| `/api/v1/orders` (GET) | ✅* | ✅* | ✅ | ❌ |

*Only for own resources

### Authorization Filter

```java
@Component
public class AuthorizationFilter implements GatewayFilter {
    
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        String path = exchange.getRequest().getPath().value();
        UserContext userContext = extractUserContext(exchange);
        
        if (!hasPermission(userContext, path, exchange.getRequest().getMethod())) {
            return unauthorizedResponse(exchange);
        }
        
        return chain.filter(exchange);
    }
}
```

## Rate Limiting

### Rate Limit Configuration

Rate limits are applied per API key/user:

| User Role | Requests per Minute | Burst Capacity |
|-----------|---------------------|----------------|
| Customer | 60 | 100 |
| Seller | 120 | 200 |
| Admin | 300 | 500 |
| Moderator | 180 | 300 |

### Rate Limiting Implementation

- Uses Redis for distributed rate limiting
- Token bucket algorithm
- Headers returned:
  - `X-RateLimit-Limit`: Request limit
  - `X-RateLimit-Remaining`: Remaining requests
  - `X-RateLimit-Reset`: Reset time

### Rate Limit Response

```json
{
  "error": {
    "code": "RATE_LIMIT_EXCEEDED",
    "message": "Rate limit exceeded. Please try again later.",
    "retryAfter": 60
  }
}
```

## Circuit Breaker

### Configuration

Circuit breaker prevents cascade failures when a service is down:

```yaml
resilience4j:
  circuitbreaker:
    instances:
      authService:
        registerHealthIndicator: true
        slidingWindowSize: 10
        minimumNumberOfCalls: 5
        permittedNumberOfCallsInHalfOpenState: 3
        automaticTransitionFromOpenToHalfOpenEnabled: true
        waitDurationInOpenState: 10s
        failureRateThreshold: 50
        eventConsumerBufferSize: 10
```

### Fallback Responses

When a circuit is open, the gateway returns a fallback response:

```json
{
  "error": {
    "code": "SERVICE_UNAVAILABLE",
    "message": "Service temporarily unavailable. Please try again later."
  }
}
```

## Request/Response Logging

### Log Format

```
[GATEWAY] [TIMESTAMP] [REQUEST_ID] [METHOD] [PATH] [STATUS] [DURATION_MS] [USER_ID] [API_KEY]
```

### Logged Information

- Request method and path
- Request headers (sanitized)
- Request body (for non-sensitive endpoints)
- Response status
- Response time
- User ID and API key (hashed)
- Error details (if any)

### Log Levels

- **INFO**: Successful requests
- **WARN**: Rate limit warnings, circuit breaker events
- **ERROR**: Failed requests, service errors

## CORS Configuration

### Allowed Origins

```yaml
spring:
  cloud:
    gateway:
      globalcors:
        cors-configurations:
          '[/**]':
            allowedOrigins:
              - "https://bookstore.com"
              - "https://www.bookstore.com"
              - "http://localhost:3000"
            allowedMethods:
              - GET
              - POST
              - PUT
              - DELETE
              - OPTIONS
            allowedHeaders:
              - "*"
            allowCredentials: true
            maxAge: 3600
```

## Request/Response Transformation

### Request Transformation

- Add service-specific headers
- Inject user context
- Transform request body format if needed
- Add correlation IDs

### Response Transformation

- Standardize error response format
- Add security headers
- Remove sensitive information
- Add rate limit headers

## Security Headers

The gateway adds the following security headers to all responses:

```
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-XSS-Protection: 1; mode=block
Strict-Transport-Security: max-age=31536000; includeSubDomains
Content-Security-Policy: default-src 'self'
```

## Health Checks

### Gateway Health Endpoint

```
GET /actuator/health
```

Response:
```json
{
  "status": "UP",
  "components": {
    "gateway": {
      "status": "UP"
    },
    "redis": {
      "status": "UP"
    }
  }
}
```

### Service Health Checks

The gateway periodically checks backend service health:

```
GET /actuator/health/{service-name}
```

## Monitoring & Metrics

### Metrics Exposed

- Request count per endpoint
- Response time percentiles
- Error rate
- Rate limit hits
- Circuit breaker state changes
- Active connections

### Prometheus Integration

Metrics are exposed at `/actuator/prometheus` for Prometheus scraping.

## Configuration Management

### Environment-Specific Configuration

- **Development**: Local service URLs
- **Staging**: Staging service URLs with higher rate limits
- **Production**: Production service URLs with strict rate limits

### Dynamic Configuration

- Route updates without restart
- Rate limit adjustments
- Circuit breaker threshold changes

## Error Handling

### Error Response Format

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Error message",
    "timestamp": "2025-12-26T18:30:00Z",
    "path": "/api/v1/endpoint",
    "requestId": "uuid"
  }
}
```

### Common Gateway Errors

| Error Code | HTTP Status | Description |
|------------|-------------|-------------|
| `INVALID_API_KEY` | 401 | API key is missing or invalid |
| `UNAUTHORIZED` | 403 | User lacks required permissions |
| `RATE_LIMIT_EXCEEDED` | 429 | Rate limit exceeded |
| `SERVICE_UNAVAILABLE` | 503 | Backend service unavailable |
| `GATEWAY_TIMEOUT` | 504 | Request timeout |

## Performance Optimization

### Caching

- Cache authentication results (TTL: 5 minutes)
- Cache user permissions (TTL: 10 minutes)
- Cache service health status (TTL: 30 seconds)

### Connection Pooling

- HTTP client connection pooling
- Redis connection pooling
- Database connection pooling (for auth validation)

### Request Compression

- Gzip compression for responses > 1KB
- Brotli compression for modern clients

## Deployment

### Port Configuration

- **Default Port**: 8080
- **Management Port**: 8080 (same as main)

### Environment Variables

```bash
GATEWAY_PORT=8080
AUTH_SERVICE_URL=http://auth-service:8081
REDIS_HOST=redis
REDIS_PORT=6379
LOG_LEVEL=INFO
```

### Docker Configuration

```dockerfile
FROM openjdk:17-jre-slim
COPY gateway.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

## Troubleshooting

### Common Issues

1. **401 Unauthorized**: Check API key format and validity
2. **403 Forbidden**: Verify user has required role/permission
3. **429 Too Many Requests**: Rate limit exceeded, wait before retrying
4. **503 Service Unavailable**: Backend service is down or circuit breaker is open
5. **504 Gateway Timeout**: Backend service is slow or unresponsive

### Debug Mode

Enable debug logging:

```yaml
logging:
  level:
    org.springframework.cloud.gateway: DEBUG
    com.bookstore.gateway: DEBUG
```

