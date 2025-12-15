# OmniCore MENA - API Contract (OpenAPI)

## Executive Summary

OmniCore MENA provides a comprehensive REST API with OpenAPI 3.0 specification covering all business operations. The API supports multi-tenancy, offline synchronization, extensive customization, and is designed for Iraqi businesses with Arabic-first support.

---

## API Overview

### Base URL
```
Production: https://api.omnicore.iq/v1
Staging: https://staging-api.omnicore.iq/v1
Development: http://localhost:3000/v1
```

### API Versioning
- URL-based versioning: `/v1/`, `/v2/`, etc.
- Current version: v1
- Backward compatibility maintained for at least 12 months
- Deprecation notices sent 6 months before retirement

### Content Type
All API requests and responses use JSON:
```
Content-Type: application/json
```

### Character Encoding
UTF-8 encoding throughout, supporting Arabic text

---

## Authentication

### JWT Bearer Tokens

The API uses JWT (JSON Web Tokens) for authentication.

#### Login Flow
1. Client sends credentials (email/phone + password)
2. Server validates credentials
3. Server returns access token + refresh token
4. Client stores tokens securely
5. Client includes token in Authorization header

#### Token Structure
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresIn": 900,
  "user": { ... }
}
```

#### Access Token
- Short-lived: 15 minutes
- Used for API requests
- Contains user and organization claims

#### Refresh Token
- Long-lived: 7 days
- Used to obtain new access tokens
- Rotated on each refresh
- Single-use (revoked after use)

### API Request Example
```bash
curl -X GET https://api.omnicore.iq/v1/customers \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." \
  -H "X-Organization-ID: 123e4567-e89b-12d3-a456-426614174000"
