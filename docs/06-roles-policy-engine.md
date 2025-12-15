# OmniCore MENA - Roles & Policy Engine Design

## Executive Summary

OmniCore implements a sophisticated role-based access control (RBAC) system combined with a powerful policy engine that evaluates contextual conditions. This design goes beyond simple role permissions to include time-based, location-based, state-based, and custom business rules. The system supports multi-tenancy, multi-location, and industry-specific permission models.

---

## System Overview

### Permission Model Layers

```
┌─────────────────────────────────────────────────────────────┐
│                    User Layer                               │
│  User A (ID, Name, Email, Role, Branch, Permissions)        │
├─────────────────────────────────────────────────────────────┤
│                   Role Layer                                │
│  Role → Permissions (Owner, Admin, Manager, Employee)       │
├─────────────────────────────────────────────────────────────┤
│                  Policy Layer                               │
│  Context-Aware Rules (Time, Location, State, Field Value)   │
├─────────────────────────────────────────────────────────────┤
│               Resource Layer                                │
│  Entities (Invoice, Product, Customer, etc.)                │
├─────────────────────────────────────────────────────────────┤
│                Action Layer                                 │
│  CRUD Operations (Create, Read, Update, Delete)             │
└─────────────────────────────────────────────────────────────┘
```

---

## 1. Core Role Definitions

### 1.1 System-Level Roles

#### Super Admin
- **Purpose**: System administration, not tied to specific organization
- **Permissions**:
  - Create/delete organizations
  - System-wide configuration
  - View all organization data
  - Manage system extensions
  - Access system logs and metrics

#### Organization Owner
- **Purpose**: Primary owner of an organization
- **Permissions**:
  - Full control within organization
  - Add/remove branches
  - Add/remove users
  - Configure organization settings
  - Delete organization data
  - Billing and subscription management

### 1.2 Organization-Level Roles

#### Administrator
- **Purpose**: Day-to-day organization management
- **Permissions**:
  - Full operational control
  - User and role management
  - System configuration
  - All CRUD operations on all entities
  - Financial operations (subject to policies)
  - Reporting and analytics
  - No billing/subscription access

#### Manager
- **Purpose**: Branch or department management
- **Permissions**:
  - Manage branch operations
  - View all branch data
  - Approve transactions (based on limits)
  - Staff scheduling
  - Inventory management
  - Customer management
  - Limited financial permissions (based on policies)

#### Accountant
- **Purpose**: Financial operations and reporting
- **Permissions**:
  - View all financial data
  - Create invoices
  - Process payments
  - Financial reporting
  - Tax compliance
  - No inventory modification
  - Limited customer data access

#### Salesperson
- **Purpose**: Customer-facing sales operations
- **Permissions**:
  - Create and update invoices/sales
  - Manage customer information
  - View own sales history
  - Process payments
  - Limited inventory view (no cost prices)
  - Create sales reports

#### Cashier
- **Purpose**: Point-of-sale operations
- **Permissions**:
  - Process sales transactions
  - Accept payments
  - View product catalog
  - Limited customer access (basic info)
  - No pricing modifications
  - No financial reporting

#### Inventory Clerk
- **Purpose**: Inventory management and tracking
- **Permissions**:
  - Manage inventory levels
  - Process purchase orders
  - Track stock movements
  - View supplier information
  - No financial operations
  - Limited customer access

#### Warehouse Worker
- **Purpose**: Physical warehouse operations
- **Permissions**:
  - View inventory locations
  - Update stock levels
  - Process receipts
  - Fulfill orders
  - No financial data access
  - Limited customer information

#### Customer Service
- **Purpose**: Customer support and CRM
- **Permissions**:
  - View customer database
  - Update customer information
  - View order history
  - Process returns/exchanges
  - No financial operations
  - Limited inventory access

#### Doctor/Medical Staff (Clinics)
- **Purpose**: Medical operations
- **Permissions**:
  - Access patient records
  - Create prescriptions
  - Schedule appointments
  - View medical inventory
  - Limited financial access
  - HIPAA-compliant data access

