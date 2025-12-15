# OmniCore MENA - Customization & Extension Architecture

## Executive Summary

OmniCore's competitive advantage lies in its extreme customizability. Unlike rigid business software that forces businesses into predefined workflows, OmniCore adapts to ANY business type through a powerful customization engine. This document outlines the architecture that enables businesses to rename, reconfigure, and extend every aspect of the platform.

---

## Architecture Overview

### Core Customization Principles

1. **Configuration Over Code**: Everything customizable through configuration, not code changes
2. **Cascading Customization**: Organization → Branch → Role → User level customization
3. **Safe Customization**: All changes versioned and reversible
4. **Dynamic Application**: Customizations applied at runtime
5. **Backwards Compatibility**: Customizations don't break core functionality

### Customization Layers

```
┌─────────────────────────────────────────────┐
│           User Interface Layer              │
│  (Labels, Buttons, Navigation, Screens)     │
├─────────────────────────────────────────────┤
│         Business Logic Layer                │
│  (Workflows, Validation, Calculations)      │
├─────────────────────────────────────────────┤
│           Data Model Layer                  │
│  (Custom Fields, Entities, Relationships)   │
├─────────────────────────────────────────────┤
│        Policy & Permission Layer            │
│  (Roles, Rules, Access Control)             │
├─────────────────────────────────────────────┤
│         Core Platform Layer                 │
│  (Base Features, Standard Workflows)        │
└─────────────────────────────────────────────┘
```

---

## 1. Dynamic Terminology System

### Overview
Every label, button, and business term can be customized to match local business language.

### Implementation

#### Terminology Registry
```typescript
interface TerminologyEntry {
  key: string;                    // e.g., 'sale'
  defaultLabel: string;           // 'Sale'
  category: string;               // 'inventory' | 'sales' | 'crm'
  entityType?: string;            // 'product' | 'customer' | 'invoice'
  translations: {                 // Multi-language support
    ar: string;                   // Arabic
    en: string;                   // English
  };
  context?: string;               // When to use this term
}

// Example entries
{
  key: 'sale',
  defaultLabel: 'Sale',
  category: 'sales',
  translations: {
    ar: 'بيع',
    en: 'Sale'
  }
}

{
  key: 'customer',
  defaultLabel: 'Customer',
  category: 'crm',
  translations: {
    ar: 'عميل',
    en: 'Customer'
  }
}
```

#### Organization-Level Customization
```typescript
interface TerminologyConfig {
  organizationId: string;
  businessType: string;           // 'retail' | 'wholesale' | 'pharmacy' etc.
  customLabels: {
    [key: string]: string;        // Override specific terms
  };
  customCategories?: {
    [categoryName: string]: string; // Rename entire categories
  };
}

// Example: Pharmacy customization
{
  organizationId: 'org_123',
  businessType: 'pharmacy',
  customLabels: {
    'sale': 'Dispensation',
    'customer': 'Patient',
    'product': 'Medication'
  },
  customCategories: {
    'sales': 'Dispensations',
    'inventory': 'Pharmacy Stock'
  }
}
```

#### Runtime Label Resolution
```typescript
function getLabel(key: string, context?: any): string {
  const userConfig = getUserTerminologyConfig();
  const orgConfig = getOrganizationTerminologyConfig();
  const globalConfig = getGlobalTerminology();

  // Priority: User > Organization > Global
  return userConfig.customLabels[key] ||
         orgConfig.customLabels[key] ||
         globalConfig[key] ||
         key;
}
```

#### Supported Term Types
1. **Entity Names**: Customer, Product, Invoice, Order
2. **Action Labels**: Add, Edit, Delete, View, Search
3. **Status Labels**: Pending, Approved, Completed, Cancelled
4. **Field Labels**: Name, Date, Amount, Quantity, Price
5. **Module Names**: Inventory, Sales, Reports, Settings
6. **Button Text**: Save, Cancel, Submit, Print, Export

#### Use Cases by Business Type

**Retail Shop**
```
'Sale' → 'Receipt'
'Customer' → 'Client'
'Product' → 'Item'
'Supplier' → 'Vendor'
```

**Restaurant**
```
'Sale' → 'Order'
'Customer' → 'Diner'
'Product' → 'Dish'
'Inventory' → 'Kitchen Stock'
```

**Pharmacy**
```
'Sale' → 'Dispensation'
'Customer' → 'Patient'
'Product' → 'Medication'
'Price' → 'Cost'
```

**Warehouse**
```
'Sale' → 'Shipment'
'Customer' → 'Client Company'
'Product' → 'SKU'
'Quantity' → 'Units'
```

**Clinic**
```
'Sale' → 'Visit'
'Customer' → 'Patient'
'Product' → 'Service'
'Invoice' → 'Medical Bill'
```

