# Auth/User Service Documentation

## Overview

The Auth/User Service handles user authentication, authorization, API key management, and user profile operations. It uses PostgreSQL for structured user data and implements RBAC (Role-Based Access Control) without JWT tokens, using API keys instead.

## Database Schema (JPA Entities)

### Enums

```java
package com.bookstore.auth.entity;

public enum Role {
    CUSTOMER("Regular customer with browsing and purchasing rights"),
    SELLER("Seller with book management and order handling rights"),
    ADMIN("Administrator with full system access"),
    MODERATOR("Moderator with content approval and review moderation rights");
    
    private final String description;
    
    Role(String description) {
        this.description = description;
    }
    
    public String getDescription() {
        return description;
    }
}

public enum PermissionAction {
    READ, CREATE, UPDATE, DELETE, ACCESS
}

public enum ApiKeyStatus {
    ACTIVE, INACTIVE, EXPIRED, REVOKED
}
```

### User Entity

```java
package com.bookstore.auth.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "users", indexes = {
    @Index(name = "idx_users_email", columnList = "email"),
    @Index(name = "idx_users_is_active", columnList = "is_active")
})
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "email", unique = true, nullable = false, length = 255)
    private String email;
    
    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;
    
    @Column(name = "first_name", nullable = false, length = 100)
    private String firstName;
    
    @Column(name = "last_name", nullable = false, length = 100)
    private String lastName;
    
    @Column(name = "phone", length = 20)
    private String phone;
    
    @Column(name = "date_of_birth")
    private LocalDate dateOfBirth;
    
    @Column(name = "address", columnDefinition = "TEXT")
    private String address;
    
    @Column(name = "city", length = 100)
    private String city;
    
    @Column(name = "state", length = 100)
    private String state;
    
    @Column(name = "country", length = 100)
    private String country;
    
    @Column(name = "postal_code", length = 20)
    private String postalCode;
    
    @Column(name = "is_active", nullable = false)
    private Boolean isActive = true;
    
    @Column(name = "is_email_verified", nullable = false)
    private Boolean isEmailVerified = false;
    
    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
        name = "user_roles",
        joinColumns = @JoinColumn(name = "user_id"),
        inverseJoinColumns = @JoinColumn(name = "role_id"),
        uniqueConstraints = @UniqueConstraint(columnNames = {"user_id", "role_id"})
    )
    private Set<RoleEntity> roles = new HashSet<>();
    
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    private Set<ApiKey> apiKeys = new HashSet<>();
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
    
    // Constructors, getters, and setters
    public User() {}
    
    // Getters and setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }
    
    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }
    
    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public LocalDate getDateOfBirth() { return dateOfBirth; }
    public void setDateOfBirth(LocalDate dateOfBirth) { this.dateOfBirth = dateOfBirth; }
    
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    
    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }
    
    public String getState() { return state; }
    public void setState(String state) { this.state = state; }
    
    public String getCountry() { return country; }
    public void setCountry(String country) { this.country = country; }
    
    public String getPostalCode() { return postalCode; }
    public void setPostalCode(String postalCode) { this.postalCode = postalCode; }
    
    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
    
    public Boolean getIsEmailVerified() { return isEmailVerified; }
    public void setIsEmailVerified(Boolean isEmailVerified) { this.isEmailVerified = isEmailVerified; }
    
    public Set<RoleEntity> getRoles() { return roles; }
    public void setRoles(Set<RoleEntity> roles) { this.roles = roles; }
    
    public Set<ApiKey> getApiKeys() { return apiKeys; }
    public void setApiKeys(Set<ApiKey> apiKeys) { this.apiKeys = apiKeys; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}
```

### Role Entity

