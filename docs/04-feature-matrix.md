# OmniCore MENA - Feature Matrix by Business Type

## Overview

This document provides a comprehensive feature matrix showing which modules and features are required, recommended, or optional for each business type in Iraq. Each feature is prioritized (P0/P1/P2), complexity estimated, and customization requirements noted.

---

## Core Platform Features (All Business Types)

### Identity & Authentication
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| User Registration | P0 | Low | Minimal |
| Login (Email/Phone) | P0 | Low | Minimal |
| Multi-Factor Authentication | P1 | Medium | None |
| Password Reset | P0 | Low | Minimal |
| Session Management | P0 | Low | Minimal |
| User Profiles | P0 | Low | Medium (custom fields) |

### Organization & Multi-Tenancy
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Organization Creation | P0 | Low | High (branding) |
| Multi-Location Support | P0 | Medium | High (location names) |
| User Roles & Permissions | P0 | High | High (custom roles) |
| Branch Management | P0 | Medium | High (branch names) |

### Currency & Localization
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| IQD Currency Support | P0 | Low | None |
| Date/Time Formatting | P0 | Low | High (format options) |
| Number Formatting (Arabic) | P0 | Low | None |
| Tax Configuration | P0 | Medium | High (tax rates, rules) |
| Multi-Language Support | P0 | Medium | High (terminology) |

---

## Business Type-Specific Feature Matrix

### 1. Retail Shops

#### Sales & POS
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Barcode Scanning | P0 | Medium | None |
| Quick Sale Interface | P0 | Low | High (button layout) |
| Cash Payment | P0 | Low | Minimal |
| Card Payment | P1 | Medium | High (payment methods) |
| Discount Management | P0 | Medium | High (discount types) |
| Customer Selection | P0 | Low | High (customer fields) |
| Receipt Printing (Arabic) | P0 | Medium | High (receipt template) |
| Return/Refund | P0 | Medium | High (refund policies) |
| Suspended Transactions | P1 | Low | None |
| Split Payments | P2 | High | None |

#### Inventory Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Product Catalog | P0 | Medium | High (categories) |
| Stock Tracking | P0 | Medium | None |
| Low Stock Alerts | P0 | Low | High (thresholds) |
| Expiry Date Tracking | P0 | Medium | High (alert periods) |
| Damage Tracking | P0 | Medium | High (damage types) |
| Barcode Generation | P1 | Medium | None |
| Bulk Import/Export | P1 | Medium | None |

#### Customer Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Customer Database | P0 | Low | High (fields) |
| Customer Credit | P0 | Medium | High (credit terms) |
| Loyalty Points | P1 | High | High (point rules) |
| Purchase History | P0 | Low | None |
| Customer Groups | P1 | Medium | High (group names) |

#### Supplier Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Supplier Database | P0 | Low | High (fields) |
| Purchase Orders | P0 | Medium | High (PO template) |
| Supplier Invoices | P0 | Medium | None |
| Payment Tracking | P0 | Medium | High (payment terms) |

#### Reporting & Analytics
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Daily Sales Report | P0 | Low | High (report template) |
| Inventory Report | P0 | Low | None |
| Profit Analysis | P1 | High | High (cost methods) |
| Customer Report | P1 | Medium | None |
| Tax Report | P0 | Medium | High (tax rules) |

**Retail-Specific Customizations:**
- Renaming: "Sale" → "Invoice" / "Receipt" / "Transaction"
- Cash Register Mode (full-screen POS)
- Grid view for quick item selection
- Iraqi payment methods (cash, local cards)

---

### 2. Wholesale/Distribution

#### Sales & Orders
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Customer Orders | P0 | Medium | High (order workflow) |
| Order Approval | P0 | High | High (approval rules) |
| Multi-Tier Pricing | P0 | High | High (price levels) |
| Minimum Order Quantities | P0 | Medium | High (MOQ rules) |
| Order Status Tracking | P0 | Medium | High (statuses) |
| Order History | P0 | Low | None |

