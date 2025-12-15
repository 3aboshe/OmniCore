# OmniCore MENA - Database Design & Prisma Schema

## Executive Summary

OmniCore's database is designed for multi-tenant, high-scale operation across Iraq. Using PostgreSQL as the primary database with Prisma ORM, the schema supports 8 business types, extensive customization, offline-first architecture, and strict data isolation per organization.

---

## Design Principles

### 1. Multi-Tenancy
- **Strategy**: Row-Level Security (RLS) for small/medium tenants
- **Isolation**: Each organization has complete data isolation
- **Scalability**: Support for 10,000+ organizations

### 2. Flexibility
- **Custom Fields**: JSONB fields for extensible schema
- **Workflows**: Configurable business processes
- **Policies**: Dynamic permission system
- **Terminology**: Multi-language support

### 3. Performance
- **Indexing**: Strategic indexes on all foreign keys and query paths
- **Partitioning**: Time-based partitioning for audit logs
- **Caching**: Redis for frequently accessed data
- **Full-Text Search**: PostgreSQL FTS with Arabic support

### 4. Offline-First
- **Sync Metadata**: Track changes for offline synchronization
- **Version Control**: Conflict resolution with version numbers
- **Operation Queue**: Store pending changes

### 5. Audit & Compliance
- **Comprehensive Logging**: All actions logged in AuditLog
- **Data Lineage**: Track changes over time
- **GDPR Compliance**: Data retention and deletion policies

---

## Schema Overview

### Core Entities (Multi-Tenant)
```
Organization (Top-level tenant)
├── Branch (Multi-location support)
├── User (Employee/Staff)
├── Role (RBAC)
├── Policy (Context-aware permissions)
└── Customization Engine
    ├── CustomField
    ├── CustomFieldValue
    ├── Workflow
    ├── WorkflowInstance
    └── TerminologyTranslation
```

### Business Entities
```
Products & Inventory
├── Category (Hierarchical)
├── Product
└── StockMovement

Sales & Customers
├── Customer
├── Invoice
├── InvoiceItem
└── Payment

Purchasing
├── Supplier
├── PurchaseOrder
└── PurchaseOrderItem
```

### System Entities
```
Operations
├── AuditLog
├── Notification
├── FileUpload
├── SyncOperation
└── SyncMetadata

Analytics
├── SalesMetric (TimescaleDB)
└── InventoryMetric (TimescaleDB)

Extensions
├── Extension
└── ExtensionConfig
```

---

## Detailed Schema Breakdown

### 1. Organization & Branch Management

#### Organization
```sql
CREATE TABLE organizations (
  id UUID PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  businessType VARCHAR(50) NOT NULL, -- retail, wholesale, restaurant, etc.
  country VARCHAR(2) DEFAULT 'IQ',
  currency VARCHAR(3) DEFAULT 'IQD',
  timezone VARCHAR(50) DEFAULT 'Asia/Baghdad',
  settings JSONB, -- Customizable settings per org
  subscriptionPlan VARCHAR(50) DEFAULT 'basic',
  subscriptionStatus VARCHAR(20) DEFAULT 'active',
  createdAt TIMESTAMP DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_organizations_business_type ON organizations(businessType);
CREATE INDEX idx_organizations_subscription_status ON organizations(subscriptionStatus);
```

**Design Decisions:**
- `businessType` enables business-specific features
- `settings` JSONB allows configuration without schema changes
- `subscriptionPlan` enables tiered feature access
- Iraqi defaults: currency IQD, timezone Asia/Baghdad

#### Branch
```sql
CREATE TABLE branches (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  code VARCHAR(20) NOT NULL, -- Short code for UI
  address TEXT,
  location JSONB, -- Coordinates, full address
  UNIQUE(organizationId, code)
);
```

**Design Decisions:**
- `code` for short identifiers (e.g., "BGH-001")
- `location` JSONB for flexible address storage
- Cascade delete ensures data consistency

### 2. User Management & RBAC

#### User
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  branchId UUID REFERENCES branches(id) ON DELETE SET NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(50),
  firstName VARCHAR(100) NOT NULL,
  lastName VARCHAR(100) NOT NULL,
  passwordHash VARCHAR(255) NOT NULL,
  language VARCHAR(5) DEFAULT 'ar', -- ar, en
  role VARCHAR(50) NOT NULL, -- Admin, Manager, Employee, etc.
  isActive BOOLEAN DEFAULT true,
  lastLoginAt TIMESTAMP,
  passwordChangedAt TIMESTAMP DEFAULT NOW(),
  createdAt TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_users_organization ON users(organizationId);