#### Pharmacist (Pharmacies)
- **Purpose**: Pharmacy operations
- **Permissions**:
  - Process prescriptions
  - View drug database
  - Manage pharmacy inventory
  - Patient counseling records
  - Controlled substance logs
  - Limited financial operations

#### Chef/Kitchen Staff (Restaurants)
- **Purpose**: Kitchen operations
- **Permissions**:
  - View menu items
  - Update order status
  - View ingredient inventory
  - Recipe management
  - No customer data access
  - Limited financial data

---

## 2. Role Matrix by Business Type

### 2.1 Retail Shop Roles

| Role | Sales | Inventory | Customers | Suppliers | Reports | Approvals |
|------|-------|-----------|-----------|-----------|---------|-----------|
| **Owner** | All | All | All | All | All | All |
| **Manager** | All | All | All | All | Financial | High-value |
| **Cashier** | Create/Update | View | Create | None | None | None |
| **Inventory Clerk** | View | All | View | Create | Inventory | Purchase orders |

### 2.2 Wholesale Distribution Roles

| Role | Orders | Inventory | Credit | Delivery | Suppliers | Reports |
|------|--------|-----------|--------|----------|-----------|---------|
| **Owner** | All | All | All | All | All | All |
| **Sales Manager** | All | All | Approve | Schedule | All | Sales/Credit |
| **Salesperson** | Create/Update | View | View | Schedule own | View | Own sales |
| **Warehouse Manager** | View | All | None | Coordinate | View | Inventory |
| **Delivery Driver** | View | View | None | Update status | None | None |
| **Credit Controller** | View | View | All | None | View | Credit aging |

### 2.3 Restaurant Roles

| Role | Orders | Menu | Kitchen | Staff | Customers | Reports |
|------|--------|------|---------|-------|-----------|---------|
| **Owner** | All | All | All | All | All | All |
| **Manager** | All | Update | View | Schedule | All | All |
| **Cashier** | Create | View | View | None | Create | None |
| **Waiter** | Create | View | View | None | Create | None |
| **Chef** | View | Update | All | None | None | Kitchen |
| **Kitchen Staff** | View | View | Update | None | None | None |

### 2.4 Pharmacy Roles

| Role | Prescriptions | Drugs | Patients | Suppliers | Reports | Compliance |
|------|---------------|-------|----------|-----------|---------|------------|
| **Owner** | All | All | All | All | All | All |
| **Pharmacist** | All | All | View | View | All | All |
| **Pharmacy Tech** | Process | View | View | View | None | Limited |
| **Cashier** | View | View | Create | None | None | None |
| **Inventory Manager** | View | All | None | All | Inventory | Controlled substances |

### 2.5 Warehouse Roles

| Role | Receiving | Picking | Inventory | Clients | Billing | Reports |
|------|-----------|---------|-----------|---------|---------|---------|
| **Owner** | All | All | All | All | All | All |
| **Warehouse Manager** | All | All | All | View | Create | All |
| **Supervisor** | Approve | Assign | Update | View | View | Operations |
| **Picker** | View | Create | View | None | None | None |
| **Receiver** | Create | View | Update | None | None | Receiving |
| **Client Service** | View | View | View | All | View | Client-specific |

### 2.6 Clinic Roles

| Role | Patients | Appointments | Prescriptions | Billing | Inventory | Reports |
|------|----------|--------------|---------------|---------|-----------|---------|
| **Owner** | All | All | All | All | All | All |
| **Doctor** | All | Create | All | View | View | Medical |
| **Nurse** | View/Update | Schedule | Create | None | View | None |
| **Admin** | Create | All | View | Create | View | Financial |
| **Billing** | View | View | View | All | None | Financial |
| **Receptionist** | Create | All | View | Create | None | None |

---

## 3. Dynamic Permission System