#### Inventory Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Warehouse Locations | P0 | High | High (location names) |
| Stock by Location | P0 | Medium | None |
| Inventory Reservation | P0 | Medium | High (reservation rules) |
| Batch/Lot Tracking | P1 | High | High (batch fields) |
| Stock Transfer | P0 | Medium | None |
| Cycle Counting | P1 | Medium | None |

#### Credit Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Customer Credit Limits | P0 | High | High (credit rules) |
| Credit Terms | P0 | Medium | High (payment terms) |
| Aging Report | P0 | High | None |
| Credit Alerts | P0 | Medium | High (alert rules) |
| Collection Tracking | P1 | Medium | None |

#### Delivery Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Delivery Scheduling | P0 | High | High (delivery windows) |
| Route Optimization | P1 | Very High | High (routing rules) |
| Delivery Tracking | P1 | Medium | High (tracking statuses) |
| Proof of Delivery | P1 | Medium | None |
| Delivery Charges | P0 | Medium | High (pricing rules) |

#### Reporting & Analytics
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Sales by Customer | P0 | Low | None |
| Inventory Turnover | P1 | High | None |
| Route Efficiency | P1 | High | None |
| Customer Profitability | P0 | High | High (cost allocation) |

**Wholesale-Specific Customizations:**
- Renaming: "Sale" → "Order" / "Dispatch"
- Delivery routes and schedules
- Volume-based pricing tiers
- Credit management workflows

---

### 3. Restaurants & Cafes

#### Order Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Table Management | P0 | Medium | High (table layout) |
| Order Taking | P0 | Low | High (order flow) |
| Kitchen Display System | P0 | High | High (kitchen screens) |
| Order Modifications | P0 | Medium | High (modification rules) |
| Combo/Set Meals | P1 | High | High (combo rules) |
| Course Timing | P1 | Medium | High (course logic) |

#### Menu & Recipes
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Menu Management | P0 | Medium | High (menu structure) |
| Recipe Costing | P0 | High | High (costing methods) |
| Ingredient Tracking | P0 | High | High (ingredient units) |
| Nutritional Info | P2 | High | High (nutrition fields) |
| Allergen Tracking | P1 | Medium | High (allergen types) |

#### Kitchen Operations
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Kitchen Display | P0 | High | High (screen layout) |
| Order Queue | P0 | Medium | High (queue priorities) |
| Prep Time Tracking | P1 | Medium | High (prep stations) |
| Kitchen Alerts | P0 | Medium | High (alert types) |

#### Delivery & Takeaway
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Delivery Orders | P0 | Medium | High (delivery zones) |
| Takeaway Management | P0 | Low | High (pickup workflow) |
| Delivery Tracking | P1 | High | High (tracking status) |
| Delivery Fees | P0 | Medium | High (fee structure) |

#### Staff Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Staff Scheduling | P1 | High | High (shift types) |
| Role-Based Access | P0 | High | High (roles) |
| Performance Tracking | P2 | Medium | High (metrics) |

#### Reporting & Analytics
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Daily Sales Report | P0 | Low | High (report template) |
| Menu Item Performance | P0 | High | None |
| Kitchen Efficiency | P1 | High | None |
| Waste Tracking | P1 | Medium | High (waste categories) |
| Customer Satisfaction | P2 | Medium | High (feedback fields) |

**Restaurant-Specific Customizations:**
- Renaming: "Sale" → "Order" / "Ticket"
- Table-based ordering
- Kitchen display integration
- Recipe costing and ingredient tracking

---

### 4. Pharmacies

#### Prescription Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Prescription Entry | P0 | Medium | High (prescription form) |
| Prescription Image Storage | P0 | Medium | None |
| Prescription History | P0 | Low | None |
| Refill Management | P1 | Medium | High (refill rules) |