```

---

## Multi-Tenancy

### Organization Context

Every API request must include organization context through header:

```http
X-Organization-ID: 123e4567-e89b-12d3-a456-426614174000
```

### Data Isolation

All data queries are automatically filtered by organization:
- Organization ID is enforced at database level (RLS)
- Users can only access data from their organization
- Branch-level filtering supported

### Branch Context

For multi-location businesses, branch context can be specified:
```http
X-Branch-ID: abcdefgh-1234-5678-9abc-defghijklmnop
```

---

## Request/Response Patterns

### Standard Response Format

#### Success Response
```json
{
  "data": { ... },
  "meta": {
    "total": 100,
    "page": 1,
    "limit": 20,
    "totalPages": 5
  }
}
```

#### Error Response
```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "error": "Bad Request",
  "timestamp": "2025-01-01T00:00:00Z",
  "path": "/api/invoices",
  "details": [
    {
      "field": "customerId",
      "message": "Customer ID is required"
    }
  ]
}
```

### Pagination

All list endpoints support pagination:

**Parameters:**
- `page` (default: 1) - Page number (1-based)
- `limit` (default: 20, max: 100) - Items per page

**Response:**
```json
{
  "data": [...],
  "meta": {
    "total": 250,
    "page": 1,
    "limit": 20,
    "totalPages": 13
  }
}
```

### Filtering

Filters are passed as query parameters:
```http
GET /api/invoices?status=paid&startDate=2025-01-01&endDate=2025-01-31
```

### Search

Text search using `search` parameter:
```http
GET /api/customers?search=أحمد
```

Searches across multiple fields (name, email, phone).

### Sorting

Sort results using `sortBy` and `sortOrder`:
```http
GET /api/products?sortBy=createdAt&sortOrder=desc
```

---

## Rate Limiting

### Rate Limits

| Endpoint Category | Limit | Window |
|-------------------|-------|--------|
| Authentication | 5 requests | 1 minute |
| General APIs | 1000 requests | 1 hour |
| Bulk Operations | 100 requests | 1 hour |
| Reports | 50 requests | 1 hour |

### Rate Limit Headers

Every response includes rate limit information:
```http
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 999
X-RateLimit-Reset: 1640995200
```

### Rate Limit Exceeded

```json
{
  "statusCode": 429,
  "message": "Rate limit exceeded",
  "error": "Too Many Requests",
  "timestamp": "2025-01-01T00:00:00Z",
  "path": "/api/customers",
  "retryAfter": 60
}
```

---

## Business Type-Specific Endpoints

### Retail
- Quick sale endpoint: `POST /pos/quick-sale`
- Barcode search: `GET /products/search?q={barcode}`
- Low stock alerts: `GET /products?lowStock=true`

### Wholesale
- Credit management: Customer has `creditLimit`
- Payment terms: Customer has `paymentTerms` (days)
- Approval workflow: `POST /invoices/{id}/approve`

### Pharmacy
- Prescription support: Product metadata includes `requiresPrescription`
- Drug interactions: Custom field `drug_interaction_code`
- Controlled substances: Custom field tracking

### Restaurant
- Table management: Invoice includes `tableNumber` (custom field)
- Kitchen display: `GET /orders?status=preparing`
- Menu items: Product with category `menu`

### Warehouse
- Location tracking: Stock movements include `locationId`
- Multi-client: Support for client segregation
- Batch tracking: Product has `batchNumber` field

### Clinic
- Patient records: Customer entity used as patient
- Appointments: Custom entity via extensions
- Medical records: Encrypted custom fields

### Factory
- Production orders: Custom workflow
- BOM (Bill of Materials): Product has `bomItems`
- Work orders: Purchase order used for production

### Service Business
- Work orders: Custom entity
- Time tracking: Custom fields on work orders
- Service catalog: Product used for services

---

## Offline Synchronization

### Sync Architecture

OmniCore supports full offline operation:

1. **Local Storage**: SQLite database on device
2. **Change Tracking**: All changes logged in sync queue
3. **Conflict Resolution**: Automatic and manual resolution
4. **Batch Sync**: Efficient bulk operations

### Sync Flow

#### Push Changes (Client → Server)
```http
POST /sync/push
{
  "operations": [
    {
      "entityType": "invoice",
      "entityId": "uuid-123",
      "operation": "create",
      "data": { ... },
      "version": 1
    }
  ]
}
```

**Response:**
```json
{
  "results": [
    {
      "entityId": "uuid-123",
      "status": "synced",
      "version": 1
    }
  ]
}
```

#### Pull Changes (Server → Client)
```http
POST /sync/pull
{
  "timestamp": "2025-01-01T00:00:00Z",
  "entityTypes": ["invoice", "customer", "product"]
}
```

**Response:**
```json
{
  "timestamp": "2025-01-01T01:00:00Z",
  "changes": {
    "invoice": [
      {
        "entityId": "uuid-456",
        "data": { ... },
        "version": 2,
        "lastModified": "2025-01-01T00:30:00Z"
      }
    ]
  }
}
```

### Conflict Resolution

When conflicts detected:
```json
{
  "entityType": "invoice",
  "entityId": "uuid-123",
  "serverVersion": 3,
  "clientVersion": 1,
  "serverData": { ... },
  "clientData": { ... },
  "lastModified": "2025-01-01T00:00:00Z"
}
```

**Resolution Strategies:**
1. **Automatic (Last-Write-Wins)**: Server wins if newer
2. **Merge**: Combine non-conflicting fields
3. **Manual**: Prompt user to resolve

---

## Custom Fields

### Dynamic Schema

Custom fields extend standard entities:

**Get Custom Fields:**
```http
GET /custom-fields?entityType=product
```

**Response:**
```json
[
  {
    "id": "field-123",
    "entityType": "product",
    "fieldKey": "allergens",
    "fieldType": "multi_select",
    "label": {
      "ar": "مسببات الحساسية",
      "en": "Allergens"
    },
    "isRequired": false,
    "uiConfig": {
      "options": [
        {"value": "nuts", "label": {"ar": "مكسرات", "en": "Nuts"}},
        {"value": "dairy", "label": {"ar": "ألبان", "en": "Dairy"}}
      ]
    }
  }
]
```

### Form Schema

Get complete form including standard + custom fields:
```http
GET /custom-fields/form-schema?entityType=product
```

**Response:**
```json
{
  "entityType": "product",
  "fields": [
    {
      "key": "name",
      "type": "text",
      "label": "Name",
      "required": true
    },
    {
      "key": "allergens",
      "type": "multi_select",
      "label": "Allergens",
      "required": false,
      "options": [...]
    }
  ]
}
```

---

## Workflows

### Creating Workflow

Workflows define state machines for entities:

```http
POST /workflows
{
  "entityType": "invoice",
  "name": "Invoice Approval",
  "definition": {
    "states": [
      {"id": "draft", "label": {"ar": "مسودة", "en": "Draft"}},
      {"id": "pending", "label": {"ar": "في الانتظار", "en": "Pending"}},
      {"id": "approved", "label": {"ar": "موافق عليه", "en": "Approved"}}
    ],
    "transitions": [
      {"from": "draft", "to": "pending", "name": "submit"},
      {"from": "pending", "to": "approved", "name": "approve"}
    ]
  },
  "initialState": "draft"
}
```

### Executing Transitions

```http
POST /workflows/{workflowId}/transition
{
  "entityId": "invoice-uuid",
  "transitionName": "approve"
}
```

---

## Reports & Analytics

### Sales Report

```http
GET /reports/sales?startDate=2025-01-01&endDate=2025-01-31&groupBy=day
```

**Response:**
```json
{
  "period": {
    "startDate": "2025-01-01",
    "endDate": "2025-01-31"
  },
  "summary": {
    "totalSales": 5000000,
    "totalInvoices": 150,
    "averageInvoiceValue": 33333.33
  },
  "data": [
    {
      "date": "2025-01-01",
      "sales": 200000,
      "invoices": 6
    }
  ]
}
```

### Custom Reports

Build custom reports:
```http
POST /reports/custom
{
  "entityType": "invoice",
  "fields": ["id", "totalAmount", "customer.name", "status"],
  "filters": [
    {
      "field": "issueDate",
      "operator": "gte",
      "value": "2025-01-01"
    }
  ],
  "groupBy": ["status"],
  "orderBy": [{"field": "totalAmount", "direction": "desc"}]
}
```

### Export Reports

```http
POST /reports/export
{
  "reportType": "sales",
  "format": "xlsx",
  "filters": {
    "startDate": "2025-01-01",
    "endDate": "2025-01-31"
  }
}
```

**Response:**
```json
{
  "exportId": "export-uuid",
  "status": "pending",
  "downloadUrl": "https://api.omnicore.iq/v1/exports/export-uuid/download",
  "expiresAt": "2025-01-08T00:00:00Z"
}
```

---

## File Management

### Upload File

```http
POST /files/upload
Content-Type: multipart/form-data