CREATE INDEX idx_users_branch ON users(branchId);
```

**Security Features:**
- `passwordChangedAt` for password rotation policies
- `lastLoginAt` for security monitoring
- `isActive` for account suspension

#### Role & Policy
```sql
CREATE TABLE roles (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  description TEXT,
  permissions JSONB NOT NULL, -- Array of permission objects
  isSystem BOOLEAN DEFAULT false
);

CREATE TABLE policies (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  resource VARCHAR(50) NOT NULL, -- invoice, product, etc.
  action VARCHAR(50) NOT NULL, -- create, read, update, delete
  effect VARCHAR(10) NOT NULL, -- allow, deny
  priority INTEGER DEFAULT 0,
  conditions JSONB, -- Policy conditions
  enabled BOOLEAN DEFAULT true
);

CREATE INDEX idx_policies_resource_action ON policies(resource, action);
```

**Policy Engine:**
- JSONB `permissions` allows flexible permission definitions
- `conditions` JSONB enables context-aware policies
- `priority` determines evaluation order

### 3. Customization Engine

#### Custom Fields
```sql
CREATE TABLE custom_fields (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  entityType VARCHAR(50) NOT NULL, -- product, customer, invoice
  fieldKey VARCHAR(100) NOT NULL, -- unique key for field
  fieldType VARCHAR(50) NOT NULL, -- text, number, date, select
  label JSONB NOT NULL, -- { "ar": "الاسم", "en": "Name" }
  helpText JSONB,
  isRequired BOOLEAN DEFAULT false,
  isUnique BOOLEAN DEFAULT false,
  isReadOnly BOOLEAN DEFAULT false,
  defaultValue JSONB,
  validationRules JSONB,
  uiConfig JSONB, -- UI customization
  order INTEGER DEFAULT 0,
  UNIQUE(organizationId, entityType, fieldKey)
);
```

**Flexibility Features:**
- `entityType` allows custom fields on any entity
- JSONB `label` supports multi-language
- `fieldType` supports various data types
- JSONB `validationRules` for custom validation
- JSONB `uiConfig` for UI customization

#### Custom Field Values
```sql
CREATE TABLE custom_field_values (
  id UUID PRIMARY KEY,
  customFieldId UUID REFERENCES custom_fields(id) ON DELETE CASCADE,
  entityId UUID NOT NULL, -- Generic reference to entity
  value JSONB, -- Store any type of value
  UNIQUE(customFieldId, entityId)
);
```

**Design Pattern:**
- Generic `entityId` allows custom fields on any entity
- JSONB `value` stores any data type
- Unique constraint prevents duplicate values

#### Workflow Engine
```sql
CREATE TABLE workflows (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  entityType VARCHAR(50) NOT NULL, -- invoice, purchase_order
  name VARCHAR(100) NOT NULL,
  version INTEGER DEFAULT 1,
  definition JSONB NOT NULL, -- States, transitions, conditions
  initialState VARCHAR(100) NOT NULL,
  isActive BOOLEAN DEFAULT true
);

CREATE TABLE workflow_instances (
  id UUID PRIMARY KEY,
  workflowId UUID REFERENCES workflows(id) ON DELETE CASCADE,
  entityId UUID NOT NULL, -- Entity going through workflow
  currentState VARCHAR(100) NOT NULL,
  history JSONB NOT NULL, -- Array of state changes
  metadata JSONB
);
```

**Workflow Features:**
- `definition` JSONB allows complex workflow definitions
- `version` enables workflow versioning
- `history` JSONB tracks all state transitions
- Generic `entityId` supports workflows on any entity

### 4. Product & Inventory

#### Category (Hierarchical)
```sql
CREATE TABLE categories (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  parentId UUID REFERENCES categories(id) ON DELETE SET NULL,
  isActive BOOLEAN DEFAULT true
);

