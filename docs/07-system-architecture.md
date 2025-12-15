# OmniCore MENA - System Architecture

## Executive Summary

OmniCore MENA is built on a modern, cloud-native architecture designed for scalability, reliability, and offline-first operation. The system uses a microservices approach with clear separation of concerns, supporting multi-tenancy, multi-location businesses across Iraq.

---

## High-Level System Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                                CLIENT LAYER                                  │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐          │
│  │   Flutter Web    │  │  Flutter Mobile  │  │  Electron App    │          │
│  │   (Admin/Web)    │  │   (iOS/Android)  │  │   (Windows)      │          │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘          │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                              ┌───────┴────────┐
                              │                │
                              ▼                ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              API GATEWAY                                    │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │ Load         │  │ Rate         │  │ Authentication│  │ Request      │   │
│  │ Balancer     │  │ Limiting     │  │ & Authorization│ │ Routing      │   │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                              ┌───────┴────────┐
                              │                │
                              ▼                ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                          MICROSERVICES LAYER                                 │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │   Auth       │  │   Users      │  │ Organizations│  │   Roles &    │   │
│  │  Service     │  │   Service    │  │   Service    │  │  Policies    │   │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘   │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │   Sales      │  │ Inventory    │  │  Customers   │  │  Suppliers   │   │
│  │  Service     │  │   Service    │  │   Service    │  │   Service    │   │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘   │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │    Workflow  │  │   Reports    │  │   Sync       │  │  Notifications│   │
│  │   Service    │  │   Service    │  │   Service    │  │   Service    │   │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘   │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                     │
│  │   File       │  │   Audit      │  │  Extension   │                     │
│  │  Service     │  │   Service    │  │   Service    │                     │
│  └──────────────┘  └──────────────┘  └──────────────┘                     │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                              ┌───────┴────────┐
                              │                │
                              ▼                ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                          DATA LAYER                                         │
│                                                                             │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐          │
│  │   PostgreSQL     │  │      Redis       │  │    File Storage  │          │
│  │   (Primary DB)   │  │   (Cache/Queue)  │  │     (S3/MinIO)   │          │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘          │
│                                                                             │
│  ┌──────────────────┐  ┌──────────────────┐                                │
│  │    Elasticsearch │  │   TimescaleDB    │                                │
│  │  (Full-text/Search)│ │  (Time-series)   │                                │
│  └──────────────────┘  └──────────────────┘                                │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                              ┌───────┴────────┐
                              │                │
                              ▼                ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                        INFRASTRUCTURE LAYER                                 │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │   Docker     │  │   Kubernetes │  │   CI/CD      │  │  Monitoring  │   │
