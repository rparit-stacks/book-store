#!/bin/bash

# User Registration - CURL Command
# Endpoint: POST /api/auth/register

curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "customer@example.com",
    "phone": "+919876543210",
    "password": "SecurePass123!",
    "firstName": "John",
    "lastName": "Doe"
  }'

echo ""

