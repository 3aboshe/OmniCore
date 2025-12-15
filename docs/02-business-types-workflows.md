# OmniCore MENA - Iraqi Business Types & Workflows Mapping

## Overview

This document maps the operational workflows of the 8 primary business types in Iraq, identifying their unique processes, pain points, and software requirements. Each business type has distinct needs that OmniCore must accommodate through its customization engine.

---

## 1. Retail Shops (45% of Iraqi businesses)

### Business Profile
- **Size**: 1-10 employees
- **Typical Products**: Groceries, clothing, electronics, household items
- **Operating Hours**: 8 AM - 10 PM, 7 days a week
- **Technology Level**: Low to Medium
- **Common Locations**: Shopping districts, neighborhoods, malls

### Core Workflows

#### Daily Operations Workflow
```
Opening (8:00 AM)
├─ Turn on lights & POS system
├─ Count cash in register
├─ Check yesterday's inventory discrepancies
├─ Review pending orders/deliveries
│
Sales Transactions (8:00 AM - 10:00 PM)
├─ Customer selects items
├─ Scan/barcode or manual entry
├─ Apply discounts (loyalty, seasonal, negotiation)
├─ Accept payment (cash 85%, card 15%)
├─ Print receipt (Arabic)
└─ Update inventory automatically
│
Inventory Management (Throughout day)
├─ Receive deliveries
├─ Check expiry dates (food, cosmetics, medicines)
├─ Update stock levels
├─ Flag low-stock items
│
Closing (10:00 PM)
├─ Count cash
├─ Reconcile POS vs actual sales
├─ Note damaged/expired items
└─ Set alarm system
```

#### Unique Iraqi Retail Practices
1. **Negotiation Culture**: Prices often negotiated, especially for bulk purchases
2. **Credit Sales**: "On account" for regular customers (30-60 day terms)
3. **Cash-Heavy**: 85% transactions in cash, limited card infrastructure
4. **Delivery Requests**: Common for grocery/detergent purchases
5. **Seasonal Patterns**: Increased sales before Eid, Ramadan, back-to-school
6. **Wholesale Transactions**: Selling to other retailers (cash or credit)

#### Key Features Needed
- Fast barcode scanning with fallback to manual entry
- Cash register with IQD handling
- Customer credit/accounts management
- Loyalty points system
- Supplier purchase orders
- Low-stock alerts
- Damage/expired item tracking
- Discount management (percentage, fixed, custom)
- Receipt printing (Arabic)
- Mobile POS capability (tablet/phone)

#### Pain Points
- Manual inventory tracking (Excel/paper)
- No visibility into profit margins per item
- Difficulty tracking customer credit
- Cash reconciliation errors
- Missing expiry date tracking
- No sales trend analysis

---

## 2. Wholesale/Distribution (15% of Iraqi businesses)

### Business Profile
- **Size**: 5-50 employees
- **Typical Products**: Food products, beverages, consumer goods
- **Operating Hours**: 7 AM - 6 PM, 6 days a week
- **Technology Level**: Medium
- **Common Locations**: Industrial areas, near ports/warehouses

### Core Workflows

#### Distribution Workflow
```
Supplier Management
├─ Negotiate prices & terms
├─ Receive goods (pallets/cases)
├─ Quality check & barcode assignment
├─ Update inventory system
└─ Store in warehouse
│
Order Management
├─ Receive retailer orders (phone, WhatsApp, in-person)
├─ Check credit limit & payment history
├─ Reserve stock
├─ Pick items from warehouse
├─ Package & prepare for delivery
└─ Generate invoice
│
Delivery & Payment
├─ Load delivery truck
├─ Dispatch to retailers
├─ Collect payment (cash/check)
└─ Update customer account
│
Financial Reconciliation
├─ Daily sales reconciliation
├─ Supplier payment scheduling
└─ Customer credit tracking
```

#### Unique Iraqi Wholesale Practices
1. **Volume-Based Pricing**: Different prices for different quantities
2. **Credit Terms**: 30-90 day payment terms common
3. **Route-Based Delivery**: Fixed routes on specific days
4. **Minimum Order Quantities**: Enforced per customer tier
5. **Seasonal Buying**: Stockpiling before price increases
6. **Consignment**: Some products sold on consignment basis

#### Key Features Needed
- Multi-tier pricing (retail, wholesale, mega-wholesale)
- Advanced credit management & limits
- Route optimization for delivery
- Warehouse location management
- Purchase order management
- Supplier invoice reconciliation
- Truck fleet management
- Mobile ordering app for retailers
- Inventory reservation system
- Automated reorder points