CREATE INDEX idx_categories_parent ON categories(parentId);
```

**Hierarchy Support:**
- Self-referencing `parentId` creates tree structure
- `isActive` allows soft deletion

#### Product
```sql
CREATE TABLE products (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  sku VARCHAR(100) NOT NULL,
  barcode VARCHAR(255),
  name VARCHAR(255) NOT NULL,
  description TEXT,
  categoryId UUID REFERENCES categories(id) ON DELETE SET NULL,
  unit VARCHAR(50) DEFAULT 'piece',
  purchasePrice DECIMAL(18, 4),
  salePrice DECIMAL(18, 4) NOT NULL,
  minStockLevel INTEGER DEFAULT 0,
  reorderPoint INTEGER DEFAULT 0,
  trackInventory BOOLEAN DEFAULT true,
  isActive BOOLEAN DEFAULT true,
  imageUrl TEXT,
  metadata JSONB -- Business-specific data
);

-- Constraints
ALTER TABLE products ADD CONSTRAINT unique_org_sku UNIQUE (organizationId, sku);
ALTER TABLE products ADD CONSTRAINT unique_org_barcode UNIQUE (organizationId, barcode);

-- Full-text search
CREATE INDEX idx_products_search ON products USING GIN(to_tsvector('arabic', name || ' ' || COALESCE(description, '')));
```

**Features:**
- `sku` unique per organization
- `barcode` for scanning
- `minStockLevel` and `reorderPoint` for inventory alerts
- `metadata` JSONB for business-specific data
- Full-text search with Arabic support

#### Stock Movement
```sql
CREATE TABLE stock_movements (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  branchId UUID REFERENCES branches(id) ON DELETE CASCADE,
  productId UUID REFERENCES products(id) ON DELETE CASCADE,
  type VARCHAR(20) NOT NULL, -- in, out, adjustment, transfer
  quantity INTEGER NOT NULL,
  referenceType VARCHAR(50), -- invoice, purchase_order, adjustment
  referenceId UUID,
  notes TEXT,
  createdAt TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_stock_movements_product ON stock_movements(productId);
CREATE INDEX idx_stock_movements_type ON stock_movements(type);
CREATE INDEX idx_stock_movements_created ON stock_movements(createdAt);
```

**Inventory Tracking:**
- `type` differentiates movement types
- `referenceType` and `referenceId` link to source document
- `branchId` tracks location-specific stock

### 5. Sales & Invoicing

#### Customer
```sql
CREATE TABLE customers (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  customerNumber VARCHAR(50),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  phone VARCHAR(50),
  address TEXT,
  city VARCHAR(100),
  taxNumber VARCHAR(100),
  creditLimit DECIMAL(18, 4),
  paymentTerms INTEGER, -- Days
  customerType VARCHAR(20) DEFAULT 'regular', -- regular, vip, wholesale
  isActive BOOLEAN DEFAULT true,
  notes TEXT
);

ALTER TABLE customers ADD CONSTRAINT unique_org_customer_number UNIQUE (organizationId, customerNumber);

CREATE INDEX idx_customers_search ON customers USING GIN(to_tsvector('arabic', name || ' ' || COALESCE(email, '') || ' ' || COALESCE(phone, '')));
```

**Credit Management:**
- `creditLimit` for wholesale customers
- `paymentTerms` for payment due dates
- `customerType` for differentiated service

#### Invoice
```sql
CREATE TABLE invoices (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  branchId UUID REFERENCES branches(id) ON DELETE CASCADE,
  invoiceNumber VARCHAR(100) NOT NULL,
  customerId UUID REFERENCES customers(id) ON DELETE RESTRICT,
  status VARCHAR(20) DEFAULT 'draft', -- draft, pending, approved, paid, cancelled
  issueDate TIMESTAMP DEFAULT NOW(),
  dueDate TIMESTAMP,
  subtotal DECIMAL(18, 4) NOT NULL,
  taxAmount DECIMAL(18, 4),
  discountAmount DECIMAL(18, 4),
  totalAmount DECIMAL(18, 4) NOT NULL,
  paidAmount DECIMAL(18, 4) DEFAULT 0,
  currency VARCHAR(3) DEFAULT 'IQD',
  exchangeRate DECIMAL(10, 4),
  paymentMethod VARCHAR(50),
  notes TEXT,
  createdById UUID REFERENCES users(id) ON DELETE RESTRICT,
  updatedById UUID REFERENCES users(id) ON DELETE SET NULL
);

ALTER TABLE invoices ADD CONSTRAINT unique_org_invoice_number UNIQUE (organizationId, invoiceNumber);

CREATE INDEX idx_invoices_customer ON invoices(customerId);
CREATE INDEX idx_invoices_status ON invoices(status);
CREATE INDEX idx_invoices_issue_date ON invoices(issueDate);
```

**Invoice Workflow:**
- `status` for workflow states
- `createdById` and `updatedById` for audit
- Calculated fields: subtotal, tax, discount, total

#### Invoice Item
```sql
CREATE TABLE invoice_items (
  id UUID PRIMARY KEY,
  invoiceId UUID REFERENCES invoices(id) ON DELETE CASCADE,
  productId UUID REFERENCES products(id) ON DELETE RESTRICT,
  description VARCHAR(500) NOT NULL,
  quantity DECIMAL(18, 4) NOT NULL,
  unitPrice DECIMAL(18, 4) NOT NULL,
  discountPercent DECIMAL(5, 2),
  taxPercent DECIMAL(5, 2),
  lineTotal DECIMAL(18, 4) NOT NULL
);

CREATE INDEX idx_invoice_items_invoice ON invoice_items(invoiceId);
CREATE INDEX idx_invoice_items_product ON invoice_items(productId);
```

**Line Items:**
- Denormalized `description` for historical accuracy
- Calculated `lineTotal` for performance

### 6. Customization Examples

#### Pharmacy Custom Fields
```sql
-- Example: Adding drug interaction code to products
INSERT INTO custom_fields (
  organizationId,
  entityType,
  fieldKey,
  fieldType,
  label,
  isRequired
) VALUES (
  'org-123',
  'product',
  'drug_interaction_code',
  'text',
  '{"ar": "رمز التداخل الدوائي", "en": "Drug Interaction Code"}',
  true
);

-- Store the value
INSERT INTO custom_field_values (
  customFieldId,
  entityId,
  value
) VALUES (
  'field-456',
  'product-789',
  '"DIC001"'
);
```

#### Restaurant Custom Fields
```sql
-- Example: Adding allergens to products
INSERT INTO custom_fields (
  organizationId,
  entityType,
  fieldKey,
  fieldType,
  label,
  uiConfig
) VALUES (
  'org-456',
  'product',
  'allergens',
  'multi_select',
  '{"ar": "مسببات الحساسية", "en": "Allergens"}',
  '{
    "options": [
      {"value": "nuts", "label": {"ar": "مكسرات", "en": "Nuts"}},
      {"value": "dairy", "label": {"ar": "ألبان", "en": "Dairy"}},
      {"value": "gluten", "label": {"ar": "غلوتين", "en": "Gluten"}}
    ]
  }'
);
```

#### Invoice Workflow
```sql
-- Example: Approval workflow for invoices
INSERT INTO workflows (
  organizationId,
  entityType,
  name,
  definition,
  initialState
) VALUES (
  'org-789',
  'invoice',
  'Invoice Approval',
  '{
    "states": [
      {"id": "draft", "label": {"ar": "مسودة", "en": "Draft"}},
      {"id": "pending", "label": {"ar": "في الانتظار", "en": "Pending"}},
      {"id": "approved", "label": {"ar": "موافق عليه", "en": "Approved"}},
      {"id": "paid", "label": {"ar": "مدفوع", "en": "Paid"}}
    ],
    "transitions": [
      {"from": "draft", "to": "pending", "name": "submit"},
      {"from": "pending", "to": "approved", "name": "approve"},
      {"from": "approved", "to": "paid", "name": "mark_paid"}
    ]
  }',
  'draft'
);
```

### 7. Offline Sync Support

#### Sync Operation
```sql
CREATE TABLE sync_operations (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  userId UUID REFERENCES users(id) ON DELETE SET NULL,
  entityType VARCHAR(50) NOT NULL,
  entityId UUID NOT NULL,
  operation VARCHAR(10) NOT NULL, -- create, update, delete
  data JSONB NOT NULL, -- Operation payload
  version INTEGER NOT NULL, -- For conflict resolution
  status VARCHAR(20) DEFAULT 'pending', -- pending, synced, failed
  retryCount INTEGER DEFAULT 0,
  lastError TEXT,
  createdAt TIMESTAMP DEFAULT NOW(),
  syncedAt TIMESTAMP
);