#### Drug Information
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Drug Database | P0 | High | High (drug fields) |
| Drug Interaction Checking | P0 | Very High | High (interaction rules) |
| Dosage Guidelines | P1 | High | High (dosage fields) |
| Side Effects Database | P1 | High | None |

#### Inventory Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Batch/Lot Tracking | P0 | High | High (batch fields) |
| Expiry Date Management | P0 | High | High (alert periods) |
| Controlled Substances | P0 | Very High | High (controlled drug types) |
| Temperature Tracking | P1 | Medium | High (temperature ranges) |

#### Labeling & Printing
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Medication Labels (Arabic) | P0 | Medium | High (label template) |
| Patient Information | P0 | Low | High (info fields) |
| Usage Instructions (Arabic) | P0 | Medium | High (instruction templates) |

#### Insurance & Billing
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Insurance Verification | P1 | Very High | High (insurance types) |
| Claim Processing | P1 | High | High (claim workflow) |
| Copay Calculation | P0 | Medium | High (copay rules) |
| Patient Billing | P0 | Low | High (billing template) |

#### Compliance & Reporting
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Controlled Substance Logs | P0 | High | High (log format) |
| Ministry of Health Reports | P0 | High | High (report template) |
| Patient Privacy (HIPAA) | P0 | High | None |
| Audit Trails | P0 | Medium | None |

**Pharmacy-Specific Customizations:**
- Renaming: "Sale" → "Dispensation"
- Arabic medication labels
- Drug interaction alerts
- Controlled substance tracking

---

### 5. Warehouses

#### Location Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Warehouse Layout | P0 | High | High (zone/rack/bin structure) |
| Location Assignment | P0 | Medium | High (assignment rules) |
| Location Capacity | P1 | Medium | High (capacity rules) |

#### Receiving
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Receiving Workflow | P0 | High | High (receiving process) |
| Quality Inspection | P0 | Medium | High (QC checklist) |
| Purchase Order Matching | P0 | Medium | High (matching rules) |
| Putaway Instructions | P0 | Medium | High (putaway rules) |

#### Picking & Fulfillment
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Pick Lists | P0 | Medium | High (pick list format) |
| Wave Picking | P1 | High | High (wave rules) |
| Batch Picking | P1 | High | High (batch rules) |
| Pick Validation | P0 | Medium | High (validation rules) |

#### Inventory Tracking
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Real-Time Inventory | P0 | Medium | None |
| Cycle Counting | P0 | Medium | High (counting schedules) |
| Inventory Adjustments | P0 | Medium | High (adjustment reasons) |
| Stock Movements | P0 | Medium | None |

#### Multi-Client Support
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Client Segregation | P0 | High | High (client views) |
| Client Reporting | P0 | High | High (report templates) |
| Billing by Client | P0 | High | High (billing rules) |

#### Reporting & Analytics
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Inventory Reports | P0 | Low | High (report template) |
| Movement Reports | P0 | Low | None |
| Efficiency Metrics | P1 | High | High (metrics) |
| Client SLA Reports | P1 | High | High (SLA definitions) |

**Warehouse-Specific Customizations:**
- Renaming: "Sale" → "Shipment" / "Dispatch"
- Location-based tracking
- Multi-client visibility
- Mobile scanning on warehouse floor

---

### 6. Clinics/Medical

#### Patient Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Patient Registration | P0 | Medium | High (registration form) |
| Patient Demographics | P0 | Low | High (demographic fields) |
| Medical History | P0 | High | High (history sections) |
| Insurance Information | P1 | Medium | High (insurance fields) |

#### Appointments
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Appointment Scheduling | P0 | High | High (schedule types) |
| Appointment Calendar | P0 | Medium | High (calendar view) |
| Wait List Management | P1 | Medium | High (waitlist rules) |
| Recurring Appointments | P1 | Medium | High (recurrence rules) |

#### Clinical Records
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Visit Notes | P0 | Medium | High (note templates) |
| Diagnosis Codes | P1 | High | High (coding system) |
| Treatment Plans | P0 | Medium | High (plan templates) |
| Lab Results | P1 | Medium | High (lab integration) |