```java
package com.bookstore.auth.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "roles")
public class RoleEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "name", unique = true, nullable = false, length = 50)
    private Role name;
    
    @Column(name = "description", columnDefinition = "TEXT")
    private String description;
    
    @ManyToMany(mappedBy = "roles")
    private Set<User> users = new HashSet<>();
    
    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
        name = "role_permissions",
        joinColumns = @JoinColumn(name = "role_id"),
        inverseJoinColumns = @JoinColumn(name = "permission_id"),
        uniqueConstraints = @UniqueConstraint(columnNames = {"role_id", "permission_id"})
    )
    private Set<Permission> permissions = new HashSet<>();
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public RoleEntity() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Role getName() { return name; }
    public void setName(Role name) { this.name = name; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public Set<User> getUsers() { return users; }
    public void setUsers(Set<User> users) { this.users = users; }
    
    public Set<Permission> getPermissions() { return permissions; }
    public void setPermissions(Set<Permission> permissions) { this.permissions = permissions; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

### UserRole Entity (Join Table with Additional Fields)

```java
package com.bookstore.auth.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "user_roles", 
    uniqueConstraints = @UniqueConstraint(columnNames = {"user_id", "role_id"}),
    indexes = {
        @Index(name = "idx_user_roles_user_id", columnList = "user_id"),
        @Index(name = "idx_user_roles_role_id", columnList = "role_id")
    }
)
public class UserRole {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "role_id", nullable = false)
    private RoleEntity role;
    
    @CreationTimestamp
    @Column(name = "assigned_at", nullable = false, updatable = false)
    private LocalDateTime assignedAt;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "assigned_by")
    private User assignedBy;
    
    // Constructors, getters, and setters
    public UserRole() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }
    
    public RoleEntity getRole() { return role; }
    public void setRole(RoleEntity role) { this.role = role; }
    
    public LocalDateTime getAssignedAt() { return assignedAt; }
    public void setAssignedAt(LocalDateTime assignedAt) { this.assignedAt = assignedAt; }
    
    public User getAssignedBy() { return assignedBy; }
    public void setAssignedBy(User assignedBy) { this.assignedBy = assignedBy; }
}
```

### Permission Entity

```java
package com.bookstore.auth.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "permissions")
public class Permission {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(name = "name", unique = true, nullable = false, length = 100)
    private String name;
    
    @Column(name = "resource", nullable = false, length = 100)
    private String resource;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "action", nullable = false, length = 50)
    private PermissionAction action;
    
    @Column(name = "description", columnDefinition = "TEXT")
    private String description;
    
    @ManyToMany(mappedBy = "permissions")
    private Set<RoleEntity> roles = new HashSet<>();
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    // Constructors, getters, and setters
    public Permission() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getResource() { return resource; }
    public void setResource(String resource) { this.resource = resource; }
    
    public PermissionAction getAction() { return action; }
    public void setAction(PermissionAction action) { this.action = action; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public Set<RoleEntity> getRoles() { return roles; }
    public void setRoles(Set<RoleEntity> roles) { this.roles = roles; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
```

### RolePermission Entity (Join Table)

```java
package com.bookstore.auth.entity;

import jakarta.persistence.*;
import java.io.Serializable;

@Entity
@Table(name = "role_permissions",
    uniqueConstraints = @UniqueConstraint(columnNames = {"role_id", "permission_id"}),
    indexes = {
        @Index(name = "idx_role_permissions_role_id", columnList = "role_id"),
        @Index(name = "idx_role_permissions_permission_id", columnList = "permission_id")
    }
)
public class RolePermission implements Serializable {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "role_id", nullable = false)
    private RoleEntity role;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "permission_id", nullable = false)
    private Permission permission;
    
    // Constructors, getters, and setters
    public RolePermission() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public RoleEntity getRole() { return role; }
    public void setRole(RoleEntity role) { this.role = role; }
    
    public Permission getPermission() { return permission; }
    public void setPermission(Permission permission) { this.permission = permission; }
}
```

### ApiKey Entity

```java
package com.bookstore.auth.entity;

import jakarta.persistence.*;
import org.hibernate.annotations.CreationTimestamp;
import java.time.LocalDateTime;

@Entity
@Table(name = "api_keys",
    indexes = {
        @Index(name = "idx_api_keys_user_id", columnList = "user_id"),
        @Index(name = "idx_api_keys_key_hash", columnList = "key_hash"),
        @Index(name = "idx_api_keys_is_active", columnList = "is_active")
    }
)
public class ApiKey {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @Column(name = "key_hash", unique = true, nullable = false, length = 255)
    private String keyHash;
    