#### Pain Points
- Manual warehouse picking (paper lists)
- No visibility into stock locations
- Difficulty tracking customer credit
- Route inefficiencies
- No demand forecasting
- Manual invoice generation

---

## 3. Restaurants & Cafes (12% of Iraqi businesses)

### Business Profile
- **Size**: 3-30 employees
- **Types**: Fast food, sit-down restaurants, cafes, bakeries
- **Operating Hours**: 10 AM - 12 AM (varies)
- **Technology Level**: Medium
- **Common Locations**: Commercial districts, tourist areas, residential

### Core Workflows

#### Restaurant Service Workflow
```
Kitchen Preparation
├─ Check inventory (ingredients)
├─ Prep day's special items
├─ Set up serving stations
└─ Brief kitchen staff
│
Order Taking
├─ Customer arrives
├─ Take order (dine-in, takeaway, delivery)
├─ Enter into POS system
├─ Send to kitchen (printed ticket/screen)
│
Kitchen Operations
├─ Receive order tickets
├─ Prepare food (standard recipes)
├─ Track cooking times
├─ Notify servers when ready
│
Service & Payment
├─ Serve food to customer
├─ Monitor satisfaction
├─ Handle modifications/returns
└─ Process payment (cash/card)
│
Delivery Operations
├─ Receive delivery orders (phone/app)
├─ Prepare food
├─ Assign to delivery driver
└─ Track delivery status
```

#### Unique Iraqi Restaurant Practices
1. **Tea Culture**: Free tea service, no tipping culture
2. **Family Style**: Large groups, shared dishes common
3. **Ramadan Adjustments**: Different hours, special menu
4. **Delivery Heavy**: 30-40% of orders for delivery
5. **Catering Services**: Large orders for events
6. **Cash Preference**: 70% cash transactions

#### Key Features Needed
- Table management (available/occupied/reserved)
- Recipe costing & ingredient tracking
- Kitchen display system
- Order modification handling
- Delivery management
- Staff scheduling
- Customer loyalty program
- Inventory by ingredient (not just product)
- Multi-language menu support
- Catering order management

#### Pain Points
- Manual recipe costing
- No inventory-by-ingredient tracking
- Kitchen coordination issues
- No customer history
- Delivery tracking difficulties
- Staff scheduling complexity

---

## 4. Pharmacies (8% of Iraqi businesses)

### Business Profile
- **Size**: 2-15 employees
- **Types**: Retail pharmacy, wholesale pharmacy, hospital pharmacy
- **Operating Hours**: 8 AM - 10 PM (some 24/7)
- **Technology Level**: Medium
- **Common Locations**: Near clinics, hospitals, residential areas

### Core Workflows

#### Pharmacy Operations Workflow
```
Prescription Processing
├─ Receive prescription (doctor's note)
├─ Verify prescription authenticity
├─ Check drug interactions
├─ Verify patient insurance coverage
├─ Dispense medication
├─ Label in Arabic with usage instructions
└─ Counsel patient on usage
│
Inventory Management
├─ Receive pharmaceutical deliveries
├─ Verify batch numbers & expiry dates
├─ Store in appropriate conditions
├─ Track controlled substances
└─ Monitor expiry dates
│
Sales Transactions
├─ Process prescription or OTC sale
├─ Apply insurance copay or cash price
├─ Update inventory
└─ Print receipt
│
Regulatory Compliance
├─ Log controlled substance sales
├─ Report to Ministry of Health
└─ Maintain patient privacy (HIPAA equivalent)
```

#### Unique Iraqi Pharmacy Practices
1. **Prescription Culture**: Doctor's written note required for most meds
2. **Insurance**: Limited, mostly cash-based
3. **Generic Substitution**: Common practice to reduce costs
4. **Batch Tracking**: Critical for recalls
5. **Expiry Critical**: Strict tracking of short-dated items
6. **Patient Counseling**: Required by law in Arabic

#### Key Features Needed
- Prescription image storage & reference
- Drug interaction checking
- Arabic medication labels
- Batch/lot number tracking
- Expiry date alerts
- Insurance processing
- Controlled substance logs
- Supplier management
- Patient history (HIPAA-compliant)
- Ministry of Health reporting

#### Pain Points
- Manual prescription filing
- No drug interaction alerts
- Expiry date tracking challenges
- Manual controlled substance logs
- No insurance integration
- Regulatory reporting complexity

---

## 5. Warehouses (5% of Iraqi businesses)

### Business Profile
- **Size**: 10-100+ employees
- **Types**: Storage facilities, 3PL logistics, distribution centers
- **Operating Hours**: 6 AM - 6 PM
- **Technology Level**: Medium to High
- **Common Locations**: Industrial zones, ports, airports

