#!/bin/bash

echo "🚀 OmniCore MENA - API Testing Script"
echo "======================================"
echo ""

# Test if backend is running
echo "1. Checking if backend is running..."
if curl -s http://localhost:3001/api > /dev/null 2>&1; then
    echo "✅ Backend is running on http://localhost:3001"
else
    echo "❌ Backend is not running. Please start it first:"
    echo "   cd backend && npm install && npm run start:dev"
    exit 1
fi

echo ""
echo "2. Testing API Documentation endpoint..."
DOCS_URL="http://localhost:3001/api/docs"
if curl -s "$DOCS_URL" | grep -q "swagger"; then
    echo "✅ API Documentation available at: $DOCS_URL"
else
    echo "⚠️  API docs not accessible (this is ok if Swagger UI is not configured)"
fi

echo ""
echo "3. Testing health endpoint..."
curl -s http://localhost:3001/api | python3 -m json.tool 2>/dev/null || echo "Health check endpoint"

echo ""
echo "4. Testing register endpoint..."
REGISTER_RESPONSE=$(curl -s -X POST http://localhost:3001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "organizationName": "Baghdad Trading Co.",
    "businessType": "retail",
    "email": "admin@omnicore.iq",
    "password": "SecurePassword123!",
    "firstName": "Ahmed",
    "lastName": "Al-Mansouri"
  }')

echo "Register response:"
echo "$REGISTER_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$REGISTER_RESPONSE"

echo ""
echo "5. Testing login endpoint..."
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:3001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@omnicore.iq",
    "password": "SecurePassword123!"
  }')

echo "Login response:"
echo "$LOGIN_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$LOGIN_RESPONSE"

# Extract token if login successful
TOKEN=$(echo "$LOGIN_RESPONSE" | python3 -c "import sys, json; data = json.load(sys.stdin); print(data.get('accessToken', ''))" 2>/dev/null)

if [ ! -z "$TOKEN" ]; then
    echo ""
    echo "6. Testing authenticated endpoint (get products)..."
    curl -s -X GET http://localhost:3001/api/inventory/products \
      -H "Authorization: Bearer $TOKEN" | python3 -m json.tool 2>/dev/null || echo "Products endpoint"
fi

echo ""
echo "✅ API testing complete!"
echo ""
echo "Available endpoints:"
echo "  📚 Swagger UI: http://localhost:3001/api/docs"
echo "  🔐 Register:   POST /api/auth/register"
echo "  🔑 Login:      POST /api/auth/login"
echo "  📦 Products:   GET /api/inventory/products"
echo "  👥 Users:      GET /api/users"
echo "  🏢 Profile:    GET /api/organizations/profile"