{
  "file": [binary data],
  "entityType": "product",
  "entityId": "product-uuid"
}
```

**Response:**
```json
{
  "id": "file-uuid",
  "fileName": "product-image.jpg",
  "originalName": "image.jpg",
  "mimeType": "image/jpeg",
  "size": 1024000,
  "downloadUrl": "https://api.omnicore.iq/v1/files/file-uuid",
  "createdAt": "2025-01-01T00:00:00Z"
}
```

### Download File

```http
GET /files/{fileId}
Authorization: Bearer ...

Response: Binary file data
```

---

## Error Handling

### HTTP Status Codes

| Code | Meaning | Description |
|------|---------|-------------|
| 200 | OK | Success |
| 201 | Created | Resource created |
| 204 | No Content | Success, no response body |
| 400 | Bad Request | Invalid request |
| 401 | Unauthorized | Authentication required |
| 403 | Forbidden | No permission |
| 404 | Not Found | Resource not found |
| 409 | Conflict | Resource already exists |
| 422 | Unprocessable Entity | Validation failed |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Internal Server Error | Server error |

### Error Types

#### Validation Error (422)
```json
{
  "statusCode": 422,
  "message": "Validation failed",
  "error": "Unprocessable Entity",
  "details": [
    {
      "field": "email",
      "message": "Email must be valid"
    },
    {
      "field": "password",
      "message": "Password must be at least 8 characters"
    }
  ]
}
```

#### Conflict Error (409)
```json
{
  "statusCode": 409,
  "message": "Customer with this email already exists",
  "error": "Conflict"
}
```

#### Not Found (404)
```json
{
  "statusCode": 404,
  "message": "Customer not found",
  "error": "Not Found"
}
```

---

## Arabic Language Support

### Arabic Text

All API endpoints accept and return Arabic text:
```json
{
  "name": "عميل جديد",
  "address": "بغداد، الكرادة"
}
```

### RTL Support

UI should handle RTL text rendering:
- Arabic text flows right-to-left
- Mixed content (Arabic + English) supported

### Date Formatting

Dates returned in ISO 8601 format:
```json
{
  "createdAt": "2025-01-01T00:00:00Z"
}
```

Client can format for Arabic locale.

### Number Formatting

Numbers in responses:
```json
{
  "totalAmount": 5000
}
```

IQD formatting: ٥٬٠٠٠ د.ع (client-side rendering)

---

## Webhooks (Planned)

### Webhook Support

Future version will support webhooks for real-time notifications:

```json
{
  "event": "invoice.created",
  "timestamp": "2025-01-01T00:00:00Z",
  "data": {
    "invoice": { ... }
  }
}
```

### Webhook Events

- `invoice.created`
- `invoice.approved`
- `invoice.paid`
- `customer.created`
- `low.stock`
- `payment.received`

---

## API Testing

### Postman Collection

A comprehensive Postman collection is available:
- All endpoints documented
- Pre-configured environments
- Example requests/responses
- Test scripts

### OpenAPI Specification

Full OpenAPI 3.0 specification available:
- `/backend/src/docs/openapi/openapi.yaml`
- Generate clients in multiple languages
- Import into Swagger UI

### Example Requests

**Create Customer:**
```bash
curl -X POST https://api.omnicore.iq/v1/customers \
  -H "Authorization: Bearer {token}" \
  -H "X-Organization-ID: {orgId}" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "أحمد محمد",
    "email": "ahmad@example.com",
    "phone": "+9647701234567",
    "customerType": "regular"
  }'