    @Column(name = "key_prefix", nullable = false, length = 20)
    private String keyPrefix;
    
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false)
    private ApiKeyStatus status = ApiKeyStatus.ACTIVE;
    
    @Column(name = "expires_at")
    private LocalDateTime expiresAt;
    
    @Column(name = "last_used_at")
    private LocalDateTime lastUsedAt;
    
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @Column(name = "revoked_at")
    private LocalDateTime revokedAt;
    
    // Constructors, getters, and setters
    public ApiKey() {}
    
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }
    
    public String getKeyHash() { return keyHash; }
    public void setKeyHash(String keyHash) { this.keyHash = keyHash; }
    
    public String getKeyPrefix() { return keyPrefix; }
    public void setKeyPrefix(String keyPrefix) { this.keyPrefix = keyPrefix; }
    
    public ApiKeyStatus getStatus() { return status; }
    public void setStatus(ApiKeyStatus status) { this.status = status; }
    
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public void setExpiresAt(LocalDateTime expiresAt) { this.expiresAt = expiresAt; }
    
    public LocalDateTime getLastUsedAt() { return lastUsedAt; }
    public void setLastUsedAt(LocalDateTime lastUsedAt) { this.lastUsedAt = lastUsedAt; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public LocalDateTime getRevokedAt() { return revokedAt; }
    public void setRevokedAt(LocalDateTime revokedAt) { this.revokedAt = revokedAt; }
}
```

## API Endpoints

### 1. User Registration

**Endpoint**: `POST /api/v1/auth/register`

**Description**: Register a new user account.

**Authentication**: Not required

**Request Body**:
```json
{
  "email": "user@example.com",
  "password": "SecurePassword123!",
  "firstName": "John",
  "lastName": "Doe",
  "phone": "+1234567890",
  "dateOfBirth": "1990-01-01"
}
```

**Response** (201 Created):
```json
{
  "userId": 1,
  "email": "user@example.com",
  "message": "User registered successfully. Please verify your email."
}
```

**Error Responses**:
- `400 Bad Request`: Invalid input data
- `409 Conflict`: Email already exists

---

### 2. User Login

**Endpoint**: `POST /api/v1/auth/login`

**Description**: Authenticate user and return API key.

**Authentication**: Not required

**Request Body**:
```json
{
  "email": "user@example.com",
  "password": "SecurePassword123!"
}
```

**Response** (200 OK):
```json
{
  "apiKey": "bk_live_abc123def456ghi789jkl012mno345pqr678stu901vwx234yz",
  "user": {
    "id": 1,
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "roles": ["CUSTOMER"]
  },
  "expiresAt": "2025-12-27T18:30:00Z"
}
```

**Error Responses**:
- `401 Unauthorized`: Invalid credentials
- `403 Forbidden`: Account is deactivated

---

### 3. Logout

**Endpoint**: `POST /api/v1/auth/logout`

**Description**: Invalidate the current API key.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "message": "Logged out successfully"
}
```

---

### 4. Refresh API Key

**Endpoint**: `POST /api/v1/auth/refresh-key`

**Description**: Generate a new API key and invalidate the old one.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "apiKey": "bk_live_new123def456ghi789jkl012mno345pqr678stu901vwx234yz",
  "expiresAt": "2025-12-27T18:30:00Z"
}
```

---

### 5. Get User Profile

**Endpoint**: `GET /api/v1/users/profile`

**Description**: Get the current user's profile.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "id": 1,
  "email": "user@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "phone": "+1234567890",
  "dateOfBirth": "1990-01-01",
  "address": "123 Main St",
  "city": "New York",
  "state": "NY",
  "country": "USA",
  "postalCode": "10001",
  "isEmailVerified": true,
  "createdAt": "2025-01-01T10:00:00Z"
}
```

---

### 6. Update User Profile

**Endpoint**: `PUT /api/v1/users/profile`

**Description**: Update the current user's profile.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "firstName": "Jane",
  "lastName": "Smith",
  "phone": "+1234567890",
  "address": "456 Oak Ave",
  "city": "Los Angeles",
  "state": "CA",
  "country": "USA",
  "postalCode": "90001"
}
```

**Response** (200 OK):
```json
{
  "id": 1,
  "email": "user@example.com",
  "firstName": "Jane",
  "lastName": "Smith",
  "message": "Profile updated successfully"
}
```

---

### 7. Change Password

**Endpoint**: `POST /api/v1/users/change-password`

**Description**: Change user password.

**Authentication**: Required (API Key)

**Request Body**:
```json
{
  "currentPassword": "OldPassword123!",
  "newPassword": "NewPassword456!"
}
```

**Response** (200 OK):
```json
{
  "message": "Password changed successfully"
}
```

**Error Responses**:
- `400 Bad Request`: Invalid current password

---

### 8. Get User by ID

**Endpoint**: `GET /api/v1/users/{userId}`

**Description**: Get user details by ID (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `userId` (Long): User ID

**Response** (200 OK):
```json
{
  "id": 1,
  "email": "user@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "roles": ["CUSTOMER"],
  "isActive": true,
  "createdAt": "2025-01-01T10:00:00Z"
}
```

---

### 9. List All Users

**Endpoint**: `GET /api/v1/users`

**Description**: List all users with pagination (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Query Parameters**:
- `page` (int, default: 0): Page number
- `size` (int, default: 20): Page size
- `search` (string, optional): Search by email or name
- `role` (string, optional): Filter by role
- `isActive` (boolean, optional): Filter by active status

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": 1,
      "email": "user@example.com",
      "firstName": "John",
      "lastName": "Doe",
      "roles": ["CUSTOMER"],
      "isActive": true
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 100,
  "totalPages": 5
}
```

---

### 10. Update User Role

**Endpoint**: `PUT /api/v1/users/{userId}/role`