### Permission Definition
```typescript
interface Permission {
  id: string;
  name: string;
  resource: string;                 // 'invoice', 'product', etc.
  action: string;                   // 'create', 'read', 'update', 'delete'
  scope: PermissionScope;
  conditions?: PermissionCondition[];
}

enum PermissionScope {
  ALL = 'all',                      // All entities
  OWN = 'own',                      // Created by user
  BRANCH = 'branch',                // User's branch only
  DEPARTMENT = 'department',        // User's department
  CUSTOM = 'custom'                 // Custom condition
}

interface PermissionCondition {
  type: 'field' | 'role' | 'time' | 'amount' | 'state';
  field?: string;
  operator: string;
  value: any;
}
```

### Example Permissions
```typescript
// Permission to approve invoices up to 100,000 IQD
{
  id: 'invoice.approve.limited',
  name: 'Approve Invoices Under 100K',
  resource: 'invoice',
  action: 'approve',
  scope: PermissionScope.BRANCH,
  conditions: [
    {
      type: 'amount',
      operator: 'less_than_or_equal',
      value: 100000
    }
  ]
}

// Permission to view own sales only
{
  id: 'sales.read.own',
  name: 'View Own Sales',
  resource: 'sale',
  action: 'read',
  scope: PermissionScope.OWN
}

// Permission to manage inventory in user's branch
{
  id: 'inventory.manage.branch',
  name: 'Manage Branch Inventory',
  resource: 'inventory',
  action: 'update',
  scope: PermissionScope.BRANCH
}
```

---

## 4. Policy Engine Deep Dive

### Policy Evaluation Flow
```
┌─────────────────────────────────────────────────────────┐
│              Permission Request                          │
│  User: Ahmad, Role: Manager, Action: Approve Invoice    │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              Check Base Permissions                      │
│        Does role have permission? YES/NO                │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│             Evaluate Policies                            │
│  1. Time-based policies (business hours?)               │
│  2. Location policies (correct branch?)                 │
│  3. Amount policies (within approval limit?)            │
│  4. State policies (correct document state?)            │
│  5. Field policies (custom business rules)              │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│            Final Decision                                │
│           ALLOW or DENY                                  │
└─────────────────────────────────────────────────────────┘
```

### Policy Implementation
```typescript
interface Policy {
  id: string;
  name: string;
  description: string;
  priority: number;                 // Higher = evaluated first
  effect: 'allow' | 'deny';
  enabled: boolean;

  // Who this applies to
  subjects: {
    roles?: string[];
    users?: string[];
    groups?: string[];
  };

  // What this applies to
  resources: {
    types?: string[];               // Entity types
    ids?: string[];                 // Specific entity IDs
    conditions?: ResourceCondition[];
  };

  // Actions this applies to
  actions: string[];

  // Conditions that must be met
  conditions: PolicyCondition[];

  // Additional context
  context?: {
    timeZone?: string;
    branchIds?: string[];
  };
}

interface PolicyCondition {
  type: 'always' | 'time' | 'location' | 'state' | 'field' | 'role' | 'amount' | 'custom';
  operator: 'equals' | 'not_equals' | 'in' | 'not_in' | 'greater_than' | 'less_than' | 'between' | 'contains';
  value: any;
  field?: string;                   // For field-based conditions
  customFunction?: string;          // For complex business logic
}
```

### Business-Specific Policies

#### Retail: Cash Handling Policy
```typescript
{
  name: 'Cash Drawer Limit',
  description: 'Cashiers cannot handle transactions over 500,000 IQD',
  priority: 10,
  effect: 'deny',
  subjects: {
    roles: ['cashier']
  },
  resources: {
    types: ['sale', 'payment']
  },
  actions: ['create', 'update'],
  conditions: [
    {
      type: 'amount',
      operator: 'greater_than',
      value: 500000
    }
  ]
}
```