CREATE INDEX idx_sync_operations_status ON sync_operations(status);
CREATE INDEX idx_sync_operations_entity ON sync_operations(entityType, entityId);
```

**Sync Strategy:**
- Store all local changes before syncing
- `version` for conflict resolution
- `retryCount` for failed operations
- `status` tracks sync state

#### Sync Metadata
```sql
CREATE TABLE sync_metadata (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  entityType VARCHAR(50) NOT NULL,
  entityId UUID NOT NULL,
  version INTEGER NOT NULL,
  lastModified TIMESTAMP NOT NULL,
  lastModifiedBy UUID REFERENCES users(id) ON DELETE SET NULL,
  UNIQUE(organizationId, entityType, entityId)
);
```

**Version Control:**
- Track latest version of each entity
- Enables conflict detection
- Supports merge operations

### 8. Audit & Compliance

#### Audit Log
```sql
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  userId UUID REFERENCES users(id) ON DELETE SET NULL,
  action VARCHAR(50) NOT NULL, -- create, update, delete, login
  entity VARCHAR(50),
  entityId UUID,
  changes JSONB, -- Before/after values
  ipAddress INET,
  userAgent TEXT,
  timestamp TIMESTAMP DEFAULT NOW()
);

-- Partition by month for performance
CREATE TABLE audit_logs_2025_01 PARTITION OF audit_logs
FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE INDEX idx_audit_logs_org ON audit_logs(organizationId);
CREATE INDEX idx_audit_logs_timestamp ON audit_logs(timestamp);
```

**Audit Features:**
- `changes` JSONB captures before/after state
- Time-based partitioning for performance
- `ipAddress` and `userAgent` for security

### 9. Analytics & Reporting

#### Sales Metrics (TimescaleDB)
```sql
-- Requires TimescaleDB extension
CREATE TABLE sales_metrics (
  id UUID PRIMARY KEY,
  organizationId UUID REFERENCES organizations(id) ON DELETE CASCADE,
  branchId UUID REFERENCES branches(id) ON DELETE CASCADE,
  timestamp TIMESTAMPTZ NOT NULL,
  metricType VARCHAR(50) NOT NULL, -- daily_sales, hourly_sales
  value DECIMAL(18, 4) NOT NULL,
  dimensions JSONB
);