### Database Schema for Terminology
```sql
-- Terminology translations
CREATE TABLE terminology_translations (
  id UUID PRIMARY KEY,
  key VARCHAR(255) NOT NULL,
  language_code VARCHAR(5) NOT NULL,  -- 'ar', 'en', etc.
  translation TEXT NOT NULL,
  organization_id UUID REFERENCES organizations(id),
  is_custom BOOLEAN DEFAULT false,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(key, language_code, organization_id)
);

-- Organization-specific terminology
CREATE TABLE organization_terminology (
  id UUID PRIMARY KEY,
  organization_id UUID NOT NULL REFERENCES organizations(id),
  business_type VARCHAR(50) NOT NULL,
  custom_labels JSONB NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

---

## 2. Custom Fields Architecture

### Overview
Every entity can have custom fields added without code changes. Fields support various types, validation, and UI customization.

### Custom Field Types

#### Basic Types
- Text (single line)
- Text Area (multi-line)
- Number (integer, decimal)
- Date
- DateTime
- Boolean (checkbox)
- Email
- Phone
- URL

#### Advanced Types
- Currency
- Percentage
- Image
- File Upload
- Select (dropdown)
- Multi-Select (tags)
- Auto-complete
- Lookup (relationship to other entity)
- Formula (calculated field)
- Barcode/QR Code
- Arabic Text
- IQD Amount

#### Business-Specific Types
- **Pharmacy**: Drug interaction code, Prescription number, Dosage form
- **Restaurant**: Recipe ingredients, Nutritional info, Allergen info
- **Warehouse**: Batch/Lot number, Serial number, Expiry date
- **Clinic**: Medical record number, Insurance policy, Diagnosis code
- **Manufacturing**: BOM item, Work center, Production stage

### Implementation

#### Custom Field Definition
```typescript
interface CustomField {
  id: string;
  entityType: string;              // 'product', 'customer', 'invoice', etc.
  fieldKey: string;                // unique within entity
  fieldType: CustomFieldType;
  label: string;                   // Display label (localizable)
  helpText?: string;               // User guidance
  isRequired: boolean;
  isUnique: boolean;
  isReadOnly: boolean;
  defaultValue?: any;
  validationRules: ValidationRule[];
  uiConfig: UIConfig;
  organizationId: string;
}

enum CustomFieldType {
  TEXT = 'text',
  TEXTAREA = 'textarea',
  NUMBER = 'number',
  DATE = 'date',
  DATETIME = 'datetime',
  BOOLEAN = 'boolean',
  EMAIL = 'email',
  PHONE = 'phone',
  URL = 'url',
  CURRENCY = 'currency',
  PERCENTAGE = 'percentage',
  IMAGE = 'image',
  FILE = 'file',
  SELECT = 'select',
  MULTI_SELECT = 'multi_select',
  AUTO_COMPLETE = 'auto_complete',
  LOOKUP = 'lookup',
  FORMULA = 'formula',
  BARCODE = 'barcode',
  IQD_AMOUNT = 'iqd_amount'
}
```

#### UI Configuration
```typescript
interface UIConfig {
  // Display settings
  placeholder?: string;
  hintText?: string;
  icon?: string;

  // Layout settings
  width?: 'full' | 'half' | 'third' | 'quarter';
  order?: number;                   // Display order in form

  // Behavior settings
  searchable?: boolean;             // Include in search
  filterable?: boolean;             // Use in filters
  sortable?: boolean;               // Allow sorting
  exportable?: boolean;             // Include in exports

  // Conditional display
  visibleIf?: ConditionalRule;      // Show based on other field values
  editableIf?: ConditionalRule;     // Editable based on conditions

  // Arabic-specific
  rtl?: boolean;                    // Force RTL layout
  arabicInput?: boolean;            // Arabic keyboard
  arabicFontSize?: number;          // Font size for Arabic
}
```

#### Conditional Rules
```typescript
interface ConditionalRule {
  field: string;                    // Field to evaluate
  operator: 'equals' | 'not_equals' | 'contains' | 'greater_than' | 'less_than';
  value: any;                       // Value to compare
  logic?: 'AND' | 'OR';             // Combine with other rules
  rules?: ConditionalRule[];        // Nested rules
}

// Example: Show prescription field only for pharmacies
{
  field: 'business_type',
  operator: 'equals',
  value: 'pharmacy'
}
```

#### Custom Field Storage
```sql
-- Custom field definitions
CREATE TABLE custom_fields (
  id UUID PRIMARY KEY,
  organization_id UUID NOT NULL REFERENCES organizations(id),
  entity_type VARCHAR(50) NOT NULL,  -- 'product', 'customer', etc.
  field_key VARCHAR(100) NOT NULL,
  field_type VARCHAR(50) NOT NULL,
  label JSONB NOT NULL,             -- { "ar": "الاسم", "en": "Name" }
  help_text JSONB,
  is_required BOOLEAN DEFAULT false,
  is_unique BOOLEAN DEFAULT false,
  is_read_only BOOLEAN DEFAULT false,
  default_value JSONB,
  validation_rules JSONB,
  ui_config JSONB,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(organization_id, entity_type, field_key)
);

-- Custom field values (JSON for flexibility)
CREATE TABLE custom_field_values (
  id UUID PRIMARY KEY,
  custom_field_id UUID NOT NULL REFERENCES custom_fields(id),
  entity_id UUID NOT NULL,          -- ID of the entity (product, customer, etc.)
  value JSONB,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(custom_field_id, entity_id)
);

-- Indexes for performance
CREATE INDEX idx_custom_field_values_entity ON custom_field_values(entity_id);
CREATE INDEX idx_custom_field_values_search ON custom_field_values USING GIN(value);
```

#### Dynamic Form Rendering
```typescript
interface FormSchema {
  entityType: string;
  fields: Array<{
    key: string;
    type: string;
    label: string;
    required: boolean;
    validation?: ValidationRule[];
  }>;
}