**Description**: Update user roles (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `userId` (Long): User ID

**Request Body**:
```json
{
  "roles": ["SELLER", "CUSTOMER"]
}
```

**Response** (200 OK):
```json
{
  "userId": 1,
  "roles": ["SELLER", "CUSTOMER"],
  "message": "User roles updated successfully"
}
```

---

### 11. Delete User

**Endpoint**: `DELETE /api/v1/users/{userId}`

**Description**: Soft delete a user (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `userId` (Long): User ID

**Response** (200 OK):
```json
{
  "message": "User deleted successfully"
}
```

---

### 12. Activate User

**Endpoint**: `POST /api/v1/users/{userId}/activate`

**Description**: Activate a deactivated user (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `userId` (Long): User ID

**Response** (200 OK):
```json
{
  "message": "User activated successfully"
}
```

---

### 13. Deactivate User

**Endpoint**: `POST /api/v1/users/{userId}/deactivate`

**Description**: Deactivate a user account (admin only).

**Authentication**: Required (API Key with ADMIN role)

**Path Parameters**:
- `userId` (Long): User ID

**Response** (200 OK):
```json
{
  "message": "User deactivated successfully"
}
```

---

### 14. Get Current User Permissions

**Endpoint**: `GET /api/v1/users/me/permissions`

**Description**: Get all permissions for the current user.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "permissions": [
    {
      "name": "books:read",
      "resource": "books",
      "action": "read"
    },
    {
      "name": "orders:create",
      "resource": "orders",
      "action": "create"
    }
  ]
}
```

---

### 15. Get Current User Roles

**Endpoint**: `GET /api/v1/users/me/roles`

**Description**: Get all roles for the current user.

**Authentication**: Required (API Key)

**Response** (200 OK):
```json
{
  "roles": [
    {
      "name": "CUSTOMER",
      "description": "Regular customer with browsing and purchasing rights"
    }
  ]
}
```

## API Key Management

### API Key Format

```
bk_live_<32-character-random-string>
```

- Prefix: `bk_live_` (or `bk_test_` for test environment)
- Random string: 32 alphanumeric characters

### API Key Generation

1. Generate random 32-character string
2. Hash the full key (including prefix) using SHA-256
3. Store hash in database
4. Return full key to user (only shown once)
5. Store key prefix for identification

### API Key Validation

1. Extract API key from `X-API-Key` header
2. Hash the key using SHA-256
3. Query database for matching hash
4. Verify key is active and not expired
5. Update `last_used_at` timestamp
6. Return user context (ID, roles, permissions)

### API Key Expiration

- Default expiration: 30 days
- Configurable per user or role
- Keys can be refreshed before expiration
- Expired keys are automatically invalidated

## RBAC Implementation

### Role Hierarchy

```
ADMIN > MODERATOR > SELLER > CUSTOMER
```

### Permission Inheritance

- Users can have multiple roles
- Permissions are union of all role permissions
- Admin role has all permissions by default

### Permission Check Flow

1. Extract user context from API key
2. Get all user roles
3. Get all permissions for user roles
4. Check if required permission exists
5. Allow or deny request

## Security Considerations

### Password Hashing

- Use BCrypt with cost factor 12
- Salt is automatically generated
- Never store plain text passwords

### API Key Security

- Keys are hashed before storage
- Keys are never logged in plain text
- Keys can be revoked immediately
- Rate limiting per API key

### Email Verification

- Send verification email on registration
- Require email verification for sensitive operations
- Resend verification email endpoint

## Integration Points

### With API Gateway

- Validates API keys on behalf of gateway
- Returns user context for RBAC enforcement
- Provides user lookup for rate limiting

### With Other Services

- User ID used for ownership checks
- Role information for authorization
- User profile data for personalization

## Error Handling

### Error Response Format

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Error message",
    "timestamp": "2025-12-26T18:30:00Z",
    "path": "/api/v1/auth/login"
  }
}
```

### Common Error Codes

- `INVALID_CREDENTIALS`: Invalid email or password
- `EMAIL_ALREADY_EXISTS`: Email is already registered
- `INVALID_API_KEY`: API key is invalid or expired
- `ACCOUNT_DEACTIVATED`: User account is deactivated
- `INSUFFICIENT_PERMISSIONS`: User lacks required permissions
- `PASSWORD_TOO_WEAK`: Password doesn't meet requirements

## Performance Optimization

### Caching

- Cache user roles and permissions (TTL: 10 minutes)
- Cache API key validation results (TTL: 5 minutes)
- Invalidate cache on role/permission updates

### Database Indexing

- Index on email for fast lookups
- Index on API key hash for validation
- Composite indexes for common queries

## Monitoring

### Metrics

- Login attempts (success/failure)
- API key validations
- User registration rate
- Active users count
- Failed authentication attempts

### Alerts

- High rate of failed logins
- Unusual API key usage patterns
- Account deactivation spikes