-- Convert to hypertable
SELECT create_hypertable('sales_metrics', 'timestamp');

-- Continuous aggregate for daily sales
CREATE MATERIALIZED VIEW daily_sales
WITH (timescaledb.continuous) AS
SELECT
  organizationId,
  branchId,
  DATE_TRUNC('day', timestamp) AS day,
  SUM(value) AS total_sales
FROM sales_metrics
WHERE metricType = 'daily_sales'
GROUP BY organizationId, branchId, day;
```

**Time-Series Features:**
- Hypertable for automatic partitioning
- Continuous aggregates for fast queries
- `dimensions` JSONB for flexible metrics

---

## Indexing Strategy

### Primary Indexes
```sql
-- All foreign keys indexed
CREATE INDEX idx_users_organization ON users(organizationId);
CREATE INDEX idx_products_organization ON products(organizationId);
CREATE INDEX idx_invoices_organization ON invoices(organizationId);
-- ... all foreign keys
```

### Query-Specific Indexes
```sql
-- Invoice lookup by number
CREATE UNIQUE INDEX idx_invoices_org_number ON invoices(organizationId, invoiceNumber);

-- Product search
CREATE INDEX idx_products_sku ON products(organizationId, sku);
CREATE INDEX idx_products_barcode ON products(organizationId, barcode);

-- Customer search
CREATE INDEX idx_customers_phone ON customers(organizationId, phone);

-- Status-based queries
CREATE INDEX idx_invoices_status ON invoices(status);
CREATE INDEX idx_invoices_issue_date ON invoices(issueDate);
```

### Full-Text Search
```sql
-- Arabic and English full-text search
CREATE INDEX idx_products_search ON products
USING GIN(to_tsvector('arabic', name || ' ' || COALESCE(description, '')));