// Merge standard + custom fields
function buildFormSchema(entityType: string, organizationId: string): FormSchema {
  const standardFields = getStandardFields(entityType);
  const customFields = getCustomFields(entityType, organizationId);

  return {
    entityType,
    fields: [...standardFields, ...customFields]
  };
}
```

### Custom Fields Examples

#### Pharmacy Custom Fields
```typescript
{
  entityType: 'product',
  customFields: [
    {
      fieldKey: 'drug_interaction_code',
      fieldType: 'text',
      label: { ar: 'رمز التداخل الدوائي', en: 'Drug Interaction Code' },
      isRequired: true,
      validationRules: [
        { type: 'minLength', value: 3 }
      ]
    },
    {
      fieldKey: 'requires_prescription',
      fieldType: 'boolean',
      label: { ar: 'يتطلب وصفة طبية', en: 'Requires Prescription' }
    },
    {
      fieldKey: 'dosage_form',
      fieldType: 'select',
      label: { ar: 'شكل الجرعة', en: 'Dosage Form' },
      options: [
        { value: 'tablet', label: { ar: 'قرص', en: 'Tablet' } },
        { value: 'capsule', label: { ar: 'كبسولة', en: 'Capsule' } },
        { value: 'syrup', label: { ar: 'شراب', en: 'Syrup' } }
      ]
    }
  ]
}
```

#### Restaurant Custom Fields
```typescript
{
  entityType: 'product',
  customFields: [
    {
      fieldKey: 'ingredients',
      fieldType: 'text',
      label: { ar: 'المكونات', en: 'Ingredients' },
      helpText: { ar: 'قائمة المكونات مفصولة بفواصل', en: 'Comma-separated list' }
    },
    {
      fieldKey: 'allergens',
      fieldType: 'multi_select',
      label: { ar: 'المسببات للحساسية', en: 'Allergens' },
      options: [
        { value: 'nuts', label: { ar: 'مكسرات', en: 'Nuts' } },
        { value: 'dairy', label: { ar: 'ألبان', en: 'Dairy' } },
        { value: 'gluten', label: { ar: 'غلوتين', en: 'Gluten' } }
      ]
    },
    {
      fieldKey: 'preparation_time',
      fieldType: 'number',
      label: { ar: 'وقت التحضير (دقائق)', en: 'Prep Time (minutes)' }
    }
  ]
}
```

---

## 3. Workflow Engine

### Overview
Businesses define custom workflows with states, transitions, and rules. Supports approval chains, conditional steps, and automation.

### Implementation

#### Workflow Definition
```typescript
interface Workflow {
  id: string;
  name: string;
  entityType: string;               // 'invoice', 'purchase_order', etc.
  organizationId: string;
  states: WorkflowState[];
  transitions: WorkflowTransition[];
  initialState: string;
  finalStates: string[];
  isActive: boolean;
  version: number;
}

interface WorkflowState {
  id: string;
  name: string;
  label: string;                    // Display label
  color: string;                    // UI color
  isInitial: boolean;
  isFinal: boolean;
  isBlocked: boolean;               // Cannot transition out
  permissions: {
    canView: string[];              // Roles that can view
    canEdit: string[];              // Roles that can edit
    canTransition: string[];        // Roles that can transition
  };
  actions: WorkflowAction[];        // Actions available in this state
}

interface WorkflowTransition {
  id: string;
  fromState: string;
  toState: string;
  name: string;
  label: string;
  conditions: TransitionCondition[];
  permissions: {
    fromRoles: string[];            // Who can trigger this
  };
  automation?: AutomationRule;
}

interface TransitionCondition {
  field: string;
  operator: 'equals' | 'not_equals' | 'greater_than' | 'less_than' | 'in' | 'not_in';
  value: any;
  errorMessage: string;             // Shown if condition fails
}