#### Prescriptions
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Electronic Prescriptions | P0 | High | High (prescription format) |
| Medication List | P0 | Medium | High (medication database) |
| Prescription History | P0 | Low | None |
| Drug Allergies | P0 | Medium | High (allergy fields) |

#### Billing & Insurance
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Invoice Generation | P0 | Low | High (invoice template) |
| Insurance Claims | P1 | Very High | High (claim workflow) |
| Payment Tracking | P0 | Medium | High (payment methods) |
| Patient Billing | P0 | Low | High (billing rules) |

#### Compliance
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Patient Privacy | P0 | Very High | None |
| Audit Logging | P0 | Medium | None |
| Data Retention | P1 | High | High (retention policies) |

**Clinic-Specific Customizations:**
- Renaming: "Sale" → "Visit" / "Consultation"
- Medical terminology
- HIPAA-compliant storage
- Arabic medical forms

---

### 7. Factories/Manufacturing

#### Production Planning
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Production Scheduling | P0 | Very High | High (scheduling rules) |
| Work Orders | P0 | High | High (work order template) |
| Bill of Materials (BOM) | P0 | Very High | High (BOM structure) |
| Capacity Planning | P1 | Very High | High (capacity rules) |

#### Production Execution
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Production Tracking | P0 | High | High (tracking fields) |
| Quality Control | P0 | High | High (QC checkpoints) |
| Scrap Tracking | P1 | Medium | High (scrap categories) |
| Rework Tracking | P1 | Medium | High (rework reasons) |

#### Inventory Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Raw Material Tracking | P0 | Medium | High (material types) |
| Finished Goods Inventory | P0 | Medium | None |
| Work-in-Progress | P0 | High | High (WIP tracking) |
| Material Requirements Planning | P1 | Very High | High (MRP rules) |

#### Maintenance
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Preventive Maintenance | P1 | High | High (maintenance schedules) |
| Maintenance History | P1 | Medium | None |
| Equipment Tracking | P1 | Medium | High (equipment types) |

#### Reporting & Analytics
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Production Reports | P0 | Medium | High (report template) |
| OEE (Overall Equipment Effectiveness) | P1 | Very High | High (OEE calculations) |
| Cost Analysis | P0 | High | High (costing methods) |
| Yield Reports | P0 | High | None |

**Manufacturing-Specific Customizations:**
- Renaming: "Sale" → "Production Order"
- Production-specific terminology
- Quality control checkpoints
- Material requirements planning

---

### 8. Service Businesses

#### Service Management
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Service Catalog | P0 | Medium | High (service categories) |
| Work Order Creation | P0 | Medium | High (work order template) |
| Service Tracking | P0 | Medium | High (status workflow) |
| Parts Usage | P0 | Medium | High (parts tracking) |

#### Scheduling
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Appointment Scheduling | P0 | High | High (schedule types) |
| Technician Assignment | P0 | High | High (assignment rules) |
| Availability Calendar | P0 | Medium | High (availability types) |
| Travel Time Tracking | P1 | High | High (travel calculations) |

#### Customer Communication
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Customer Notifications | P0 | Medium | High (notification templates) |
| Service Updates | P1 | Medium | High (update workflow) |
| Feedback Collection | P1 | Medium | High (feedback form) |

#### Invoicing
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Service Invoicing | P0 | Medium | High (invoice template) |
| Time Tracking | P0 | High | High (time entry) |
| Parts Billing | P0 | Low | None |
| Recurring Services | P1 | High | High (recurring rules) |

#### Reporting & Analytics
| Feature | Priority | Complexity | Customization |
|---------|----------|------------|---------------|
| Work Order Reports | P0 | Low | High (report template) |
| Technician Performance | P1 | High | High (performance metrics) |
| Service Profitability | P1 | High | High (profitability methods) |
| Customer Satisfaction | P2 | Medium | High (satisfaction metrics) |