CREATE INDEX idx_customers_search ON customers
USING GIN(to_tsvector('arabic', name || ' ' || COALESCE(email, '') || ' ' || COALESCE(phone, '')));
```

### Composite Indexes
```sql
-- Multi-column indexes for common queries
CREATE INDEX idx_invoices_org_status_date
ON invoices(organizationId, status, issueDate);

CREATE INDEX idx_stock_movements_org_product_date
ON stock_movements(organizationId, productId, createdAt);
```

---

## Partitioning Strategy

### Time-Based Partitioning
```sql
-- Audit logs partitioned monthly
CREATE TABLE audit_logs_2025_01 PARTITION OF audit_logs
FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE TABLE audit_logs_2025_02 PARTITION OF audit_logs
FOR VALUES FROM ('2025-02-01') TO ('2025-03-01');

-- Automatic partition creation
CREATE OR REPLACE FUNCTION create_monthly_partition()
RETURNS void AS $$
DECLARE
  start_date date;
  end_date date;
  partition_name text;
BEGIN
  start_date := date_trunc('month', CURRENT_DATE + INTERVAL '1 month');
  end_date := start_date + INTERVAL '1 month';
  partition_name := 'audit_logs_' || to_char(start_date, 'YYYY_MM');

  EXECUTE format('CREATE TABLE IF NOT EXISTS %I PARTITION OF audit_logs
                   FOR VALUES FROM (%L) TO (%L)',
                  partition_name, start_date, end_date);
END;
$$ LANGUAGE plpgsql;

-- Schedule monthly
SELECT cron.schedule('create-audit-partition', '0 0 1 * *', 'SELECT create_monthly_partition();');
```

### Organization-Based Partitioning
```sql
-- For very large tenants (>10,000 users), consider schema partitioning
CREATE TABLE org_a_invoices PARTITION OF invoices
FOR VALUES IN ('org-a-uuid');

CREATE TABLE org_b_invoices PARTITION OF invoices
FOR VALUES IN ('org-b-uuid');
```

---

## Performance Optimization

### Query Optimization
```sql
-- Use covering indexes for frequent queries
CREATE INDEX idx_invoices_customer_status
ON invoices(customerId, status)
INCLUDE (totalAmount, issueDate);

-- Partial indexes for filtered queries
CREATE INDEX idx_active_products
ON products(organizationId, categoryId)
WHERE isActive = true;
```

### Materialized Views
```sql
-- Pre-calculated dashboard metrics
CREATE MATERIALIZED VIEW dashboard_metrics AS
SELECT
  o.id as organization_id,
  COUNT(DISTINCT i.id) as total_invoices,
  SUM(i.totalAmount) as total_revenue,
  COUNT(DISTINCT c.id) as total_customers,
  COUNT(DISTINCT p.id) as total_products
FROM organizations o
LEFT JOIN invoices i ON o.id = i.organizationId
LEFT JOIN customers c ON o.id = c.organizationId
LEFT JOIN products p ON o.id = p.organizationId
GROUP BY o.id;

-- Refresh hourly
CREATE UNIQUE INDEX ON dashboard_metrics (organization_id);
```

### Connection Pooling
```sql
-- pgBouncer configuration
-- /etc/pgbouncer/pgbouncer.ini
[databases]
omnicore = host=localhost port=5432 dbname=omnicore

[pgbouncer]
pool_mode = transaction
max_client_conn = 1000
default_pool_size = 100
```

---

## Data Retention & Archival

### Retention Policies
```sql
-- Audit logs: Keep 2 years, archive after
CREATE OR REPLACE FUNCTION archive_old_audit_logs()
RETURNS void AS $$
BEGIN
  -- Move logs older than 2 years to archive table
  INSERT INTO audit_logs_archive
  SELECT * FROM audit_logs
  WHERE timestamp < NOW() - INTERVAL '2 years';

  -- Delete from main table
  DELETE FROM audit_logs
  WHERE timestamp < NOW() - INTERVAL '2 years';
END;
$$ LANGUAGE plpgsql;

-- Schedule archival
SELECT cron.schedule('archive-audit-logs', '0 0 1 * *', 'SELECT archive_old_audit_logs();');
```

### Archival Tables
```sql
-- Archive table for old audit logs
CREATE TABLE audit_logs_archive (
  LIKE audit_logs INCLUDING ALL
);