interface WorkflowAction {
  id: string;
  name: string;
  label: string;
  type: 'email' | 'webhook' | 'field_update' | 'notification';
  config: any;
  conditions?: TransitionCondition[];
}
```

#### Workflow Examples

**Invoice Approval Workflow (Wholesale)**
```typescript
{
  name: 'Invoice Approval',
  entityType: 'invoice',
  states: [
    {
      id: 'draft',
      name: 'draft',
      label: { ar: 'مسودة', en: 'Draft' },
      color: '#gray',
      isInitial: true,
      permissions: {
        canView: ['sales', 'manager', 'admin'],
        canEdit: ['sales', 'manager'],
        canTransition: ['sales', 'manager']
      }
    },
    {
      id: 'pending_approval',
      name: 'pending_approval',
      label: { ar: 'في انتظار الموافقة', en: 'Pending Approval' },
      color: '#orange',
      permissions: {
        canView: ['manager', 'admin', 'accountant'],
        canEdit: [],
        canTransition: ['manager', 'admin']
      }
    },
    {
      id: 'approved',
      name: 'approved',
      label: { ar: 'موافق عليه', en: 'Approved' },
      color: '#green',
      isFinal: true,
      permissions: {
        canView: ['all'],
        canEdit: [],
        canTransition: []
      }
    }
  ],
  transitions: [
    {
      id: 'submit_for_approval',
      fromState: 'draft',
      toState: 'pending_approval',
      name: 'submit_for_approval',
      label: { ar: 'إرسال للموافقة', en: 'Submit for Approval' },
      permissions: {
        fromRoles: ['sales', 'manager']
      },
      conditions: [
        {
          field: 'total_amount',
          operator: 'greater_than',
          value: 0,
          errorMessage: 'Invoice must have items'
        }
      ]
    },
    {
      id: 'approve',
      fromState: 'pending_approval',
      toState: 'approved',
      name: 'approve',
      label: { ar: 'موافقة', en: 'Approve' },
      permissions: {
        fromRoles: ['manager', 'admin']
      },
      automation: {
        type: 'email',
        config: {
          to: 'customer@email.com',
          template: 'invoice_approved'
        }
      }
    }
  ]
}
```

**Purchase Order Workflow (Warehouse)**
```typescript
{
  name: 'Purchase Order',
  entityType: 'purchase_order',
  states: [
    { id: 'requested', label: { ar: 'مطلوب', en: 'Requested' } },
    { id: 'approved', label: { ar: 'موافق عليه', en: 'Approved' } },
    { id: 'ordered', label: { ar: 'تم الطلب', en: 'Ordered' } },
    { id: 'received', label: { ar: 'تم الاستلام', en: 'Received' } },
    { id: 'completed', label: { ar: 'مكتمل', en: 'Completed' }, isFinal: true }
  ],
  transitions: [
    { fromState: 'requested', toState: 'approved' },
    { fromState: 'approved', toState: 'ordered' },
    { fromState: 'ordered', toState: 'received' },
    { fromState: 'received', toState: 'completed' }
  ]
}
```

#### State Machine Implementation
```typescript
class WorkflowEngine {
  async transition(
    entityId: string,
    transitionId: string,
    userId: string,
    data?: any
  ): Promise<WorkflowResult> {
    // 1. Get current state
    const currentState = await this.getCurrentState(entityId);

    // 2. Validate transition is allowed
    const transition = await this.getTransition(transitionId);
    if (transition.fromState !== currentState) {
      throw new Error('Invalid transition');
    }

    // 3. Check permissions
    const user = await this.getUser(userId);
    if (!transition.permissions.fromRoles.includes(user.role)) {
      throw new Error('Permission denied');
    }

    // 4. Evaluate conditions
    const entity = await this.getEntity(entityId);
    for (const condition of transition.conditions) {
      if (!this.evaluateCondition(entity, condition)) {
        throw new Error(condition.errorMessage);
      }
    }

    // 5. Execute automation
    if (transition.automation) {
      await this.executeAutomation(transition.automation, entity, data);
    }

    // 6. Update state
    await this.updateEntityState(entityId, transition.toState);

    // 7. Log transition
    await this.logTransition(entityId, transitionId, userId, data);

    return { success: true, newState: transition.toState };
  }

  private evaluateCondition(entity: any, condition: TransitionCondition): boolean {
    const value = entity[condition.field];
    switch (condition.operator) {
      case 'equals': return value === condition.value;
      case 'not_equals': return value !== condition.value;
      case 'greater_than': return value > condition.value;
      case 'less_than': return value < condition.value;
      case 'in': return condition.value.includes(value);
      case 'not_in': return !condition.value.includes(value);
      default: return false;
    }
  }
}
```

#### Database Schema
```sql
CREATE TABLE workflows (
  id UUID PRIMARY KEY,
  organization_id UUID NOT NULL REFERENCES organizations(id),
  entity_type VARCHAR(50) NOT NULL,
  name VARCHAR(255) NOT NULL,
  definition JSONB NOT NULL,
  version INTEGER DEFAULT 1,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(organization_id, entity_type, name, version)
);

CREATE TABLE workflow_instances (
  id UUID PRIMARY KEY,
  workflow_id UUID NOT NULL REFERENCES workflows(id),
  entity_id UUID NOT NULL,
  current_state VARCHAR(100) NOT NULL,
  history JSONB NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(entity_id)
);

-- Trigger to update updated_at
CREATE OR REPLACE FUNCTION update_workflow_instance_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_workflow_instance_updated_at
  BEFORE UPDATE ON workflow_instances
  FOR EACH ROW
  EXECUTE FUNCTION update_workflow_instance_updated_at();
```

---

## 4. Policy Engine

### Overview
Fine-grained access control beyond simple roles. Policies evaluate context (time, location, document state, etc.) to determine permissions.

### Implementation

#### Policy Definition
```typescript
interface Policy {
  id: string;
  name: string;
  description: string;
  organizationId: string;
  resource: string;                 // 'invoice', 'product', 'customer', etc.
  action: string;                   // 'create', 'read', 'update', 'delete'
  effect: 'allow' | 'deny';
  priority: number;                 // Order of evaluation
  conditions: PolicyCondition[];
  roles?: string[];                 // Roles this applies to
  users?: string[];                 // Specific users (optional)
  isActive: boolean;
}

interface PolicyCondition {
  type: 'role' | 'time' | 'location' | 'state' | 'ownership' | 'field_value';
  operator: 'equals' | 'not_equals' | 'in' | 'not_in' | 'greater_than' | 'less_than' | 'between';
  value: any;
  field?: string;                   // For field_value type
}