**Service Business-Specific Customizations:**
- Renaming: "Sale" → "Service Call" / "Work Order"
- Service-specific terminology
- Technician scheduling
- Time and materials billing

---

## Cross-Cutting Features

### Offline Capabilities (All Business Types)
| Feature | Priority | Complexity | Notes |
|---------|----------|------------|-------|
| Offline Mode | P0 | Very High | Must work without internet |
| Local Data Storage | P0 | High | Encrypted local database |
| Sync When Online | P0 | Medium | Automatic sync |
| Conflict Resolution | P0 | Very High | Smart merge algorithms |
| Queue for Sync | P0 | Medium | Store changes offline |

### Mobile Support (All Business Types)
| Feature | Priority | Complexity | Notes |
|---------|----------|------------|-------|
| Responsive Design | P0 | Low | Mobile-first approach |
| Touch Interface | P0 | Low | Large touch targets |
| Mobile POS | P0 | Medium | Tablet-based POS |
| Mobile Scanning | P1 | Medium | Camera barcode scanning |
| Offline Mobile App | P0 | Very High | Full functionality offline |

### Integrations
| Feature | Priority | Complexity | Notes |
|---------|----------|------------|-------|
| WhatsApp Business API | P1 | High | Customer communication |
| Banking Integration | P2 | Very High | Payment reconciliation |
| Government Tax System | P2 | Very High | Iraq tax reporting |
| SMS Gateway | P1 | Medium | Notifications |
| Payment Processors | P1 | High | Card payments |

### Customization Engine
| Feature | Priority | Complexity | Notes |
|---------|----------|------------|-------|
| Dynamic Field Names | P0 | High | Rename "Sale" to "Invoice" |
| Custom Fields | P0 | High | Add business-specific fields |
| Workflow Configuration | P0 | Very High | Custom approval chains |
| Report Builder | P1 | High | Custom reports |
| UI Customization | P1 | High | Hide/show features |

---

## Priority Level Definitions

### P0 - Critical (Must Have)
- Core functionality for business operations
- Without this feature, business cannot operate effectively
- Required for MVP
- Examples: Sales, Inventory, Customers

### P1 - Important (Should Have)
- Significantly improves efficiency or capabilities
- Highly valued by users
- Target for Phase 2
- Examples: Loyalty Programs, Advanced Reporting

### P2 - Nice to Have (Could Have)
- Nice enhancement but not critical
- Differentiates from competition
- Target for Phase 3
- Examples: AI recommendations, Advanced Analytics

---

## Complexity Level Definitions

### Low
- Simple feature, straightforward implementation
- 1-2 weeks development
- Minimal testing required

### Medium
- Moderate complexity, some integration needed
- 2-4 weeks development
- Standard testing required

### High
- Complex feature, significant development
- 4-8 weeks development
- Extensive testing required

### Very High
- Very complex, platform-level feature
- 8+ weeks development
- Comprehensive testing required

---

## Customization Level Definitions

### None
- Feature is standard, no customization needed

### Minimal
- Minor customization (colors, basic settings)
- Configuration, not development

### Medium
- Moderate customization (field names, labels)
- Some development required

### High
- Significant customization (workflows, business logic)
- Considerable development required

---

## Conclusion

This feature matrix provides a comprehensive view of the requirements across all Iraqi business types. Key insights:

1. **Core Platform**: All businesses need basic platform features (auth, orgs, currency)
2. **Business-Specific Needs**: Each vertical requires specialized features
3. **Customization is Critical**: High customization requirements across all types
4. **Offline First**: Must-have for all business types
5. **Mobile Support**: Essential for field workers and quick transactions

The modular architecture must support:
- Enabling/disabling modules per business type
- Configuring workflows per industry
- Customizing terminology and fields
- Supporting offline-first operations

**Next Steps**: Proceed to Deliverable #5 - Customization & Extension Architecture