#### Wholesale: Credit Approval Policy
```typescript
{
  name: 'Credit Limit Approval',
  description: 'Salesperson cannot approve credit over 1M without manager',
  priority: 15,
  effect: 'allow',
  subjects: {
    roles: ['salesperson', 'manager']
  },
  resources: {
    types: ['invoice']
  },
  actions: ['approve'],
  conditions: [
    {
      type: 'field',
      field: 'payment_type',
      operator: 'equals',
      value: 'credit'
    },
    {
      type: 'amount',
      operator: 'greater_than',
      value: 1000000
    },
    {
      type: 'role',
      operator: 'equals',
      value: 'salesperson'
    }
  ]
}
```

#### Pharmacy: Controlled Substance Policy
```typescript
{
  name: 'Controlled Substances Access',
  description: 'Only licensed pharmacists can dispense controlled substances',
  priority: 20,
  effect: 'allow',
  subjects: {
    roles: ['pharmacist']
  },
  resources: {
    types: ['prescription']
  },
  actions: ['dispense'],
  conditions: [
    {
      type: 'field',
      field: 'is_controlled',
      operator: 'equals',
      value: true
    },
    {
      type: 'field',
      field: 'pharmacist_license',
      operator: 'not_equals',
      value: null
    }
  ]
}
```

#### Restaurant: Discount Authorization Policy
```typescript
{
  name: 'Discount Authorization',
  description: 'Discounts over 20% require manager approval',
  priority: 10,
  effect: 'allow',
  subjects: {
    roles: ['manager', 'cashier', 'waiter']
  },
  resources: {
    types: ['order']
  },
  actions: ['apply_discount'],
  conditions: [
    {
      type: 'field',
      field: 'discount_percent',
      operator: 'greater_than',
      value: 20
    },
    {
      type: 'role',
      operator: 'not_equals',
      value: 'manager'
    }
  ]
}
```

#### Warehouse: High-Value Item Policy
```typescript
{
  name: 'High-Value Item Movement',
  description: 'Items over 10M IQD require supervisor approval for removal',
  priority: 15,
  effect: 'allow',
  subjects: {
    roles: ['picker', 'supervisor']
  },
  resources: {
    types: ['inventory_movement']
  },
  actions: ['create'],
  conditions: [
    {
      type: 'field',
      field: 'item_value',
      operator: 'greater_than',
      value: 10000000
    },
    {
      type: 'role',
      operator: 'not_equals',
      value: 'supervisor'
    }
  ]
}
```

#### Clinic: Patient Privacy Policy
```typescript
{
  name: 'Patient Data Access',
  description: 'Doctors can only view their own patients',
  priority: 20,
  effect: 'allow',
  subjects: {
    roles: ['doctor']
  },
  resources: {
    types: ['patient_record']
  },
  actions: ['read'],
  conditions: [
    {
      type: 'field',
      field: 'assigned_doctor',
      operator: 'equals',
      value: '$user_id'              // Dynamic: current user ID
    }
  ]
}
```

---

## 5. Multi-Tenancy & Multi-Location

### Organization-Level Isolation
```typescript
interface Organization {
  id: string;
  name: string;
  businessType: string;
  settings: OrganizationSettings;

  // Branches
  branches: Branch[];

  // Roles (scoped to organization)
  roles: Role[];

  // Policies (scoped to organization)
  policies: Policy[];

  // Users (belong to organization)
  users: User[];
}

interface Branch {
  id: string;
  organizationId: string;
  name: string;
  location: Location;
  settings: BranchSettings;

  // Users at this branch
  users: User[];

  // Branch-specific roles
  roles: Role[];
}
```

### Data Isolation
```sql
-- All data tables include organization_id for isolation
CREATE TABLE invoices (
  id UUID PRIMARY KEY,
  organization_id UUID NOT NULL REFERENCES organizations(id),
  branch_id UUID REFERENCES branches(id),
  -- ... other fields
);

-- Queries automatically filtered by organization
SELECT * FROM invoices
WHERE organization_id = :orgId
  AND branch_id = :branchId;
```