interface Context {
  userId: string;
  userRole: string;
  organizationId: string;
  branchId?: string;
  currentTime: Date;
  resourceId?: string;
  resource?: any;
  requestedAction: string;
}
```

#### Policy Examples

**Time-Based Policy**
```typescript
{
  name: 'Restrict Night Access',
  description: 'Only managers can approve invoices at night',
  resource: 'invoice',
  action: 'approve',
  effect: 'allow',
  priority: 10,
  conditions: [
    {
      type: 'time',
      operator: 'between',
      value: ['22:00', '06:00'],
      field: 'current_time'
    },
    {
      type: 'role',
      operator: 'equals',
      value: 'manager'
    }
  ],
  roles: ['manager']
}
```

**State-Based Policy**
```typescript
{
  name: 'Approve Only Pending Invoices',
  description: 'Can only approve invoices in pending state',
  resource: 'invoice',
  action: 'approve',
  effect: 'allow',
  priority: 5,
  conditions: [
    {
      type: 'state',
      operator: 'equals',
      value: 'pending_approval',
      field: 'status'
    }
  ]
}
```

**Ownership Policy**
```typescript
{
  name: 'Salesperson Own Invoices',
  description: 'Salesperson can only edit their own invoices',
  resource: 'invoice',
  action: 'update',
  effect: 'allow',
  priority: 5,
  conditions: [
    {
      type: 'ownership',
      operator: 'equals',
      value: 'created_by',
      field: 'user_id'
    }
  ]
}
```

**Location-Based Policy**
```typescript
{
  name: 'Branch Restriction',
  description: 'Users can only access their branch data',
  resource: 'inventory',
  action: 'read',
  effect: 'allow',
  priority: 10,
  conditions: [
    {
      type: 'location',
      operator: 'equals',
      value: 'branch_id',
      field: 'branch_id'
    }
  ]
}
```

**Field Value Policy**
```typescript
{
  name: 'Limit High Value Approvals',
  description: 'Only admins can approve invoices over 1 million IQD',
  resource: 'invoice',
  action: 'approve',
  effect: 'allow',
  priority: 15,
  conditions: [
    {
      type: 'field_value',
      operator: 'greater_than',
      value: 1000000,
      field: 'total_amount'
    },
    {
      type: 'role',
      operator: 'equals',
      value: 'admin'
    }
  ],
  roles: ['admin']
}
```

#### Policy Evaluation Engine
```typescript
class PolicyEngine {
  async evaluatePermission(
    context: Context,
    resource: string,
    action: string
  ): Promise<boolean> {
    // Get all policies for this resource and action
    const policies = await this.getPolicies(context.organizationId, resource, action);

    // Sort by priority (higher priority first)
    policies.sort((a, b) => b.priority - a.priority);

    // Evaluate each policy
    for (const policy of policies) {
      // Check if policy applies to user
      if (policy.users && !policy.users.includes(context.userId)) {
        continue;
      }
      if (policy.roles && !policy.roles.includes(context.userRole)) {
        continue;
      }

      // Evaluate conditions
      const matches = await this.evaluateConditions(policy.conditions, context);

      if (matches) {
        return policy.effect === 'allow';
      }
    }

    // Default: deny if no policy allows
    return false;
  }

  private async evaluateConditions(
    conditions: PolicyCondition[],
    context: Context
  ): Promise<boolean> {
    for (const condition of conditions) {
      const matches = await this.evaluateCondition(condition, context);
      if (!matches) {
        return false;
      }
    }
    return true;
  }