### Core Workflows

#### Warehouse Operations Workflow
```
Receiving
├─ Receive delivery trucks
├─ Match against purchase orders
├─ Inspect goods quality
├─ Count & verify quantities
├─ Assign storage location
└─ Update inventory system
│
Putaway
├─ Move goods to assigned location
├─ Update location in system
├─ Label location if needed
└─ Confirm putaway completion
│
Order Fulfillment
├─ Receive picking orders
├─ Pick items from locations
├─ Check quantities
├─ Pack items
├─ Generate shipping documents
└─ Stage for shipment
│
Shipping
├─ Load trucks
├─ Generate BOL (Bill of Lading)
├─ Update inventory
└─ Notify customers
```

#### Unique Iraqi Warehouse Practices
1. **Security Focus**: High theft rates, multiple security checkpoints
2. **Manual Processes**: Many still use paper-based systems
3. **Limited Automation**: Most operations manual
4. **Poor Infrastructure**: Inconsistent power, limited forklifts
5. **Documentation Heavy**: Extensive paperwork required
6. **Multi-Client**: Often serve multiple companies

#### Key Features Needed
- Location management (zone/rack/shelf/bin)
- Barcode/RFID tracking
- Receiving & putaway workflows
- Cycle counting
- Multi-client/tenant support
- Security checkpoint logs
- Mobile scanning (Android tablets)
- Integration with ERP systems
- Customs documentation
- Temperature monitoring (for some goods)

#### Pain Points
- No location tracking
- Manual picking processes
- Inaccurate inventory counts
- No visibility to clients
- Paper-based documentation
- Security & access control issues

---

## 6. Clinics/Medical (4% of Iraqi businesses)

### Business Profile
- **Size**: 5-30 employees
- **Types**: General practice, specialists, dental, diagnostic centers
- **Operating Hours**: 9 AM - 2 PM, 5 PM - 9 PM
- **Technology Level**: Low to Medium
- **Common Locations**: Medical districts, hospitals, residential

### Core Workflows

#### Clinical Operations Workflow
```
Patient Management
├─ Patient arrives & checks in
├─ Verify/update patient information
├─ Check insurance eligibility
├─ Collect copay
└─ Update patient record
│
Clinical Consultation
├─ Doctor reviews patient history
├─ Conduct examination
├─ Document findings
├─ Order tests if needed
└─ Provide diagnosis
│
Treatment & Follow-up
├─ Prescribe medication
├─ Schedule follow-up appointment
├─ Provide instructions
└─ Update patient record
│
Administrative
├─ Generate invoices
├─ Process insurance claims
├─ Manage inventory (medicines, supplies)
└─ Schedule staff & resources
```

#### Unique Iraqi Clinic Practices
1. **Appointment Culture**: Walk-ins common, appointments flexible
2. **Family Doctors**: Same doctor for entire family
3. **Paper Records**: Many still use paper charts
4. **Cash-Based**: Limited insurance, mostly out-of-pocket
5. **Prescription Sales**: Many clinics sell medicines directly
6. **Referral System**: Complex referral patterns between specialists

#### Key Features Needed
- Patient registration & demographics
- Appointment scheduling
- Medical records (HIPAA-compliant)
- Prescription management
- Invoice & billing
- Insurance processing
- Lab result tracking
- Arabic medical terminology
- Telemedicine support
- Inventory management (medical supplies)

#### Pain Points
- Paper-based medical records
- No appointment scheduling system
- Manual billing processes
- No insurance verification
- Difficult medical record retrieval
- No patient portal

---

## 7. Factories/Manufacturing (3% of Iraqi businesses)

### Business Profile
- **Size**: 20-500+ employees
- **Types**: Food processing, textiles, construction materials, consumer goods
- **Operating Hours**: 6 AM - 6 PM (some 24/7)
- **Technology Level**: Medium
- **Common Locations**: Industrial zones, near raw materials

### Core Workflows

#### Manufacturing Operations Workflow
```
Production Planning
├─ Receive customer orders
├─ Check inventory (raw materials)
├─ Schedule production runs
├─ Allocate resources
└─ Issue work orders
│
Production Execution
├─ Retrieve raw materials
├─ Begin manufacturing process
├─ Track production metrics
├─ Perform quality checks
└─ Package finished goods
│
Inventory Management
├─ Receive raw materials
├─ Store in appropriate conditions
├─ Track usage & waste
└─ Manage finished goods inventory
│
Quality Control
├─ Incoming material inspection
├─ In-process quality checks
├─ Final product testing
└─ Document quality metrics
```