### Cross-Branch Permissions
```typescript
// Role can access multiple branches
interface Role {
  id: string;
  name: string;
  organizationId: string;

  // Branches this role applies to
  branchScope: {
    type: 'all' | 'specific' | 'own';
    branchIds?: string[];
  };

  permissions: Permission[];
}

// Example: Regional Manager role
{
  name: 'Regional Manager',
  branchScope: {
    type: 'specific',
    branchIds: ['baghdad_1', 'baghdad_2', 'baghdad_3']
  },
  permissions: [
    { resource: 'invoice', action: 'read', scope: PermissionScope.BRANCH },
    { resource: 'inventory', action: 'read', scope: PermissionScope.BRANCH }
  ]
}
```

---

## 6. Hierarchical Roles

### Role Inheritance
```typescript
interface Role {
  id: string;
  name: string;
  organizationId: string;

  // Parent role (inheritance)
  parentRoleId?: string;

  // Additional permissions
  permissions: Permission[];

  // Role hierarchy
  children?: Role[];

  // Is this a system role?
  isSystem: boolean;
}

// Example hierarchy
Owner (super admin)
  ├── Administrator
  │     ├── Manager
  │     │     ├── Sales Manager
  │     │     │     ├── Salesperson
  │     │     │     └── Customer Service
  │     │     ├── Warehouse Manager
  │     │     │     ├── Supervisor
  │     │     │     └── Warehouse Worker
  │     │     └── Accountant
  │     └── Pharmacist (for pharmacies)
  └── Specialized Roles
```

### Permission Inheritance
```typescript
class RoleManager {
  getEffectivePermissions(roleId: string): Permission[] {
    const role = this.getRole(roleId);
    const permissions = [...role.permissions];

    // Inherit from parent
    if (role.parentRoleId) {
      const parentPermissions = this.getEffectivePermissions(role.parentRoleId);
      permissions.push(...parentPermissions);
    }

    return permissions;
  }

  // Override: child can override parent permissions
  hasPermission(userId: string, resource: string, action: string): boolean {
    const userRoles = this.getUserRoles(userId);

    for (const role of userRoles) {
      const permissions = this.getEffectivePermissions(role.id);

      if (permissions.some(p =>
        p.resource === resource &&
        p.action === action
      )) {
        return true;
      }
    }

    return false;
  }
}
```

---

## 7. Time-Based Access Control

### Business Hours Policies
```typescript
interface TimeBasedPolicy {
  type: 'business_hours' | 'date_range' | 'recurring';
  schedule: TimeSchedule;
  allowedRoles: string[];
  resources: string[];
  actions: string[];
}

interface TimeSchedule {
  timezone: string;                  // 'Asia/Baghdad'
  days: {                            // Days of week
    mon: TimeRange[];
    tue: TimeRange[];
    wed: TimeRange[];
    thu: TimeRange[];
    fri: TimeRange[];
    sat: TimeRange[];
    sun: TimeRange[];
  };
  holidays: Date[];                  // Iraqi holidays
}

interface TimeRange {
  start: string;                     // '08:00'
  end: string;                       // '17:00'
}

// Example: Business hours for retail
{
  type: 'business_hours',
  schedule: {
    timezone: 'Asia/Baghdad',
    days: {
      mon: [{ start: '07:00', end: '23:00' }],
      tue: [{ start: '07:00', end: '23:00' }],
      wed: [{ start: '07:00', end: '23:00' }],
      thu: [{ start: '07:00', end: '23:00' }],
      fri: [{ start: '07:00', end: '23:00' }],
      sat: [{ start: '07:00', end: '23:00' }],
      sun: [{ start: '07:00', end: '23:00' }]
    },
    holidays: [
      '2025-01-01',  // New Year
      '2025-01-06',  // Army Day
      '2025-03-01',  // Imam Ali's Birthday
      // ... more holidays
    ]
  },
  allowedRoles: ['cashier', 'manager'],
  resources: ['sale', 'payment'],
  actions: ['create']
}
```

