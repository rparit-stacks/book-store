# CURL Commands for Bookstore API

## User Registration

### Basic Registration
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "customer@example.com",
    "phone": "+919876543210",
    "password": "SecurePass123!",
    "firstName": "John",
    "lastName": "Doe"
  }'
```

### Registration (Without Phone - Optional)
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "SecurePass123!",
    "firstName": "Jane",
    "lastName": "Smith"
  }'
```

### Registration (Windows PowerShell)
```powershell
curl.exe -X POST http://localhost:8080/api/auth/register `
  -H "Content-Type: application/json" `
  -d '{\"email\":\"customer@example.com\",\"phone\":\"+919876543210\",\"password\":\"SecurePass123!\",\"firstName\":\"John\",\"lastName\":\"Doe\"}'
```

## User Login

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "customer@example.com",
    "password": "SecurePass123!"
  }'
```

## Get Current User Profile (Requires Authentication)

```bash
curl -X GET http://localhost:8080/api/users/profile \
  -H "Authorization: Bearer YOUR_JWT_TOKEN_HERE"
```

## Update User Profile (Requires Authentication)

```bash
curl -X PUT http://localhost:8080/api/users/profile \
  -H "Authorization: Bearer YOUR_JWT_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "+919876543211",
    "firstName": "John",
    "lastName": "Updated"
  }'
```

## Notes

- **Password Requirements**: Minimum 8 characters
- **Email**: Must be a valid email format
- **Phone**: Optional, but if provided should be valid format
- **First Name & Last Name**: Required fields

## Example Response (Registration)

```json
{
  "id": 1,
  "email": "customer@example.com",
  "phone": "+919876543210",
  "firstName": "John",
  "lastName": "Doe",
  "role": "CUSTOMER",
  "enabled": true,
  "createdAt": "2025-12-27T15:30:00",
  "updatedAt": "2025-12-27T15:30:00"
}
```