#### Unique Iraqi Manufacturing Practices
1. **Manual Processes**: Many still labor-intensive
2. **Quality Issues**: Inconsistent quality standards
3. **Maintenance Challenges**: Limited preventive maintenance
4. **Supply Chain**: Unreliable supplier delivery
5. **Power Issues**: Frequent outages affect production
6. **Export Focus**: Many export to neighboring countries

#### Key Features Needed
- Production planning & scheduling
- Work order management
- Bill of Materials (BOM)
- Quality control tracking
- Machine maintenance logs
- Raw material tracking
- Finished goods inventory
- Production reporting
- Waste tracking
- Export documentation

#### Pain Points
- No production planning
- Manual quality tracking
- Inventory inaccuracies
- No maintenance schedules
- Difficult production reporting
- Waste not tracked

---

## 8. Service Businesses (8% of Iraqi businesses)

### Business Profile
- **Size**: 1-50 employees
- **Types**: Repair shops, cleaning services, IT services, consultancy
- **Operating Hours**: 8 AM - 6 PM
- **Technology Level**: Low to Medium
- **Common Locations**: Commercial districts, home-based

### Core Workflows

#### Service Operations Workflow
```
Customer Request
├─ Receive service request (phone, WhatsApp, in-person)
├─ Assess scope of work
├─ Provide estimate
├─ Schedule appointment
└─ Assign technician/staff
│
Service Delivery
├─ Travel to customer location
├─ Perform service
├─ Document work completed
├─ Get customer approval
└─ Collect payment
│
Follow-up
├─ Send invoice
├─ Schedule follow-up if needed
├─ Request feedback
└─ Update customer history
```

#### Unique Iraqi Service Business Practices
1. **Relationship-Based**: Strong emphasis on personal relationships
2. **Cash Transactions**: Prefer cash payments
3. **Flexible Scheduling**: Appointment times often change
4. **Referral Culture**: New customers from referrals
5. **Trust Important**: Building trust over time
6. **Home Services**: Many services provided at customer location

#### Key Features Needed
- Customer database
- Service catalog & pricing
- Appointment scheduling
- Technician assignment
- Work order tracking
- Invoice generation
- Customer communication logs
- Payment tracking
- Referral tracking
- Mobile app for technicians

#### Pain Points
- Manual appointment books
- No customer history
- Difficult to track work orders
- Manual invoicing
- No follow-up system
- Lost referrals

---

## Cross-Business Common Workflows

### All Iraqi Businesses Share These Workflows

#### 1. Financial Management
- Daily cash counting
- Bank deposits
- Expense tracking
- Tax calculations
- Financial reporting

#### 2. Customer/Client Management
- Contact information
- Purchase/service history
- Credit management
- Loyalty programs
- Communication logs

#### 3. Supplier/Vendor Management
- Contact information
- Purchase history
- Payment terms
- Performance metrics
- Contract management

#### 4. Reporting & Analytics
- Sales reports
- Profitability analysis
- Inventory reports
- Customer analytics
- Tax reports

#### 5. Compliance & Documentation
- Tax compliance
- Invoice generation
- Receipt printing
- Record keeping
- Audit trails

---

## Key Design Implications for OmniCore

### 1. Modular Architecture Required
- Each business type needs different modules enabled
- Must support enabling/disabling features
- Industry-specific workflows must be configurable

### 2. Arabic-First Design Critical
- All interfaces must be Arabic-first
- Iraqi business terminology must be native
- RTL layout required
- Arabic receipt/invoice printing essential

### 3. Offline Capability Essential
- Power outages common
- Internet unstable
- Must work completely offline
- Sync when connection available

### 4. IQD Currency Integration
- Iraqi Dinar primary currency
- Handle large numbers (dinar values)
- Proper formatting
- Support for price negotiations

### 5. Mobile-First Approach
- Many users primarily use mobile
- Tablets common for POS
- Phone cameras for barcode scanning
- Offline mobile apps critical

### 6. Customization Engine Required
- Dynamic field names (rename "Sale" to "Invoice")
- Custom workflows per industry
- Custom reports
- Custom validation rules
- Configurable approval chains

### 7. Integration Capabilities
- WhatsApp integration (customer communication)
- Bank integration (payments)
- Government systems (tax reporting)
- Third-party logistics
- Payment processors

---

## Conclusion

Each Iraqi business type has unique operational workflows, but common themes emerge:
- Offline-first architecture
- Arabic language support
- IQD currency handling
- Mobile accessibility
- Customization flexibility

OmniCore's success depends on supporting these diverse workflows through a highly configurable, modular platform that adapts to each business type's specific needs while maintaining a unified, Arabic-first user experience.

**Next Steps**: Proceed to Deliverable #3 - User Personas (Iraqi-focused)