### Night Shift Permissions
```typescript
{
  name: 'Night Shift Restrictions',
  priority: 25,
  effect: 'deny',
  subjects: {
    roles: ['cashier']
  },
  resources: {
    types: ['return', 'discount']
  },
  actions: ['create'],
  conditions: [
    {
      type: 'time',
      operator: 'between',
      value: ['22:00', '06:00']
    }
  ]
}
```

---

## 8. Approval Workflows

### Multi-Level Approvals
```typescript
interface ApprovalWorkflow {
  id: string;
  name: string;
  organizationId: string;
  resource: string;                  // 'invoice', 'purchase_order', etc.
  conditions: ApprovalCondition[];   // When this workflow applies

  steps: ApprovalStep[];
}

interface ApprovalStep {
  id: string;
  order: number;
  name: string;
  approvers: ApproverConfig;
  conditions?: ApprovalStepCondition[];
  automation?: AutomationAction;
}

interface ApproverConfig {
  type: 'role' | 'user' | 'manager' | 'department';
  value: string;                     // Role name, user ID, etc.
  count: number;                     // Number of approvers needed
}

interface ApprovalCondition {
  field: string;
  operator: string;
  value: any;
}

// Example: Invoice approval workflow
{
  name: 'Invoice Approval',
  resource: 'invoice',
  conditions: [
    {
      field: 'total_amount',
      operator: 'greater_than',
      value: 0
    }
  ],
  steps: [
    {
      id: 'step_1',
      order: 1,
      name: 'Manager Approval',
      approvers: {
        type: 'role',
        value: 'manager',
        count: 1
      },
      conditions: [
        {
          field: 'total_amount',
          operator: 'less_than_or_equal',
          value: 500000
        }
      ]
    },
    {
      id: 'step_2',
      order: 2,
      name: 'Owner Approval',
      approvers: {
        type: 'role',
        value: 'owner',
        count: 1
      },
      conditions: [
        {
          field: 'total_amount',
          operator: 'greater_than',
          value: 500000
        }
      ],
      automation: {
        type: 'email',
        template: 'high_value_invoice'
      }
    }
  ]
}
```

### Approval Chain Examples

**Purchase Order Approval**
```
Amount ≤ 1M IQD: Manager Approval
Amount 1M-5M IQD: Manager + Owner Approval
Amount > 5M IQD: Owner + Board Approval
```

**Employee Leave Request**
```
1-3 Days: Manager Approval
4-7 Days: Manager + HR Approval
>7 Days: Manager + HR + Owner Approval
```

---

## 9. API Security & Enforcement

### Middleware-Based Enforcement
```typescript
// Express.js middleware
function authorize(resource: string, action: string) {
  return async (req: Request, res: Response, next: NextFunction) => {
    const userId = req.user.id;
    const organizationId = req.organization.id;

    // Check base permission
    const hasPermission = await policyEngine.hasPermission({
      userId,
      organizationId,
      resource,
      action,
      context: {
        branchId: req.branch?.id,
        time: new Date(),
        resource: req.body
      }
    });

    if (!hasPermission) {
      return res.status(403).json({
        error: 'FORBIDDEN',
        message: 'You do not have permission to perform this action'
      });
    }

    next();
  };
}

// Usage
app.post('/api/invoices',
  authenticate,
  authorize('invoice', 'create'),
  createInvoice
);

app.put('/api/invoices/:id/approve',
  authenticate,
  authorize('invoice', 'approve'),
  approveInvoice
);
```