  private async evaluateCondition(
    condition: PolicyCondition,
    context: Context
  ): Promise<boolean> {
    let value: any;

    switch (condition.type) {
      case 'role':
        value = context.userRole;
        break;

      case 'time':
        value = context.currentTime.toTimeString().substring(0, 5); // HH:MM
        break;

      case 'location':
        value = context.branchId;
        break;

      case 'state':
        value = context.resource?.status;
        break;

      case 'ownership':
        value = context.resource?.created_by;
        break;

      case 'field_value':
        value = context.resource?.[condition.field!];
        break;

      default:
        return false;
    }

    switch (condition.operator) {
      case 'equals': return value === condition.value;
      case 'not_equals': return value !== condition.value;
      case 'in': return condition.value.includes(value);
      case 'not_in': return !condition.value.includes(value);
      case 'greater_than': return value > condition.value;
      case 'less_than': return value < condition.value;
      case 'between':
        return value >= condition.value[0] && value <= condition.value[1];
      default:
        return false;
    }
  }
}
```

#### Database Schema
```sql
CREATE TABLE policies (
  id UUID PRIMARY KEY,
  organization_id UUID NOT NULL REFERENCES organizations(id),
  name VARCHAR(255) NOT NULL,
  description TEXT,
  resource VARCHAR(50) NOT NULL,
  action VARCHAR(50) NOT NULL,
  effect VARCHAR(10) NOT NULL,  -- 'allow' or 'deny'
  priority INTEGER DEFAULT 0,
  conditions JSONB NOT NULL,
  roles TEXT[],
  users UUID[],
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_policies_org_resource_action ON policies(organization_id, resource, action);
CREATE INDEX idx_policies_priority ON policies(priority);
```

---

## 5. UI Customization

### Overview
Customize the user interface without code changes: enable/disable modules, reorder navigation, customize themes, and configure dashboards.

### Implementation

#### Module Configuration
```typescript
interface ModuleConfig {
  id: string;
  name: string;
  isEnabled: boolean;
  order: number;
  icon?: string;
  route?: string;
  permissions: string[];            // Required permissions
  customLabel?: string;             // Custom name for module
}

interface OrganizationUIConfig {
  organizationId: string;
  modules: ModuleConfig[];
  navigation: NavigationConfig;
  theme: ThemeConfig;
  dashboard: DashboardConfig;
}

interface NavigationConfig {
  primary: NavigationItem[];
  secondary: NavigationItem[];
  order: string[];                  // Module order
}

interface NavigationItem {
  moduleId: string;
  label: string;
  icon: string;
  route: string;
  isVisible: boolean;
  subItems?: NavigationItem[];
}
```

#### Theme Configuration
```typescript
interface ThemeConfig {
  primaryColor: string;
  accentColor: string;
  backgroundColor: string;
  textColor: string;
  fontFamily: string;
  fontSize: {
    small: number;
    medium: number;
    large: number;
    arabic: number;                 // Separate size for Arabic
  };
  spacing: {
    small: number;
    medium: number;
    large: number;
  };
  borderRadius: number;
  direction: 'rtl' | 'ltr';
  logoUrl?: string;
  faviconUrl?: string;
}

// Example: Retail Shop Theme
{
  primaryColor: '#2563eb',          // Blue
  accentColor: '#16a34a',           // Green
  fontFamily: 'Cairo',              // Arabic font
  direction: 'rtl',
  fontSize: {
    arabic: 16,                     // Larger for Arabic
    medium: 14
  }
}

// Example: Pharmacy Theme
{
  primaryColor: '#dc2626',          // Red (medical)
  accentColor: '#059669',           // Green
  fontFamily: 'Tajawal',            // Medical-friendly font
  direction: 'rtl'
}
```

#### Dashboard Configuration
```typescript
interface DashboardWidget {
  id: string;
  type: 'chart' | 'metric' | 'table' | 'list';
  title: string;
  size: 'small' | 'medium' | 'large';
  position: { x: number; y: number };
  config: any;                      // Widget-specific config
  permissions: string[];
}

interface DashboardConfig {
  layout: 'grid' | 'list';
  widgets: DashboardWidget[];
  refreshInterval?: number;         // Auto-refresh seconds
}

// Example: Retail Dashboard
{
  layout: 'grid',
  widgets: [
    {
      id: 'daily_sales',
      type: 'metric',
      title: { ar: 'مبيعات اليوم', en: 'Today\'s Sales' },
      size: 'medium',
      position: { x: 0, y: 0 },
      config: {
        metric: 'total_sales',
        period: 'today',
        format: 'currency'
      }
    },
    {
      id: 'top_products',
      type: 'chart',
      title: { ar: 'أفضل المنتجات', en: 'Top Products' },
      size: 'large',
      position: { x: 1, y: 0 },
      config: {
        chartType: 'bar',
        dataSource: 'sales',
        groupBy: 'product',
        aggregate: 'quantity'
      }
    },
    {
      id: 'low_stock',
      type: 'list',
      title: { ar: 'مخزون منخفض', en: 'Low Stock Items' },
      size: 'medium',
      position: { x: 0, y: 1 },
      config: {
        dataSource: 'inventory',
        filter: { stock_level: 'low' },
        showCount: true
      }
    }
  ]
}
```

#### Role-Based UI
```typescript
interface RoleUIConfig {
  role: string;
  visibleModules: string[];         // Modules visible to this role
  hiddenFields: string[];           // Fields hidden from this role
  readOnlyFields: string[];         // Read-only fields
  customActions: CustomAction[];
}

interface CustomAction {
  id: string;
  label: string;
  icon: string;
  action: string;                   // API endpoint or function
  position: 'toolbar' | 'row' | 'menu';
  conditions?: PolicyCondition[];
}

// Example: Cashier Role
{
  role: 'cashier',
  visibleModules: ['sales', 'inventory'],
  hiddenFields: ['cost_price', 'profit_margin'],
  customActions: [
    {
      id: 'quick_sale',
      label: { ar: 'بيع سريع', en: 'Quick Sale' },
      icon: 'lightning',
      action: 'pos/quick-sale',
      position: 'toolbar'
    }
  ]
}
```

---

## 6. Extension System

### Overview
Plugin architecture for adding new features without modifying core code.

### Extension Interface
```typescript
interface Extension {
  id: string;
  name: string;
  version: string;
  description: string;
  author: string;
  permissions: string[];
  dependencies?: string[];          // Other extensions required

  // Lifecycle hooks
  install(context: ExtensionContext): Promise<void>;
  activate(context: ExtensionContext): Promise<void>;
  deactivate(context: ExtensionContext): Promise<void>;
  uninstall(context: ExtensionContext): Promise<void>;

  // Feature contributions
  routes?: Route[];                 // API routes
  pages?: PageDefinition[];         // UI pages
  components?: ComponentDefinition[]; // UI components
  customFields?: CustomField[];     // Custom field types
  workflows?: Workflow[];           // Workflow templates
  reports?: ReportDefinition[];     // Custom reports
  menuItems?: MenuItem[];           // Navigation items
}

interface ExtensionContext {
  organizationId: string;
  userId: string;
  config: any;                      // Extension configuration
  services: {
    database: DatabaseService;
    auth: AuthService;
    policy: PolicyEngine;
    storage: StorageService;
  };
}
```

#### Extension Examples

**Barcode Scanner Extension**
```typescript
{
  id: 'barcode_scanner',
  name: 'Barcode Scanner',
  version: '1.0.0',
  description: 'Camera-based barcode scanning',
  permissions: ['camera_access'],

  routes: [
    {
      path: '/api/barcode/scan',
      method: 'POST',
      handler: 'scanBarcode'
    }
  ],

  components: [
    {
      id: 'barcode_scanner',
      name: 'BarcodeScanner',
      props: ['onScan', 'onError']
    }
  ],

  customFields: [
    {
      type: 'barcode',
      label: 'Barcode',
      validate: (value) => /^[0-9]{13}$/.test(value)
    }
  ],

  async activate(context) {
    // Register barcode scanner
    context.services.storage.registerHandler('barcode', {
      parse: (data) => parseBarcode(data),
      generate: (value) => generateBarcode(value)
    });
  }
}
```

**WhatsApp Integration Extension**
```typescript
{
  id: 'whatsapp_integration',
  name: 'WhatsApp Business Integration',
  version: '1.0.0',
  permissions: ['whatsapp_api'],

  routes: [
    {
      path: '/api/whatsapp/send',
      method: 'POST',
      handler: 'sendMessage'
    }
  ],

  menuItems: [
    {
      id: 'whatsapp',
      label: { ar: 'واتساب', en: 'WhatsApp' },
      icon: 'whatsapp',
      route: '/whatsapp'
    }
  ],

  async activate(context) {
    // Set up WhatsApp webhook
    await context.services.webhook.register('whatsapp', {
      url: '/api/whatsapp/webhook',
      events: ['message_received', 'delivery_status']
    });
  }
}
```

**Advanced Reporting Extension**
```typescript
{
  id: 'advanced_reporting',
  name: 'Advanced Reporting',
  version: '1.0.0',

  reports: [
    {
      id: 'profit_analysis',
      name: { ar: 'تحليل الأرباح', en: 'Profit Analysis' },
      category: 'financial',
      config: {
        dimensions: ['product', 'date', 'branch'],
        measures: ['revenue', 'cost', 'profit'],
        filters: ['date_range', 'branch', 'product_category']
      }
    }
  ],

  components: [
    {
      id: 'report_builder',
      name: 'ReportBuilder'
    }
  ]
}
```

#### Extension Management
```typescript
class ExtensionManager {
  async install(extension: Extension): Promise<void> {
    // 1. Validate extension
    await this.validateExtension(extension);

    // 2. Install dependencies
    if (extension.dependencies) {
      for (const dep of extension.dependencies) {
        if (!this.isInstalled(dep)) {
          throw new Error(`Missing dependency: ${dep}`);
        }
      }
    }

    // 3. Run install hook
    await extension.install(this.context);

    // 4. Register extension
    await this.registerExtension(extension);

    // 5. Activate extension
    await this.activate(extension.id);
  }

  async activate(extensionId: string): Promise<void> {
    const extension = this.getExtension(extensionId);

    // Register routes
    if (extension.routes) {
      for (const route of extension.routes) {
        this.registerRoute(route);
      }
    }

    // Register components
    if (extension.components) {
      for (const component of extension.components) {
        this.registerComponent(component);
      }
    }

    // Add menu items
    if (extension.menuItems) {
      for (const item of extension.menuItems) {
        this.addMenuItem(item);
      }
    }

    // Run activate hook
    await extension.activate(this.context);
  }
}
```

#### Database Schema for Extensions
```sql
CREATE TABLE extensions (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  version VARCHAR(50) NOT NULL,
  description TEXT,
  author VARCHAR(255),
  manifest JSONB NOT NULL,
  is_active BOOLEAN DEFAULT false,
  organization_id UUID REFERENCES organizations(id),
  installed_at TIMESTAMP DEFAULT NOW(),
  activated_at TIMESTAMP
);

CREATE TABLE extension_configs (
  id UUID PRIMARY KEY,
  extension_id VARCHAR(255) NOT NULL REFERENCES extensions(id),
  organization_id UUID NOT NULL REFERENCES organizations(id),
  config JSONB NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(extension_id, organization_id)
);
```

---

## 7. Data Model Flexibility

### Overview
Core entities support extensions through composition and polymorphism rather than inheritance.

### Entity Composition Pattern
```typescript
// Base entity interface
interface BaseEntity {
  id: string;
  createdAt: Date;
  updatedAt: Date;
  createdBy: string;
  organizationId: string;
  branchId?: string;
  customFields?: Record<string, any>;
}

// Product entity
interface Product extends BaseEntity {
  sku: string;
  name: string;
  description?: string;
  category?: string;
  price: number;
  cost?: number;
  stockQuantity: number;
  lowStockThreshold?: number;
  customFields?: Record<string, any>;
}

// Pharmacy product extends Product
interface PharmacyProduct extends Product {
  drugInteractionCode?: string;
  requiresPrescription: boolean;
  dosageForm?: string;
  strength?: string;
  manufacturer?: string;
  batchNumber?: string;
  expiryDate?: Date;
  prescriptionRequired: boolean;
}

// Restaurant product extends Product
interface RestaurantProduct extends Product {
  ingredients?: string[];
  allergens?: string[];
  calories?: number;
  preparationTime?: number;  // minutes
  category?: 'appetizer' | 'main' | 'dessert' | 'beverage';
}
```

#### Dynamic Schema Evolution
```typescript
// Schema evolution without migrations
class EntityManager {
  async createEntity<T extends BaseEntity>(
    entityType: string,
    data: Partial<T>
  ): Promise<T> {
    // 1. Get current schema
    const schema = await this.getSchema(entityType);

    // 2. Validate data against schema
    this.validate(data, schema);

    // 3. Add metadata
    const entity = {
      ...data,
      id: generateId(),
      createdAt: new Date(),
      updatedAt: new Date(),
      createdBy: this.currentUserId,
      organizationId: this.currentOrganizationId,
      _type: entityType
    };

    // 4. Store in document database (flexible schema)
    await this.collection(entityType).insertOne(entity);

    return entity as T;
  }

  async addCustomField(
    entityType: string,
    field: CustomField
  ): Promise<void> {
    // 1. Add to schema registry
    await this.updateSchema(entityType, {
      customFields: {
        [field.fieldKey]: field
      }
    });

    // 2. Update existing entities with default value
    await this.collection(entityType).updateMany(
      { customFields: { $exists: false } },
      { $set: { customFields: {} } }
    );
  }
}
```

---

## 8. Configuration Management

### Configuration Hierarchy
```
┌─────────────────────────────────────────────┐
│         Global Configuration                │
│    (Default settings for all orgs)          │
├─────────────────────────────────────────────┤
│      Organization Configuration             │
│     (Business type, industry)               │
├─────────────────────────────────────────────┤
│        Branch Configuration                 │
│      (Location-specific settings)           │
├─────────────────────────────────────────────┤
│          Role Configuration                 │
│     (Role-specific customization)           │
└─────────────────────────────────────────────┘
```

### Configuration Schema
```typescript
interface Configuration {
  global: GlobalConfig;
  organization: OrganizationConfig;
  branch?: BranchConfig;
  role?: RoleConfig;
  user?: UserConfig;
}

interface GlobalConfig {
  defaultLanguage: string;
  defaultCurrency: string;
  supportedLanguages: string[];
  supportedCurrencies: string[];
  defaultTheme: ThemeConfig;
}

interface OrganizationConfig {
  businessType: string;
  industry: string;
  terminology: TerminologyConfig;
  modules: ModuleConfig[];
  workflows: WorkflowConfig[];
  policies: PolicyConfig[];
  customFields: CustomField[];
}

interface BranchConfig {
  branchId: string;
  branchName: string;
  location: LocationConfig;
  timezone: string;
  taxRules: TaxRule[];
}

interface RoleConfig {
  roleName: string;
  permissions: Permission[];
  uiConfig: RoleUIConfig;
}

interface UserConfig {
  userId: string;
  preferences: UserPreferences;
  dashboardLayout: DashboardWidget[];
}
```

---

## 9. Customization UI

### Admin Interface for Customization
```typescript
// Terminology customization screen
interface TerminologyCustomizationScreen {
  sections: TerminologySection[];
  preview: {
    entity: string;
    view: 'form' | 'list' | 'detail';
  };
}

interface TerminologySection {
  category: string;
  terms: Array<{
    key: string;
    defaultLabel: string;
    currentLabel: string;
    translations: {
      ar: string;
      en: string;
    };
  }>;
}

// Custom field builder
interface CustomFieldBuilder {
  fieldType: CustomFieldType;
  basicInfo: {
    label: string;
    fieldKey: string;
    helpText?: string;
  };
  validation: {
    required: boolean;
    unique: boolean;
    rules: ValidationRule[];
  };
  uiConfig: UIConfig;
  conditions: ConditionalRule[];
}
```

---

## 10. Best Practices

### Customization Guidelines
1. **Start with Defaults**: Use default configurations, customize only what's needed
2. **Test Customizations**: All customizations should be tested before production
3. **Document Changes**: Maintain documentation of all customizations
4. **Version Control**: All customizations versioned and reversible
5. **Performance Impact**: Consider performance impact of customizations
6. **User Training**: Provide training when significant customizations made

### Performance Considerations
1. **Lazy Loading**: Load customizations only when needed
2. **Caching**: Cache customizations per organization
3. **Indexing**: Index custom fields for searchability
4. **Optimization**: Optimize custom queries

### Security Considerations
1. **Validation**: All customizations validated before saving
2. **Sandboxing**: Extensions run in sandboxed environment
3. **Permissions**: Custom features respect user permissions
4. **Audit Trail**: All customization changes audited

---

## Conclusion

OmniCore's customization architecture enables unprecedented flexibility:

1. **Dynamic Terminology**: Rename everything to match local business language
2. **Custom Fields**: Add business-specific fields without code changes
3. **Workflow Engine**: Configure approval chains and business processes
4. **Policy Engine**: Fine-grained, context-aware access control
5. **UI Customization**: Customize interface, themes, and navigation
6. **Extension System**: Add new features through plugins
7. **Data Flexibility**: Evolve data models without breaking changes

This architecture ensures OmniCore can adapt to ANY business in Iraq and beyond.

**Next Steps**: Proceed to Deliverable #6 - Roles & Policy Engine Design