-- Partitioned by year
CREATE TABLE audit_logs_archive_2023 PARTITION OF audit_logs_archive
FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');
```

---

## Backup & Recovery

### Backup Strategy
```sql
-- Automated daily backups
pg_dump omnicore \
  --verbose \
  --clean \
  --no-owner \
  --no-privileges \
  --file=omnicore_$(date +%Y%m%d).sql

-- Continuous archiving for PITR
archive_mode = on
archive_command = 'rsync %p /backup/archive/%f'
wal_level = replica
max_wal_senders = 3
```

### Point-in-Time Recovery
```bash
# Restore to specific point in time
pg_basebackup -D /backup/base -Ft -z -P

# Restore WAL files
# ... apply WAL files up to target time ...

# Restore database
pg_ctl stop -D /var/lib/postgresql/data
rm -rf /var/lib/postgresql/data/*
tar -xzf /backup/base.tar.gz -C /var/lib/postgresql/data/
pg_ctl start -D /var/lib/postgresql/data
```

---

## Migration Strategy

### Prisma Migrations
```bash
# Create migration
npx prisma migrate dev --name add-workflow-engine

# Deploy migrations to production
npx prisma migrate deploy

# Generate client
npx prisma generate
```

### Migration Files
```
prisma/
  migrations/
    20250101000000_init/
      migration.sql
    20250102000000_add_custom_fields/
      migration.sql
    20250103000000_add_workflows/
      migration.sql
```

### Data Migration
```sql
-- Migrate data from old system
INSERT INTO products (id, organizationId, sku, name, salePrice)
SELECT
  gen_random_uuid(),
  org.id,
  old.sku,
  old.name,
  old.price
FROM legacy_products old
JOIN organizations org ON org.name = old.org_name;
```

---

## Security Considerations

### Row-Level Security (RLS)
```sql
-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;

-- Policy: Users can only see their organization data
CREATE POLICY users_org_isolation ON users
  USING (organization_id = current_setting('app.current_org_id')::uuid);

CREATE POLICY products_org_isolation ON products
  USING (organization_id = current_setting('app.current_org_id')::uuid);
```

### Application-Level Security
```typescript
// Set organization context
await prisma.$executeRaw`
  SELECT set_config('app.current_org_id', ${organizationId}, true)
`;

// All queries automatically filtered by RLS
const users = await prisma.user.findMany();
// Returns only users from current organization
```

### Data Encryption
```sql
-- Encrypt sensitive fields
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Encrypt before storing
INSERT INTO customers (id, name, taxNumber)
VALUES (
  gen_random_uuid(),
  'Customer Name',
  encrypt('12345', 'encryption_key', 'aes')
);

-- Decrypt when reading
SELECT id, name, decrypt(taxNumber, 'encryption_key', 'aes') as taxNumber
FROM customers;
```

---

## Monitoring & Maintenance

### Health Checks
```sql
-- Database size
SELECT
  pg_size_pretty(pg_database_size('omnicore')) as db_size;

-- Table sizes
SELECT
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Index usage
SELECT
  schemaname,
  tablename,
  indexname,
  idx_scan,
  idx_tup_read,
  idx_tup_fetch
FROM pg_stat_user_indexes
ORDER BY idx_scan DESC;
```

### Maintenance Tasks
```sql
-- Weekly VACUUM and ANALYZE
VACUUM ANALYZE;

-- Reindex fragmented indexes
REINDEX INDEX CONCURRENTLY idx_invoices_org_number;

-- Update table statistics
ANALYZE;
```

### Automated Maintenance
```sql
-- Schedule maintenance
SELECT cron.schedule('weekly-maintenance', '0 2 * * 0', $$
  VACUUM ANALYZE;
  REINDEX DATABASE omnicore;
$$);
```

---

## Conclusion

OmniCore's database design provides:

1. **Multi-Tenant Isolation**: Complete data separation per organization
2. **Flexibility**: JSONB fields for extensibility without migrations
3. **Performance**: Strategic indexing and partitioning
4. **Offline-First**: Sync metadata and operation queues
5. **Audit Trail**: Comprehensive logging for compliance
6. **Scalability**: Partitioning and materialized views
7. **Security**: RLS and encryption
8. **Maintainability**: Automated backups and maintenance

The schema supports all 8 Iraqi business types through customization, while maintaining performance and data integrity.

**Next Steps**: Proceed to Deliverable #9 - Backend Module Structure