```

**Create Invoice:**
```bash
curl -X POST https://api.omnicore.iq/v1/invoices \
  -H "Authorization: Bearer {token}" \
  -H "X-Organization-ID: {orgId}" \
  -H "Content-Type: application/json" \
  -d '{
    "branchId": "branch-uuid",
    "customerId": "customer-uuid",
    "items": [
      {
        "productId": "product-uuid",
        "quantity": 2,
        "unitPrice": 5000
      }
    ],
    "paymentMethod": "cash"
  }'
```

---

## SDKs & Client Libraries

### Official SDKs (Planned)

- **JavaScript/TypeScript**: For web and Node.js
- **Dart/Flutter**: For mobile apps
- **Python**: For backend integrations
- **PHP**: For Laravel integration

### Third-Party Integrations

#### Accounting Software
- QuickBooks integration
- Xero integration
- Local Iraqi accounting systems

#### Banking
- Iraqi bank APIs
- Payment processors
- Mobile payment (Zain Cash, etc.)

#### E-commerce
- Shopify integration
- WooCommerce plugin
- Local marketplace APIs

---

## Performance

### Caching

- Redis cache for frequently accessed data
- Cache keys include organization ID
- Cache TTL varies by endpoint type

### Response Time SLAs

| Endpoint Type | SLA |
|---------------|-----|
| Authentication | < 200ms |
| Read Operations | < 500ms |
| Write Operations | < 1000ms |
| Reports | < 5000ms |

### Pagination Limits

- Default: 20 items
- Maximum: 100 items
- Use cursor-based pagination for large datasets

---

## Security

### HTTPS Only

All API communication over HTTPS with TLS 1.3

### CORS

Cross-Origin Resource Sharing configured:
- Allowed origins: Your domain(s)
- Allowed methods: GET, POST, PUT, DELETE, OPTIONS
- Allowed headers: Authorization, Content-Type, etc.

### API Keys (Service Accounts)

For server-to-server integrations:
```http
Authorization: ApiKey {api_key}
```

### Audit Logging

All API requests logged:
- User ID
- Organization ID
- Endpoint accessed
- Timestamp
- IP address
- User agent

---

## Deprecation Policy

### Version Lifecycle

1. **Active**: Fully supported, receives updates
2. **Maintenance**: Bug fixes only, no new features
3. **Deprecated**: Will be retired, use newer version
4. **Retired**: No longer available

### Deprecation Timeline

- Announce deprecation: 6 months before retirement
- Provide migration guide
- Support both versions during transition
- Retire old version

---

## Support & Resources

### Documentation
- API Reference: https://docs.omnicore.iq/api
- Getting Started Guide: https://docs.omnicore.iq/getting-started
- Code Examples: https://github.com/omnicore/examples

### Support Channels
- Email: api-support@omnicore.iq
- Slack: https://omnicore.slack.com
- GitHub Issues: https://github.com/omnicore/api/issues

### Status Page
- API Status: https://status.omnicore.iq
- Incident History
- Scheduled Maintenance

---

## Conclusion

OmniCore MENA's API provides:

1. **Comprehensive Coverage**: All business operations supported
2. **Multi-Tenant**: Complete organization isolation
3. **Offline-First**: Full sync capability
4. **Extensible**: Custom fields and workflows
5. **Arabic-Native**: Full Arabic language support
6. **Secure**: JWT authentication, RBAC, audit logging
7. **Well-Documented**: OpenAPI spec, examples, SDKs
8. **Performant**: Caching, pagination, rate limiting
9. **Scalable**: Designed for thousands of organizations
10. **Standards-Based**: REST, OpenAPI, JSON

The API enables seamless integration with OmniCore across web, mobile, and desktop applications.

**Next Steps**: Proceed to Deliverable #11 - Auth, Policies & Audit Implementation