### GraphQL Authorization
```typescript
// Field-level authorization
@ObjectType()
class Invoice {
  @Field()
  id: string;

  @Field()
  totalAmount: number;

  @Authorize('invoice', 'read')
  @Field()
  costDetails: string;

  @Authorize('invoice', 'approve')
  @Field()
  approve(): boolean {
    return true;
  }
}

// Resolver-level authorization
@Resolver(Invoice)
class InvoiceResolver {
  @Query()
  @Authorize('invoice', 'read')
  async invoices(@Context() context): Promise<Invoice[]> {
    // Filter by organization and branch
    return await db.invoices.find({
      organizationId: context.organization.id,
      branchId: context.branch.id
    });
  }

  @Mutation()
  @Authorize('invoice', 'approve')
  async approveInvoice(@Args('id') id: string): Promise<boolean> {
    // Approval logic
    return true;
  }
}
```

---

## 10. Caching & Performance

### Permission Caching
```typescript
class PermissionCache {
  private cache = new Map<string, CachedPermissions>();

  async getUserPermissions(userId: string): Promise<Permission[]> {
    const cacheKey = `user:${userId}`;
    const cached = this.cache.get(cacheKey);

    if (cached && !this.isExpired(cached)) {
      return cached.permissions;
    }

    // Fetch from database
    const permissions = await this.loadUserPermissions(userId);

    // Cache for 5 minutes
    this.cache.set(cacheKey, {
      permissions,
      expiresAt: Date.now() + 5 * 60 * 1000
    });

    return permissions;
  }

  invalidate(userId: string): void {
    const cacheKey = `user:${userId}`;
    this.cache.delete(cacheKey);
  }

  invalidateOrganization(organizationId: string): void {
    // Invalidate all users in organization
    for (const [key] of this.cache) {
      if (key.startsWith('user:')) {
        this.cache.delete(key);
      }
    }
  }
}
```

### Policy Evaluation Caching
```typescript
class PolicyCache {
  private cache = new Map<string, PolicyResult>();

  async evaluatePolicies(
    userId: string,
    resource: string,
    action: string,
    context: any
  ): Promise<PolicyResult> {
    const cacheKey = this.generateCacheKey(userId, resource, action, context);

    // Check cache first
    if (this.cache.has(cacheKey)) {
      return this.cache.get(cacheKey)!;
    }

    // Evaluate policies
    const result = await this.evaluatePoliciesInternal(userId, resource, action, context);

    // Cache for 1 minute (policies can change)
    this.cache.set(cacheKey, result);

    return result;
  }

  invalidate(userId: string): void {
    for (const [key] of this.cache) {
      if (key.includes(`user:${userId}`)) {
        this.cache.delete(key);
      }
    }
  }
}
```

---

## 11. Audit & Logging

### Permission Audit Log
```typescript
interface AuditLog {
  id: string;
  timestamp: Date;
  userId: string;
  organizationId: string;
  action: string;                    // 'permission_granted' | 'permission_denied'
  resource: string;
  context: any;                      // Additional context
  result: 'allow' | 'deny';
  reason: string;                    // Why decision was made
  policies: string[];                // Policies evaluated
}

class AuditLogger {
  async logPermissionCheck(check: PermissionCheck): Promise<void> {
    await this.db.audit_logs.insert({
      timestamp: new Date(),
      userId: check.userId,
      organizationId: check.organizationId,
      action: 'permission_check',
      resource: check.resource,
      context: {
        branchId: check.context.branchId,
        amount: check.context.amount,
        time: check.context.time
      },
      result: check.result,
      reason: check.reason,
      policies: check.policies.map(p => p.name)
    });
  }

  async logPolicyChange(policy: Policy, changeType: 'create' | 'update' | 'delete'): Promise<void> {
    await this.db.audit_logs.insert({
      timestamp: new Date(),
      userId: this.currentUserId,
      organizationId: policy.organizationId,
      action: `policy_${changeType}`,
      resource: policy.resource,
      context: {
        policyName: policy.name,
        policyDefinition: policy
      },
      result: 'allow',
      reason: changeType
    });
  }
}
```

---

## 12. Testing & Validation