│  │  Containers  │  │  Orchestration│ │   Pipeline   │  │  (Grafana)   │   │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘   │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                     │
│  │  Backups     │  │   Logging    │  │   Tracing    │                     │
│  │  (S3/MinIO)  │  │  (ELK Stack) │  │  (Jaeger)    │                     │
│  └──────────────┘  └──────────────┘  └──────────────┘                     │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Backend Service Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         API GATEWAY (Kong/Nginx)                            │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  Routes:                                                              │  │
│  │  /api/auth/*          → Auth Service                                 │  │
│  │  /api/users/*         → User Service                                 │  │
│  │  /api/orgs/*          → Organization Service                         │  │
│  │  /api/sales/*         → Sales Service                                │  │
│  │  /api/inventory/*     → Inventory Service                            │  │
│  │  /api/customers/*     → Customer Service                             │  │
│  │  /api/suppliers/*     → Supplier Service                             │  │
│  │  /api/workflows/*     → Workflow Service                             │  │
│  │  /api/reports/*       → Report Service                               │  │
│  │  /api/sync/*          → Sync Service                                 │  │
│  │  /api/notifications/* → Notification Service                         │  │
│  │  /api/files/*         → File Service                                 │  │
│  │  /api/audit/*         → Audit Service                                │  │
│  │  /api/extensions/*    → Extension Service                            │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  Features:                                                                  │
│  • Authentication (JWT/OAuth)                                               │
│  • Rate Limiting                                                            │
│  • Request/Response Logging                                                 │
│  • API Versioning                                                           │
│  • Load Balancing                                                           │
│  • SSL Termination                                                          │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
                                            │
                            ┌───────────────┴───────────────┐
                            │                               │
                            ▼                               ▼

┌──────────────────────────────┐                  ┌──────────────────────────────┐
│      AUTH SERVICE            │                  │      USER SERVICE            │
│                              │                  │                              │
│  ┌────────────────────────┐  │                  │  ┌────────────────────────┐  │
│  │ Endpoints:             │  │                  │  │ Endpoints:             │  │
│  │ • POST /login          │  │                  │  │ • GET /users           │  │
│  │ • POST /register       │  │                  │  │ • GET /users/:id       │  │
│  │ • POST /refresh-token  │  │                  │  │ • POST /users          │  │
│  │ • POST /logout         │  │                  │  │ • PUT /users/:id       │  │
│  │ • GET /verify          │  │                  │  │ • DELETE /users/:id    │  │
│  └────────────────────────┘  │                  │  └────────────────────────┘  │
│                              │                  │                              │
│  Responsibilities:           │                  │  Responsibilities:           │
│  • JWT token management      │                  │  • User CRUD operations      │
│  • Password hashing          │                  │  • User profiles              │
│  • MFA handling              │                  │  • Password reset             │
│  • Session management        │                  │  • User preferences           │
│  • OAuth integration         │                  │  • Profile customization      │
└──────────────────────────────┘                  └──────────────────────────────┘

┌──────────────────────────────┐                  ┌──────────────────────────────┐
│   ORGANIZATION SERVICE       │                  │   ROLES & POLICIES           │
│                              │                  │      SERVICE                  │
│  ┌────────────────────────┐  │                  │  ┌────────────────────────┐  │
│  │ Endpoints:             │  │                  │  │ Endpoints:             │  │
│  │ • GET /orgs            │  │                  │  │ • GET /roles           │  │
│  │ • POST /orgs           │  │                  │  │ • POST /roles          │  │
│  │ • GET /orgs/:id        │  │                  │  │ • GET /policies        │  │
│  │ • PUT /orgs/:id        │  │                  │  │ • POST /policies       │  │
│  │ • GET /orgs/:id/branches│  │                 │  │ • PUT /policies/:id    │  │
│  └────────────────────────┘  │                  │  └────────────────────────┘  │
│                              │                  │                              │
│  Responsibilities:           │                  │  Responsibilities:           │
│  • Multi-tenant isolation    │                  │  • Role management            │
│  • Organization settings     │                  │  • Policy evaluation          │
│  • Branch management         │                  │  • Permission checking        │
│  • Billing integration       │                  │  • Context-aware rules        │
└──────────────────────────────┘                  └──────────────────────────────┘

┌──────────────────────────────┐                  ┌──────────────────────────────┐
│      SALES SERVICE           │                  │    INVENTORY SERVICE         │
│                              │                  │                              │
│  ┌────────────────────────┐  │                  │  ┌────────────────────────┐  │
│  │ Endpoints:             │  │                  │  │ Endpoints:             │  │
│  │ • GET /sales           │  │                  │  │ • GET /products        │  │
│  │ • POST /sales          │  │                  │  │ • POST /products       │  │
│  │ • GET /sales/:id       │  │                  │  │ • GET /stock           │  │
│  │ • PUT /sales/:id       │  │                  │  │ • POST /stock/movement │  │
│  │ • DELETE /sales/:id    │  │                  │  │ • GET /categories      │  │
│  └────────────────────────┘  │                  │  └────────────────────────┘  │
│                              │                  │                              │
│  Responsibilities:           │                  │  Responsibilities:           │
│  • Invoice generation        │                  │  • Product catalog           │
│  • Payment processing        │                  │  • Stock tracking            │
│  • Sales reporting           │                  │  • Batch/lot tracking        │
│  • Receipt printing          │                  │  • Expiry date tracking      │
│  • Discount management       │                  │  • Low stock alerts          │
└──────────────────────────────┘                  └──────────────────────────────┘

┌──────────────────────────────┐                  ┌──────────────────────────────┐
│    CUSTOMER SERVICE          │                  │    SUPPLIER SERVICE          │
│                              │                  │                              │
│  ┌────────────────────────┐  │                  │  ┌────────────────────────┐  │
│  │ Endpoints:             │  │                  │  │ Endpoints:             │  │
│  │ • GET /customers       │  │                  │  │ • GET /suppliers       │  │
│  │ • POST /customers      │  │                  │  │ • POST /suppliers      │  │
│  │ • GET /customers/:id   │  │                  │  │ • GET /suppliers/:id   │  │
│  │ • PUT /customers/:id   │  │                  │  │ • PUT /suppliers/:id   │  │
│  │ • GET /customers/:id/  │  │                  │  │ • GET /purchase-orders │  │
│  │   history              │  │                  │  │ • POST /purchase-orders│  │
│  └────────────────────────┘  │                  │  └────────────────────────┘  │
│                              │                  │                              │
│  Responsibilities:           │                  │  Responsibilities:           │
│  • Customer database         │                  │  • Supplier management        │
│  • Customer credit tracking  │                  │  • Purchase orders            │
│  • Loyalty programs          │                  │  • Supplier invoices          │
│  • Communication history     │                  │  • Payment tracking           │
└──────────────────────────────┘                  └──────────────────────────────┘

┌──────────────────────────────┐                  ┌──────────────────────────────┐
│     WORKFLOW SERVICE         │                  │     REPORT SERVICE           │
│                              │                  │                              │
│  ┌────────────────────────┐  │                  │  ┌────────────────────────┐  │
│  │ Endpoints:             │  │                  │  │ Endpoints:             │  │
│  │ • GET /workflows       │  │                  │  │ • GET /reports         │  │
│  │ • POST /workflows      │  │                  │  │ • POST /reports        │  │
│  │ • PUT /workflows/:id   │  │                  │  │ • GET /reports/:id     │  │
│  │ • POST /workflows/     │  │                  │  │ • GET /analytics       │  │
│  │   :id/transition       │  │                  │  │ • GET /export          │  │
│  └────────────────────────┘  │                  │  └────────────────────────┘  │
│                              │                  │                              │
│  Responsibilities:           │                  │  Responsibilities:           │
│  • Workflow definitions      │                  │  • Report generation          │
│  • State machine engine      │                  │  • Analytics engine           │
│  • Approval chains           │                  │  • Data export                │
│  • Automation triggers       │                  │  • Dashboard widgets          │
└──────────────────────────────┘                  └──────────────────────────────┘

┌──────────────────────────────┐                  ┌──────────────────────────────┐
│       SYNC SERVICE           │                  │  NOTIFICATION SERVICE        │
│                              │                  │                              │
│  ┌────────────────────────┐  │                  │  ┌────────────────────────┐  │
│  │ Endpoints:             │  │                  │  │ Endpoints:             │  │
│  │ • POST /sync/pull      │  │                  │  │ • GET /notifications   │  │
│  │ • POST /sync/push      │  │                  │  │ • POST /notifications  │  │
│  │ • GET /sync/status     │  │                  │  │ • PUT /notifications   │  │
│  │ • POST /sync/resolve   │  │                  │  │ • POST /send           │  │
│  │ • GET /sync/conflicts  │  │                  │  │ • POST /templates      │  │
│  └────────────────────────┘  │                  │  └────────────────────────┘  │
│                              │                  │                              │
│  Responsibilities:           │                  │  Responsibilities:           │
│  • Offline data sync         │                  │  • Push notifications        │
│  • Conflict resolution       │                  │  • Email notifications       │
│  • Change tracking           │                  │  • SMS notifications         │
│  • Delta synchronization     │                  │  • WhatsApp integration      │
└──────────────────────────────┘                  │  • Notification templates    │
                                                   └──────────────────────────────┘

┌──────────────────────────────┐                  ┌──────────────────────────────┐
│      FILE SERVICE            │                  │      AUDIT SERVICE           │
│                              │                  │                              │
│  ┌────────────────────────┐  │                  │  ┌────────────────────────┐  │
│  │ Endpoints:             │  │                  │  │ Endpoints:             │  │
│  │ • POST /upload         │  │                  │  │ • GET /audit-logs      │  │
│  │ • GET /files/:id       │  │                  │  │ • POST /audit-logs     │  │
│  │ • DELETE /files/:id    │  │                  │  │ • GET /audit-logs/:id  │  │
│  │ • POST /files/:id/     │  │                  │  │ • GET /reports         │  │
│  │   share                │  │                  │  │ • GET /search          │  │
│  └────────────────────────┘  │                  │  └────────────────────────┘  │
│                              │                  │                              │
│  Responsibilities:           │                  │  Responsibilities:           │
│  • File upload/download      │                  │  • Audit log storage         │
│  • Image processing          │                  │  • Log search                │
│  • Secure file sharing       │                  │  • Compliance reporting      │
│  • Version control           │                  │  • Real-time monitoring      │
└──────────────────────────────┘                  └──────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│                          EXTENSION SERVICE                                   │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │ Endpoints:                                                            │  │
│  │ • GET /extensions              → List installed extensions          │  │
│  │ • POST /extensions             → Install extension                   │  │
│  │ • PUT /extensions/:id          → Update extension                    │  │
│  │ • DELETE /extensions/:id       → Uninstall extension                 │  │
│  │ • POST /extensions/:id/config  → Configure extension                 │  │
│  │ • GET /extensions/:id/logs     → Extension logs                      │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  Responsibilities:                                                          │
│  • Extension lifecycle management                                          │
│  • Plugin sandboxing                                                       │
│  • Extension configuration                                                 │
│  • API routing for extensions                                              │
│  • Extension security                                                      │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Database Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                            DATABASE LAYER                                   │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                    POSTGRESQL (Primary Database)                     │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │ Core Schema (Multi-tenant)                                 │  │  │
│  │  │                                                             │  │  │
│  │  │  organizations                                             │  │  │
│  │  │  ├─ id, name, business_type, settings                      │  │  │
│  │  │                                                             │  │  │
│  │  │  branches                                                  │  │  │
│  │  │  ├─ id, organization_id, name, location                    │  │  │
│  │  │                                                             │  │  │
│  │  │  users                                                     │  │  │
│  │  │  ├─ id, organization_id, branch_id, email, role            │  │  │
│  │  │                                                             │  │  │
│  │  │  roles                                                     │  │  │
│  │  │  ├─ id, organization_id, name, permissions                 │  │  │
│  │  │                                                             │  │  │
│  │  │  products                                                  │  │  │
│  │  │  ├─ id, organization_id, sku, name, price, stock           │  │  │
│  │  │                                                             │  │  │
│  │  │  customers                                                 │  │  │
│  │  │  ├─ id, organization_id, name, phone, email, credit_limit  │  │  │
│  │  │                                                             │  │  │
│  │  │  invoices                                                  │  │  │
│  │  │  ├─ id, organization_id, customer_id, total, status        │  │  │
│  │  │                                                             │  │  │
│  │  │  invoice_items                                             │  │  │
│  │  │  ├─ id, invoice_id, product_id, quantity, price            │  │  │
│  │  │                                                             │  │  │
│  │  │  custom_fields                                             │  │  │
│  │  │  ├─ id, organization_id, entity_type, field_key            │  │  │
│  │  │                                                             │  │  │
│  │  │  custom_field_values                                       │  │  │
│  │  │  ├─ id, custom_field_id, entity_id, value                  │  │  │
│  │  │                                                             │  │  │
│  │  │  workflows                                                 │  │  │
│  │  │  ├─ id, organization_id, entity_type, definition           │  │  │
│  │  │                                                             │  │  │
│  │  │  workflow_instances                                        │  │  │
│  │  │  ├─ id, workflow_id, entity_id, current_state              │  │  │
│  │  │                                                             │  │  │
│  │  │  policies                                                  │  │  │
│  │  │  ├─ id, organization_id, resource, action, conditions      │  │  │
│  │  │                                                             │  │  │
│  │  │  audit_logs                                                │  │  │
│  │  │  ├─ id, organization_id, user_id, action, resource         │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  │  Features:                                                          │  │
│  │  • Row-level security (RLS) for tenant isolation                   │  │
│  │  • Partitioning by organization_id for performance                 │  │
│  │  • JSONB fields for flexible schema                               │  │
│  │  • Full-text search with Arabic support                           │  │
│  │  • Automated backups every 6 hours                                │  │
│  │  • Point-in-time recovery (PITR)                                  │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                         REDIS (Cache & Queue)                        │  │
│  │                                                                    │  │
│  │  Cache Layers:                                                     │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ L1: In-Memory (Application Level)                           │   │  │
│  │  │ • User sessions                                             │   │  │
│  │  │ • Permission cache                                          │   │  │
│  │  │ • Policy cache                                              │   │  │
│  │  │ • Product catalog                                           │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ L2: Redis Cache                                             │   │  │
│  │  │ • Organization settings                                     │   │  │
│  │  │ • Custom field definitions                                  │   │  │
│  │  │ • Workflow definitions                                      │   │  │
│  │  │ • Terminology translations                                  │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Queue System (BullMQ):                                            │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ • Email queue: notifications, reports                       │   │  │
│  │  │ • SMS queue: alerts, OTP                                     │   │  │
│  │  │ • Sync queue: offline data synchronization                  │   │  │
│  │  │ • Report queue: analytics generation                         │   │  │
│  │  │ • Webhook queue: external integrations                       │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Data Structures:                                                  │  │
│  │  • Strings: session data, flags                                   │  │
│  │  • Hashes: user profiles, organization settings                   │  │
│  │  • Lists: job queues, recent activities                           │  │
│  │  • Sets: user permissions, role memberships                       │  │
│  │  • Sorted Sets: leaderboards, analytics                           │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                    FILE STORAGE (MinIO/S3)                          │  │
│  │                                                                    │  │
│  │  Buckets:                                                           │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ bucket: organization-assets                                 │   │  │
│  │  │ • Organization logos                                        │   │  │
│  │  │ • Custom templates (receipts, invoices)                     │   │  │
│  │  │ • Custom branding assets                                    │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ bucket: user-uploads                                        │   │  │
│  │  │ • Product images                                            │   │  │
│  │  │ • Customer documents                                        │   │  │
│  │  │ • Prescription images                                       │   │  │
│  │  │ • Attachments                                               │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ bucket: reports-exports                                     │   │  │
│  │  │ • Generated reports (PDF, Excel)                            │   │  │
│  │  │ • Data exports                                              │   │  │
│  │  │ • Backup files                                              │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Security:                                                          │  │
│  │  • Server-side encryption (AES-256)                               │  │
│  │  • Access controlled by organization_id                          │  │
│  │  • Signed URLs for secure access                                  │  │
│  │  • Lifecycle policies (auto-delete old files)                     │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                   ELASTICSEARCH (Search & Analytics)                │  │
│  │                                                                    │  │
│  │  Indices:                                                           │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ index: products-{organization_id}                           │   │  │
│  │  │ • Full-text search across product names & descriptions     │   │  │
│  │  │ • Arabic text analysis (stemming, synonyms)                │   │  │
│  │  │ • SKU search, barcode lookup                               │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ index: customers-{organization_id}                         │   │  │
│  │  │ • Customer search (name, phone, email)                     │   │  │
│  │  │ • Fuzzy matching for Arabic names                          │   │  │
│  │  │ • Credit status filtering                                  │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ index: audit-logs-{organization_id}                        │   │  │
│  │  │ • Security event search                                    │   │  │
│  │  │ • Compliance reporting                                     │   │  │
│  │  │ • User activity analytics                                  │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Features:                                                          │  │
│  │  • Arabic text analysis                                           │  │
│  │  • Fuzzy search (handles typos)                                   │  │
│  │  • Autocomplete suggestions                                       │  │
│  │  • Aggregations for analytics                                     │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                   TIMESCALEDB (Time-Series Data)                    │  │
│  │                                                                    │  │
│  │  Hypertables:                                                       │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ table: sales_metrics                                        │   │  │
│  │  │ • Time-based aggregations (hourly, daily, monthly)          │   │  │
│  │  │ • Revenue tracking                                          │   │  │
│  │  │ • Product performance                                       │   │  │
│  │  │ • Customer analytics                                        │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ table: inventory_movements                                  │   │  │
│  │  │ • Stock level tracking over time                            │   │  │
│  │  │ • Movement history                                          │   │  │
│  │  │ • Expiry date monitoring                                    │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ table: system_metrics                                       │   │  │
│  │  │ • API response times                                        │   │  │
│  │  │ • Error rates                                               │   │  │
│  │  │ • Resource utilization                                      │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Features:                                                          │  │
│  │  • Automatic data compression after 30 days                      │  │
│  │  • Continuous aggregates for fast queries                         │  │
│  │  • Retention policies (keep 2 years, aggregate older)            │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Offline-First Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                      OFFLINE-FIRST SYNC ARCHITECTURE                        │
│                                                                             │
│  CLIENT SIDE                                                        SERVER   │
│                                                                          SIDE  │
│                                                                             │
│  ┌─────────────────────────┐          Sync Protocol          ┌─────────────┐ │
│  │   Flutter App           │ ◄──────────────────────────────► │    API      │ │
│  │                         │     (HTTPS/WebSocket)            │  Gateway    │ │
│  │  ┌─────────────────┐   │                                   └─────────────┘ │
│  │  │ Local Database  │   │                                           │       │
│  │  │   (SQLite)      │   │                                           │       │
│  │  │                 │   │                                   ┌─────────────┐ │
│  │  │ • Full copy of  │   │                                   │   Sync      │ │
│  │  │   business data │   │                                   │  Service    │ │
│  │  │ • Last 30 days  │   │                                   └─────────────┘ │
│  │  │   of activity   │   │                                           │       │
│  │  │ • Metadata &    │   │                                           ▼       │
│  │  │   sync status   │   │                                   ┌─────────────┐ │
│  │  └─────────────────┘   │                                   │ PostgreSQL  │ │
│  │                         │                                   │ (Master DB) │ │
│  │  ┌─────────────────┐   │                                   └─────────────┘ │
│  │  │ Sync Queue      │   │                                           │       │
│  │  │ (Change Log)    │   │                                           │       │
│  │  │                 │   │                                           ▼       │
│  │  │ • Pending       │   │                                   ┌─────────────┐ │
│  │  │   changes       │   │                                   │ Conflict    │ │
│  │  │ • Operations    │   │                                   │ Resolution  │ │
│  │  │ • Timestamps    │   │                                   │   Service   │ │
│  │  │ • Version info  │   │                                   └─────────────┘ │
│  │  └─────────────────┘   │                                           │       │
│  │                         │                                           ▼       │
│  │  ┌─────────────────┐   │                                   ┌─────────────┐ │
│  │  │ Conflict        │   │                                   │ Operation   │ │
│  │  │ Detector        │   │                                   │   Log       │ │
│  │  │                 │   │                                   └─────────────┘ │
│  │  │ • Compare       │   │                                           │       │
│  │  │   versions      │   │                                           ▼       │
│  │  │ • Detect        │   │                                   ┌─────────────┐ │
│  │  │   conflicts     │   │                                   │   Audit     │ │
│  │  │ • Merge logic   │   │                                   │    Log      │ │
│  │  └─────────────────┘   │                                   └─────────────┘ │
│  │                         │                                           │       │
│  │  ┌─────────────────┐   │                                           │       │
│  │  │ Background      │   │                                           │       │
│  │  │ Sync Service    │   │                                           │       │
│  │  │                 │   │                                           │       │
│  │  │ • Auto-sync     │   │                                           │       │
│  │  │   when online   │   │                                           │       │
│  │  │ • Manual sync   │   │                                           │       │
│  │  │   trigger       │   │                                           │       │
│  │  │ • Retry logic   │   │                                           │       │
│  │  └─────────────────┘   │                                           │       │
│  └─────────────────────────┘                                           │       │
│                                                                          │       │
│                                                                          ▼       │
│  SYNC FLOW:                                                              │       │
│                                                                           │       │
│  1. User creates/modifies data                                           │       │
│     │                                                                     │       │
│     ▼                                                                     │       │
│  2. Write to local SQLite DB                                             │       │
│     │                                                                     │       │
│     ▼                                                                     │       │
│  3. Add operation to sync queue                                          │       │
│     │                                                                     │       │
│     ▼                                                                     │       │
│  4. When online, send batched operations to server                       │       │
│     │                                                                     │       │
│     ▼                                                                     │       │
│  5. Server validates and applies to master DB                            │       │
│     │                                                                     │       │
│     ▼                                                                     │       │
│  6. Server sends updates to all clients                                  │       │
│     │                                                                     │       │
│     ▼                                                                     │       │
│  7. Client updates local DB                                              │       │
│     │                                                                     │       │
│     ▼                                                                     │       │
│  8. Mark operations as synced                                            │       │
│                                                                           │       │
│  CONFLICT RESOLUTION:                                                    │       │
│                                                                           │       │
│  • Last-Write-Wins (default)                                             │       │
│  • Field-level merging                                                   │       │
│  • User intervention for critical conflicts                              │       │
│  • Version vector clocks for causality                                   │       │
│                                                                           │       │
│  OFFLINE CAPABILITIES:                                                   │       │
│                                                                           │       │
│  ✓ Create sales/invoices                                                │       │
│  ✓ Process payments                                                     │       │
│  ✓ Add customers                                                        │       │
│  ✓ Update inventory                                                     │       │
│  ✓ Generate reports                                                     │       │
│  ✓ View analytics                                                       │       │
│  ✓ Print receipts                                                       │       │
│                                                                           │       │
│  SYNC STATUS INDICATORS:                                                 │       │
│                                                                           │       │
│  • Green: Fully synced                                                  │       │
│  • Yellow: Pending sync (has local changes)                             │       │
│  • Red: Sync error (requires manual intervention)                       │       │
│  • Gray: Offline mode                                                   │       │
│                                                                           │       │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Multi-Tenant Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        MULTI-TENANT ARCHITECTURE                            │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                        TENANT ISOLATION                              │  │
│  │                                                                    │  │
│  │  Organization A (Retail)     │  Organization B (Pharmacy)            │  │
│  │  ┌────────────────────────┐  │  ┌────────────────────────┐          │  │
│  │  │ Users: 25              │  │  │ Users: 15              │          │  │
│  │  │ Branches: 3            │  │  │ Branches: 2            │          │  │
│  │  │ Data: Completely       │  │  │ Data: Completely       │          │  │
│  │  │ Isolated               │  │  │ Isolated               │          │  │
│  │  └────────────────────────┘  │  └────────────────────────┘          │  │
│  │                              │                                      │  │
│  │  Organization C (Warehouse)  │  Organization D (Restaurant)         │  │
│  │  ┌────────────────────────┐  │  ┌────────────────────────┐          │  │
│  │  │ Users: 40              │  │  │ Users: 20              │          │  │
│  │  │ Branches: 5            │  │  │ Branches: 1            │          │  │
│  │  │ Data: Completely       │  │  │ Data: Completely       │          │  │
│  │  │ Isolated               │  │  │ Isolated               │          │  │
│  │  └────────────────────────┘  │  └────────────────────────┘          │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ISOLATION STRATEGIES:                                                      │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │ 1. DATABASE-LEVEL ISOLATION (Recommended for large tenants)         │  │
│  │                                                                    │  │
│  │  postgres-a/  postgres-b/  postgres-c/  postgres-d/                │  │
│  │  org_a_db   org_b_db    org_c_db   org_d_db                        │  │
│  │                                                                    │  │
│  │  Advantages:                                                        │  │
│  │  • Complete data isolation                                         │  │
│  │  • Different backup/restore per tenant                             │  │
│  │  • Performance isolation                                           │  │
│  │  • Easier compliance (GDPR, etc.)                                  │  │
│  │                                                                    │  │
│  │  Disadvantages:                                                    │  │
│  │  • More complex management                                         │  │
│  │  • Higher resource overhead                                        │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │ 2. SCHEMA-LEVEL ISOLATION (Default for OmniCore)                    │  │
│  │                                                                    │  │
│  │  postgres (single instance)                                        │  │
│  │  │                                                                   │  │
│  │  ├── org_a_schema                                                  │  │
│  │  │    ├── users, products, invoices, ...                          │  │
│  │  │                                                                   │  │
│  │  ├── org_b_schema                                                  │  │
│  │  │    ├── users, products, invoices, ...                          │  │
│  │  │                                                                   │  │
│  │  ├── org_c_schema                                                  │  │
│  │  │    ├── users, products, invoices, ...                          │  │
│  │  │                                                                   │  │
│  │  └── org_d_schema                                                  │  │
│  │     ├── users, products, invoices, ...                            │  │
│  │                                                                    │  │
│  │  Advantages:                                                       │  │
│  │  • Resource efficient                                              │  │
│  │  • Easier to manage                                                │  │
│  │  • Shared infrastructure                                           │  │
│  │                                                                    │  │
│  │  Disadvantages:                                                    │  │
│  │  • Shared resource pool                                            │  │
│  │  • Complex backup/restore                                          │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │ 3. ROW-LEVEL SECURITY (For small tenants)                           │  │
│  │                                                                    │  │
│  │  postgres (single schema)                                          │  │
│  │  │                                                                   │  │
│  │  ├── users                                                         │  │
│  │  │    ├── row 1: organization_id = 'org_a'                        │  │
│  │  │    ├── row 2: organization_id = 'org_a'                        │  │
│  │  │    ├── row 3: organization_id = 'org_b'                        │  │
│  │  │    └── row 4: organization_id = 'org_c'                        │  │
│  │  │                                                                   │  │
│  │  ├── products                                                      │  │
│  │  │    ├── row 1: organization_id = 'org_a'                        │  │
│  │  │    ├── row 2: organization_id = 'org_a'                        │  │
│  │  │    ├── row 3: organization_id = 'org_b'                        │  │
│  │  │    └── row 4: organization_id = 'org_c'                        │  │
│  │  │                                                                   │  │
│  │  RLS Policy: WHERE organization_id = current_user.org_id           │  │
│  │                                                                    │  │
│  │  Advantages:                                                       │  │
│  │  • Most resource efficient                                         │  │
│  │  • Easy to scale (add tenants)                                     │  │
│  │  • Shared resources                                                │  │
│  │                                                                    │  │
│  │  Disadvantages:                                                    │  │
│  │  • Potential for data leakage                                      │  │
│  │  • Shared resource contention                                      │  │
│  │  • Complex performance tuning                                      │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  OMNICORE STRATEGY:                                                        │  │
│                                                                             │
│  • Small/Medium Tenants (< 100 users): Row-Level Security                 │  │
│  • Large Tenants (> 100 users): Schema-Level Isolation                    │  │
│  • Enterprise Tenants (> 1000 users): Database-Level Isolation            │  │
│  • Automatic migration as tenants grow                                   │  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Client Application Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                      FLUTTER APPLICATION ARCHITECTURE                       │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                           FLUTTER LAYERS                              │  │
│  │                                                                    │  │
│  │  ┌──────────────────────────────────────────────────────────────┐  │  │
│  │  │  PRESENTATION LAYER (UI)                                     │  │  │
│  │  │                                                              │  │  │
│  │  │  • Screens (Pages)                                           │  │  │
│  │  │  • Widgets                                                   │  │  │
│  │  │  • Forms                                                     │  │  │
│  │  │  • Navigation                                                │  │  │
│  │  │  • Localization (Arabic RTL)                                 │  │  │
│  │  └──────────────────────────────────────────────────────────────┘  │  │
│  │                              │                                       │  │
│  │                              ▼                                       │  │
│  │  ┌──────────────────────────────────────────────────────────────┐  │  │
│  │  │  STATE MANAGEMENT (Riverpod)                                 │  │  │
│  │  │                                                              │  │  │
│  │  │  • State Providers                                           │  │  │
│  │  │  • Future Providers                                          │  │  │
│  │  │  • Stream Providers                                          │  │  │
│  │  │  • State Notifier                                            │  │  │
│  │  │  • Change Notifier                                           │  │  │
│  │  └──────────────────────────────────────────────────────────────┘  │  │
│  │                              │                                       │  │
│  │                              ▼                                       │  │
│  │  ┌──────────────────────────────────────────────────────────────┐  │  │
│  │  │  BUSINESS LOGIC LAYER                                        │  │  │
│  │  │                                                              │  │  │
│  │  │  • Use Cases                                                 │  │  │
│  │  │  • Repositories                                              │  │  │
│  │  │  • Validators                                                │  │  │
│  │  │  • Formatters                                                │  │  │
│  │  └──────────────────────────────────────────────────────────────┘  │  │
│  │                              │                                       │  │
│  │                              ▼                                       │  │
│  │  ┌──────────────────────────────────────────────────────────────┐  │  │
│  │  │  DATA LAYER                                                  │  │  │
│  │  │                                                              │  │  │
│  │  │  • Remote Data Source (API)                                  │  │  │
│  │  │  • Local Data Source (SQLite)                                │  │  │
│  │  │  • Cache Manager                                             │  │  │
│  │  │  • Sync Manager                                              │  │  │
│  │  └──────────────────────────────────────────────────────────────┘  │  │
│  │                              │                                       │  │
│  │                              ▼                                       │  │
│  │  ┌──────────────────────────────────────────────────────────────┐  │  │
│  │  │  PLATFORM LAYER                                              │  │  │
│  │  │                                                              │  │  │
│  │  │  • Device APIs                                               │  │  │
│  │  │  • Permissions                                               │  │  │
│  │  │  • Hardware (Camera, Printer, etc.)                          │  │  │
│  │  └──────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  FEATURE MODULE STRUCTURE:                                                  │
│                                                                             │
│  lib/                                                                      │
│  ├── core/                          # Shared core                         │
│  │   ├── constants/                  # App constants                      │
│  │   ├── error/                      # Error handling                     │
│  │   ├── network/                    # Network layer                      │
│  │   ├── storage/                    # Local storage                      │
│  │   ├── sync/                       # Sync engine                        │
│  │   ├── utils/                      # Utilities                          │
│  │   └── theme/                      # Design system                      │
│  │                                                                    │  │
│  ├── features/                       # Feature modules                    │
│  │   ├── authentication/                                                     │
│  │   │   ├── data/                   # Data layer                         │
│  │   │   ├── domain/                 # Business logic                     │
│  │   │   └── presentation/           # UI layer                           │
│  │   │                                                                    │  │
│  │   ├── sales/                                                             │
│  │   │   ├── data/                                                         │
│  │   │   ├── domain/                                                     │
│  │   │   └── presentation/                                                 │
│  │   │                                                                    │  │
│  │   ├── inventory/                                                        │
│  │   │   ├── data/                                                         │
│  │   │   ├── domain/                                                     │
│  │   │   └── presentation/                                                 │
│  │   │                                                                    │  │
│  │   ├── customers/                                                        │
│  │   │   ├── data/                                                         │
│  │   │   ├── domain/                                                     │
│  │   │   └── presentation/                                                 │
│  │   │                                                                    │  │
│  │   └── [other features...]                                              │
│  │                                                                    │  │
│  └── main.dart                         # App entry point                   │
│                                                                             │
│  OFFLINE-FIRST ARCHITECTURE:                                                │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  LOCAL DATABASE (SQLite)                                              │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ Tables:                                                      │   │  │
│  │  │ • organizations                                             │   │  │
│  │  │ • users                                                     │   │  │
│  │  │ • products (last 30 days of activity)                       │   │  │
│  │  │ • customers                                                 │   │  │
│  │  │ • invoices (last 90 days)                                   │   │  │
│  │  │ • invoice_items                                             │   │  │
│  │  │ • inventory_movements                                       │   │  │
│  │  │ • sync_queue (pending changes)                              │   │  │
│  │  │ • sync_metadata (sync status)                               │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Features:                                                           │  │
│  │  • Full-text search (FTS5)                                         │  │
│  │  • Arabic collation                                                │  │
│  │  • Encrypted storage                                               │  │
│  │  • WAL mode for better concurrency                                 │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  SYNC ENGINE                                                         │  │
│  │                                                                    │  │
│  │  Sync Service (Background):                                         │  │
│  │  • Periodically checks for connectivity                            │  │
│  │  • Uploads pending changes when online                             │  │
│  │  • Downloads updates from server                                   │  │
│  │  • Resolves conflicts                                              │  │
│  │  • Retries on failure                                              │  │
│  │                                                                    │  │
│  │  Sync Triggers:                                                     │  │
│  │  • Manual (user-initiated)                                         │  │
│  │  • Periodic (every 5 minutes when app active)                      │  │
│  │  • On connectivity change                                          │  │
│  │  • On app resume                                                   │  │
│  │  • On data modification                                            │  │
│  │                                                                    │  │
│  │  Sync Status:                                                       │  │
│  │  • Synced (green)                                                  │  │
│  │  • Pending (yellow)                                                │  │
│  │  • Error (red)                                                     │  │
│  │  • Offline (gray)                                                  │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ARABIC RTL SUPPORT:                                                        │  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  RTL Configuration                                                  │  │
│  │                                                                    │  │
│  │  • Direction: RTL by default                                       │  │
│  │  • Text alignment: right-to-left                                   │  │
│  │  • Icons: mirrored automatically                                   │  │
│  │  • Navigation: right-to-left                                       │  │
│  │  • Scroll: right-to-left                                           │  │
│  │                                                                    │  │
│  │  Arabic Typography:                                                 │  │
│  │  • Font: Cairo, Tajawal (Google Fonts)                            │  │
│  │  • Sizes: 16px minimum (accessibility)                            │  │
│  │  • Line height: 1.6 for readability                               │  │
│  │  • Letter spacing: optimized for Arabic                           │  │
│  │                                                                    │  │
│  │  Localization:                                                      │  │
│  │  • ARB files for translations                                      │  │
│  │  • Pluralization rules for Arabic                                  │  │
│  │  • Date formatting (Hijri optional)                               │  │
│  │  • Number formatting (Arabic-Indic digits)                        │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Infrastructure Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        INFRASTRUCTURE ARCHITECTURE                          │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                         DEPLOYMENT ARCHITECTURE                       │  │
│  │                                                                    │  │
│  │  ┌──────────────────────┐                                            │  │
│  │  │    Load Balancer     │                                            │  │
│  │  │    (AWS ALB/NGINX)   │                                            │  │
│  │  └──────────┬───────────┘                                            │  │
│  │             │                                                        │  │
│  │  ┌──────────┴───────────┐                                            │  │
│  │  │                      │                                            │  │
│  │  ▼                      ▼                                            │  │
│  │  ┌─────────┐      ┌─────────┐                                        │  │
│  │  │Web Tier │      │Web Tier │                                        │  │
│  │  │Node 1   │      │Node 2   │                                        │  │
│  │  │         │      │         │                                        │  │
│  │  │• Nginx  │      │• Nginx  │                                        │  │
│  │  │• API    │      │• API    │                                        │  │
│  │  │• Static │      │• Static │                                        │  │
│  │  └─────────┘      └─────────┘                                        │  │
│  │       │                │                                             │  │
│  │       └────────┬───────┘                                             │  │
│  │                │                                                     │  │
│  │  ┌─────────────┴─────────────┐                                      │  │
│  │  │                            │                                      │  │
│  │  ▼                            ▼                                      │  │
│  │  ┌─────────┐            ┌─────────┐                                  │  │
│  │  │ App     │            │ App     │                                  │  │
│  │  │Server 1 │            │Server 2 │                                  │  │
│  │  │         │            │         │                                  │  │
│  │  │• NestJS │            │• NestJS │                                  │  │
│  │  │• Micros │            │• Micros │                                  │  │
│  │  │  ervices│            │  ervices│                                  │  │
│  │  └─────────┘            └─────────┘                                  │  │
│  │       │                       │                                      │  │
│  │       └───────────┬───────────┘                                      │  │
│  │                   │                                                  │  │
│  │  ┌────────────────┴────────────────┐                                 │  │
│  │  │                                 │                                 │  │
│  │  ▼                                 ▼                                 │  │
│  │  ┌─────────┐                  ┌─────────┐                            │  │
│  │  │Database │                  │  Cache  │                            │  │
│  │  │ Cluster │                  │ Cluster │                            │  │
│  │  │         │                  │         │                            │  │
│  │  │• Primary│                  │• Redis  │                            │  │
│  │  │• Replica│                  │• Cluster│                            │  │
│  │  │• Backup │                  │• Queue  │                            │  │
│  │  └─────────┘                  └─────────┘                            │  │
│  │                                                                    │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                        CONTAINER ORCHESTRATION                        │  │
│  │                                                                    │  │
│  │  Kubernetes Cluster:                                                 │  │
│  │                                                                    │  │
│  │  ┌──────────────────────────────────────────────────────────────┐  │  │
│  │  │  CONTROL PLANE                                               │  │  │
│  │  │  • API Server                                                │  │  │
│  │  │  • etcd (cluster state)                                      │  │  │
│  │  │  • Controller Manager                                        │  │  │
│  │  │  • Scheduler                                                 │  │  │
│  │  └──────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  │  ┌──────────────────────────────────────────────────────────────┐  │  │
│  │  │  WORKER NODES                                               │  │  │
│  │  │                                                            │  │  │
│  │  │  Node 1: API Services                                       │  │  │
│  │  │  ┌──────────────────────────────────────────────────────┐   │  │  │
│  │  │  │ Pods:                                                   │   │  │  │
│  │  │  │ • auth-service                                          │   │  │  │
│  │  │  │ • user-service                                          │   │  │  │
│  │  │  │ • org-service                                           │   │  │  │
│  │  │  │ • nginx-ingress                                        │   │  │  │
│  │  │  └──────────────────────────────────────────────────────┘   │  │  │
│  │  │                                                            │  │  │
│  │  │  Node 2: Business Services                                 │  │  │
│  │  │  ┌──────────────────────────────────────────────────────┐   │  │  │
│  │  │  │ Pods:                                                   │   │  │  │
│  │  │  │ • sales-service                                         │   │  │  │
│  │  │  │ • inventory-service                                     │   │  │  │
│  │  │  │ • customer-service                                      │   │  │  │
│  │  │  │ • supplier-service                                      │   │  │  │
│  │  │  └──────────────────────────────────────────────────────┘   │  │  │
│  │  │                                                            │  │  │
│  │  │  Node 3: Supporting Services                               │  │  │
│  │  │  ┌──────────────────────────────────────────────────────┐   │  │  │
│  │  │  │ Pods:                                                   │   │  │  │
│  │  │  │ • workflow-service                                      │   │  │  │
│  │  │  │ • report-service                                        │   │  │  │
│  │  │  │ • sync-service                                          │   │  │  │
│  │  │  │ • notification-service                                  │   │  │  │
│  │  │  └──────────────────────────────────────────────────────┘   │  │  │
│  │  └──────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  │  Resources:                                                          │  │
│  │  • CPU: 8 cores per node                                             │  │
│  │  • Memory: 32GB per node                                             │  │
│  │  • Storage: 500GB SSD per node                                       │  │
│  │  • Auto-scaling: 3-10 nodes based on load                           │  │
│  │                                                                    │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                        MONITORING & OBSERVABILITY                     │  │
│  │                                                                    │  │
│  │  Metrics (Prometheus + Grafana):                                     │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ • API response times                                        │   │  │
│  │  │ • Error rates                                               │   │  │
│  │  │ • Request throughput                                        │   │  │
│  │  │ • Database performance                                      │   │  │
│  │  │ • Cache hit/miss rates                                      │   │  │
│  │  │ • Sync success rates                                        │   │  │
│  │  │ • Resource utilization (CPU, Memory, Disk)                  │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Logging (ELK Stack):                                                │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ • Application logs                                          │   │  │
│  │  │ • Access logs                                               │   │  │
│  │  │ • Error logs                                                │   │  │
│  │  │ • Audit logs                                                │   │  │
│  │  │ • Searchable via Kibana                                     │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Tracing (Jaeger):                                                   │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ • Request tracing across services                           │   │  │
│  │  │ • Performance bottleneck identification                     │   │  │
│  │  │ • Distributed transaction visibility                        │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Alerting:                                                           │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │ • High error rate                                           │   │  │
│  │  │ • Slow response times                                       │   │  │
│  │  │ • High resource utilization                                 │   │  │
│  │  │ • Database connectivity issues                              │   │  │
│  │  │ • Sync failures                                             │   │  │
│  │  │ • Security alerts                                           │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  Channels:                                                           │  │
│  │  • Email                                                            │  │
│  │  • Slack                                                            │  │
│  │  • PagerDuty (critical)                                             │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                          BACKUP & RECOVERY                            │  │
│  │                                                                    │  │
│  │  Database Backups:                                                   │  │
│  │  • Automated daily full backups                                     │  │
│  │  • Hourly incremental backups                                       │  │
│  │  • Point-in-time recovery (PITR)                                    │  │
│  │  • Retention: 30 days daily, 12 months monthly                     │  │
│  │                                                                    │  │
│  │  File Storage Backups:                                               │  │
│  │  • Versioned backups                                                │  │
│  │  • Cross-region replication                                         │  │
│  │  • Lifecycle policies (archive after 90 days)                       │  │
│  │                                                                    │  │
│  │  Disaster Recovery:                                                  │  │
│  │  • RTO: 4 hours                                                     │  │
│  │  • RPO: 1 hour                                                      │  │
│  │  • Automated failover                                               │  │
│  │  • Multi-region deployment (planned)                                │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Security Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          SECURITY ARCHITECTURE                              │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  AUTHENTICATION & AUTHORIZATION                                       │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │  Authentication Methods:                                     │   │  │
│  │  │                                                            │   │  │
│  │  │  1. Email/Password                                           │   │  │
│  │  │  2. Phone/OTP                                               │   │  │
│  │  │  3. Google OAuth                                            │   │  │
│  │  │  4. Microsoft OAuth                                         │   │  │
│  │  │  5. Biometric (mobile)                                      │   │  │
│  │  │                                                            │   │  │
│  │  │  Token Management:                                          │   │  │
│  │  │  • JWT tokens (access: 15min, refresh: 7 days)             │   │  │
│  │  │  • Refresh token rotation                                   │   │  │
│  │  │  • Token blacklisting on logout                             │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │  Authorization:                                             │   │  │
│  │  │                                                            │   │  │
│  │  │  • RBAC (Role-Based Access Control)                         │   │  │
│  │  │  • Policy Engine (context-aware)                            │   │  │
│  │  │  • Row-Level Security (database)                            │   │  │
│  │  │  • API Rate Limiting                                        │   │  │
│  │  │  • Feature Flags                                            │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  DATA ENCRYPTION                                                     │  │
│  │                                                                    │  │
│  │  At Rest:                                                            │  │
│  │  • Database: AES-256 encryption                                     │  │
│  │  • File Storage: Server-side encryption                            │  │
│  │  • Backups: Encrypted before storage                               │  │
│  │  • Local Storage: SQLite encrypted                                 │  │
│  │                                                                    │  │
│  │  In Transit:                                                        │  │
│  │  • All API communication: HTTPS/TLS 1.3                           │  │
│  │  • Database connections: SSL/TLS                                   │  │
│  │  • Internal service mesh: mTLS                                     │  │
│  │                                                                    │  │
│  │  Application Level:                                                 │  │
│  │  • Sensitive fields: Field-level encryption                        │  │
│  │  • PII data: Encrypted at application layer                        │  │
│  │  • Passwords: bcrypt hashing (cost: 12)                           │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  SECURITY MONITORING                                                 │  │
│  │                                                                    │  │
│  │  Audit Logging:                                                     │  │
│  │  • All user actions logged                                         │  │
│  │  • Authentication events                                           │  │
│  │  • Authorization failures                                          │  │
│  │  • Data modifications                                              │  │
│  │  • Admin actions                                                   │  │
│  │                                                                    │  │
│  │  Security Alerts:                                                   │  │
│  │  • Multiple failed login attempts                                  │  │
│  │  • Login from new device/location                                  │  │
│  │  • Unusual access patterns                                         │  │
│  │  • Privilege escalation attempts                                   │  │
│  │  • Suspicious API activity                                         │  │
│  │                                                                    │  │
│  │  Compliance:                                                        │  │
│  │  • GDPR compliance                                                 │  │
│  │  • Iraqi data protection (planned)                                 │  │
│  │  • HIPAA (for healthcare customers)                                │  │
│  │  • SOC 2 Type II                                                   │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  API SECURITY                                                        │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │  Gateway Security:                                           │   │  │
│  │  │                                                            │   │  │
│  │  │  • Rate limiting (per user, per IP)                         │   │  │
│  │  │  • DDoS protection                                          │   │  │
│  │  │  • IP whitelisting/blacklisting                             │   │  │
│  │  │  • Request validation                                       │   │  │
│  │  │  • SQL injection prevention                                 │   │  │
│  │  │  • XSS protection                                           │   │  │
│  │  │  • CSRF protection                                          │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐   │  │
│  │  │  API Security Headers:                                      │   │  │
│  │  │                                                            │   │  │
│  │  │  • Content-Security-Policy                                  │   │  │
│  │  │  • X-Content-Type-Options                                   │   │  │
│  │  │  • X-Frame-Options                                          │   │  │
│  │  │  • Strict-Transport-Security                                │   │  │
│  │  │  • X-XSS-Protection                                         │   │  │
│  │  └─────────────────────────────────────────────────────────────┘   │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │  VULNERABILITY MANAGEMENT                                            │  │
│  │                                                                    │  │
│  │  Scanning:                                                           │  │
│  │  • Automated dependency scanning (weekly)                          │  │
│  │  • Container image scanning (on build)                             │  │
│  │  • SAST (Static Application Security Testing)                     │  │
│  │  • DAST (Dynamic Application Security Testing)                    │  │
│  │                                                                    │  │
│  │  Penetration Testing:                                                │  │
│  │  • Annual third-party penetration testing                          │  │
│  │  • Quarterly internal security audits                              │  │
│  │                                                                    │  │
│  │  Security Updates:                                                   │  │
│  │  • Automatic security patch deployment                             │  │
│  │  • Emergency security releases                                     │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Data Flow Diagrams

### 1. User Authentication Flow
```
User → Flutter App
  │
  ▼
Login Request
  │
  ▼
Auth Service
  │
  ▼
Validate Credentials (bcrypt)
  │
  ▼
Generate JWT (access + refresh)
  │
  ▼
Store in Secure Storage
  │
  ▼
Return to User ✓
```

### 2. Invoice Creation Flow
```
User (Cashier) Creates Invoice
  │
  ▼
Flutter App: Validate Input
  │
  ▼
Write to Local SQLite
  │
  ▼
Add to Sync Queue
  │
  ▼
Background Sync Service
  │
  ▼
Send to API Gateway
  │
  ▼
Auth Service: Validate Token
  │
  ▼
Sales Service: Validate & Save
  │
  ▼
Policy Engine: Check Permissions
  │
  ▼
PostgreSQL: Insert Invoice
  │
  ▼
Workflow Engine: Process Transitions
  │
  ▼
Notification Service: Send Alerts
  │
  ▼
Sync Response to Client
  │
  ▼
Mark as Synced ✓
```

### 3. Offline Sync Flow
```
App Detected Online
  │
  ▼
Read Pending Changes from Queue
  │
  ▼
Batch Operations (max 100)
  │
  ▼
POST /api/sync/push
  │
  ▼
Server Validates & Applies
  │
  ▼
Update Master DB
  │
  ▼
GET /api/sync/pull?since=...
  │
  ▼
Server Returns Delta Changes
  │
  ▼
Client Merges Changes
  │
  ▼
Update Local SQLite
  │
  ▼
Resolve Conflicts (if any)
  │
  ▼
Mark Operations as Synced ✓
```

---

## Technology Stack Summary

### Backend
- **Runtime**: Node.js 20 LTS
- **Framework**: NestJS (TypeScript)
- **Database**: PostgreSQL 16
- **Cache**: Redis 7
- **Queue**: BullMQ
- **Search**: Elasticsearch 8
- **Time-Series**: TimescaleDB
- **File Storage**: MinIO (S3-compatible)

### Frontend
- **Framework**: Flutter 3.x
- **State Management**: Riverpod
- **HTTP Client**: Dio
- **Local DB**: SQLite (sqflite)
- **Navigation**: GoRouter
- **UI Framework**: Material 3

### Infrastructure
- **Containerization**: Docker
- **Orchestration**: Kubernetes
- **CI/CD**: GitHub Actions
- **Monitoring**: Prometheus + Grafana
- **Logging**: ELK Stack
- **Tracing**: Jaeger
- **API Gateway**: Kong/Nginx

### Security
- **Authentication**: JWT (access + refresh)
- **Authorization**: RBAC + Policy Engine
- **Encryption**: AES-256 (at rest), TLS 1.3 (in transit)
- **Hashing**: bcrypt (cost: 12)
- **Secrets**: HashiCorp Vault

---

## Conclusion

OmniCore's architecture provides:

1. **Scalability**: Microservices, horizontal scaling, caching
2. **Reliability**: Multi-tier architecture, backups, monitoring
3. **Security**: End-to-end encryption, RBAC, audit logging
4. **Offline-First**: SQLite local DB, sync engine, conflict resolution
5. **Multi-Tenancy**: Organization isolation, schema-level separation
6. **Observability**: Metrics, logging, tracing, alerting
7. **Maintainability**: Modular design, clear separation of concerns

The architecture is designed to support thousands of Iraqi businesses while maintaining performance, security, and reliability.

**Next Steps**: Proceed to Deliverable #8 - Database Design & Prisma Schema