### Permission Testing
```typescript
describe('Permission System', () => {
  test('Cashier cannot approve high-value invoices', async () => {
    const user = await createUser({ role: 'cashier' });
    const invoice = await createInvoice({ amount: 600000 });

    const hasPermission = await policyEngine.hasPermission({
      userId: user.id,
      organizationId: user.organizationId,
      resource: 'invoice',
      action: 'approve',
      context: {
        branchId: user.branchId,
        resource: invoice
      }
    });

    expect(hasPermission).toBe(false);
  });

  test('Manager can approve invoices under limit', async () => {
    const user = await createUser({ role: 'manager' });
    const invoice = await createInvoice({ amount: 300000 });

    const hasPermission = await policyEngine.hasPermission({
      userId: user.id,
      organizationId: user.organizationId,
      resource: 'invoice',
      action: 'approve',
      context: {
        branchId: user.branchId,
        resource: invoice
      }
    });

    expect(hasPermission).toBe(true);
  });

  test('Time-based policy prevents night operations', async () => {
    const user = await createUser({ role: 'cashier' });

    // Set time to 11 PM
    const nightContext = {
      time: new Date('2025-01-01T23:00:00'),
      // ... other context
    };

    const hasPermission = await policyEngine.hasPermission({
      userId: user.id,
      organizationId: user.organizationId,
      resource: 'return',
      action: 'create',
      context: nightContext
    });

    expect(hasPermission).toBe(false);
  });
});
```

---

## 13. User Interface for Role Management

### Role Management Screen
```typescript
interface RoleManagementScreen {
  organizationId: string;
  roles: Role[];
  users: User[];

  // Role editor
  editor: {
    role: Role;
    permissions: PermissionEditor[];
    policies: PolicyEditor[];
    users: User[];
  };
}

interface PermissionEditor {
  resource: string;
  actions: {
    create: boolean;
    read: boolean;
    update: boolean;
    delete: boolean;
  };
  scope: PermissionScope;
  conditions?: PermissionCondition[];
}

// Policy builder UI
interface PolicyBuilder {
  name: string;
  description: string;
  priority: number;
  effect: 'allow' | 'deny';

  // Condition builder
  conditions: Array<{
    type: 'time' | 'location' | 'amount' | 'field' | 'state';
    field?: string;
    operator: string;
    value: any;
  }>;
}
```

---

## 14. Best Practices

### Role Design Principles
1. **Least Privilege**: Start with minimum permissions, add as needed
2. **Role Clarity**: Role names should be clear and descriptive
3. **Single Responsibility**: Each role should have one primary purpose
4. **Reusable Roles**: Design roles that can be reused across branches
5. **Documentation**: Document all custom roles and their purposes

### Policy Design Principles
1. **Explicit is Better**: Policies should be explicit, not implicit
2. **Fail Secure**: Default to deny when in doubt
3. **Test Thoroughly**: All policies should be tested
4. **Version Policies**: Version control for policy changes
5. **Monitor Changes**: Audit all policy modifications

### Security Considerations
1. **Regular Reviews**: Review permissions quarterly
2. **Remove Unused**: Remove unused roles and policies
3. **Audit Logs**: Monitor audit logs for anomalies
4. **Principle of Least Privilege**: Grant minimum necessary permissions
5. **Regular Training**: Train users on permission system

---

## Conclusion

OmniCore's role and policy system provides:

1. **Flexible Role Definitions**: Support for all business types
2. **Context-Aware Policies**: Time, location, amount, and custom conditions
3. **Multi-Tenancy**: Organization and branch-level isolation
4. **Hierarchical Roles**: Inheritance and specialization
5. **Approval Workflows**: Multi-level approvals for critical operations
6. **Comprehensive Auditing**: Full audit trail of all permission checks
7. **High Performance**: Caching for fast permission evaluation
8. **Easy Management**: Intuitive UI for role and policy management

This system ensures security, compliance, and operational efficiency across all Iraqi business types.

**Next Steps**: Proceed to Deliverable #7 - System Architecture (ASCII Diagram)
