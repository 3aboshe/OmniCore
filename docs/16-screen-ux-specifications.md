# OmniCore MENA - Screen-by-Screen UX Specifications

## Executive Summary

This document provides comprehensive UX specifications for all screens in OmniCore MENA, covering user flows, layouts, interactions, data requirements, and business logic. Each screen is designed with Arabic-first principles, offline capabilities, and Iraqi business workflows in mind.

**Key UX Principles:**
- **Task-Oriented**: Screens optimized for completing business tasks efficiently
- **Offline-First**: Full functionality without internet connection
- **Arabic-Native**: All text, layouts, and interactions designed for Arabic
- **Role-Based**: UI adapts based on user permissions and business type
- **Data Dense**: Efficient display of critical business information
- **Quick Actions**: Common tasks accessible within 2-3 taps
- **Clear Hierarchy**: Important information visually prioritized

---

## 1. Authentication Flow

### 1.1 Splash Screen

**Purpose**: App initialization, loading credentials, checking for updates

**Layout**:
```
┌─────────────────────────────────┐
│                                 │
│         [LOGO]                  │
│      OmniCore MENA              │
│                                 │
│     ┌──────────────┐           │
│     │  Loading     │           │
│     │     ▓▓▓▓▓     │           │
│     └──────────────┘           │
│                                 │
│     "نظام التشغيل المتكامل"      │
│                                 │
│                                 │
│  [Version 1.0.0]                │
└─────────────────────────────────┘
```

**User Flow**:
1. App launches → Check stored credentials
2. If valid → Navigate to Dashboard
3. If invalid → Navigate to Login
4. If update available → Show update dialog

**Offline Behavior**:
- Loads cached organization list
- Checks local database integrity
- Shows cached data if available

**Error States**:
- Update required → Modal with update button
- Database corruption → Recovery dialog
- No cached data → Continue to login

---

### 1.2 Login Screen

**Purpose**: Authenticate user with email/phone and password

**Layout**:
```
┌─────────────────────────────────┐
│  ← تسجيل الدخول                │
│                                 │
│     ┌──────────────┐           │
│     │  [LOGO]      │           │
│     └──────────────┘           │
│                                 │
│  ═══ اختر المنظمة ═══           │
│  ┌─────────────────────────┐   │
│  │ 🏢 الشركة الأم        │   │
│  └─────────────────────────┘   │
│                                 │
│  📧 البريد الإلكتروني           │
│  ┌─────────────────────────┐   │
│  │ ahmad@company.iq       │   │
│  └─────────────────────────┘   │
│                                 │
│  🔒 كلمة المرور                 │
│  ┌─────────────────────────┐   │
│  │ *********             │   │
│  └─────────────────────────┘   │
│                                 │
│  ☐ تذكرني                      │
│                                 │
│  ┌─────────────────────────┐   │
│  │     تسجيل الدخول       │   │
│  └─────────────────────────┘   │
│                                 │
│  "ليس لديك حساب؟ إنشاء حساب"    │
│                                 │
│  [تحديث كلمة المرور]            │
└─────────────────────────────────┘
```

**Data Requirements**:
- Email/Phone (required)
- Password (required, min 8 chars)
- Organization selection (if user has multiple)

**Validation Rules**:
- Email: Valid email format OR Iraqi phone (+964)
- Password: Min 8 characters
- Organization: Must be selected if user has multiple

**Offline Behavior**:
- Validate against cached credentials
- Queue login for when network available
- Show offline indicator

**Error States**:
- Invalid credentials → "بيانات الدخول غير صحيحة"
- Network error → "تحقق من الاتصال"
- Wrong organization → "اختر المنظمة الصحيحة"

**User Actions**:
- Text input with Arabic keyboard
- Organization dropdown (searchable)
- Login button (primary)
- "Forgot Password" link
- "Create Account" link

---

### 1.3 Organization Selection Screen

**Purpose**: Choose organization when user has multiple

**Layout**:
```
┌─────────────────────────────────┐
│  ← اختر المنظمة                │
│                                 │
│  🔍 البحث في المنظمات          │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🏢 الشركة الأم         │   │
│  │    أربيل، Kurdistan    │   │
│  │    150 موظف           │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🏬 فرع بغداد           │   │
│  │    بغداد، الكرادة      │   │
│  │    50 موظف             │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🏪 فرع البصرة          │   │
│  │    البصرة، المعقل       │   │
│  │    30 موظف             │   │
│  └─────────────────────────┘   │
│                                 │
│  [+ إضافة منظمة جديدة]          │
└─────────────────────────────────┘
```

**Data Display**:
- Organization name (Arabic)
- Branch/location
- Employee count
- Business type icon

**Offline Behavior**:
- Show cached organization list
- Disable "Add Organization" if offline

---

## 2. Main Navigation

### 2.1 Dashboard/Home Screen

**Purpose**: Overview of business metrics and quick actions

**Layout**:
```
┌─────────────────────────────────┐
│  ☰  مرحباً أحمد  |  🏢 الشركة الأم │
│                                 │
│  ═══ المبيعات اليوم ═══          │
│  ┌────────┐  ┌────────┐        │
│  │💰المبيعات│  │📊عدد الفواتير│      │
│  │ 150,000│  │    25     │      │
│  │ د.ع   │  └────────┘        │
│  └────────┘                   │
│                                 │
│  ═══ المخزون ═══               │
│  ⚠️ 5 منتجات قريبة الانتهاء    │
│  ✓ 145 منتج متوفر             │
│                                 │
│  ═══ المبيعات السريعة ═══       │
│  ┌─────────────────────────┐   │
│  │     [+] فاتورة جديدة    │   │
│  └─────────────────────────┘   │
│                                 │
│  ═══ الإجراءات السريعة ═══     │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐     │
│  │👥 │ │📦 │ │📋 │ │📈 │     │
│  │عملاء│ │منتجات│ │فواتير│ │تقارير│   │
│  └───┘ └───┘ └───┘ └───┘     │
│                                 │
│  ═══ آخر العمليات ═══          │
│  • فاتورة #1234 - 50,000 د.ع  │
│  • عميل جديد: فاطمة علي        │
│  • استلام دفعة: 75,000 د.ع    │
└─────────────────────────────────┘
```

**Data Requirements** (cached):
- Today's sales total
- Today's invoice count
- Low stock alerts
- Recent transactions (last 10)

**Offline Behavior**:
- Show cached metrics with "آخر تحديث" timestamp
- Quick actions work offline
- Sync indicator shows pending changes

**Refresh Behavior**:
- Pull to refresh → Fetch latest data
- Auto-refresh every 5 minutes when online
- Manual sync button

**Business Type Adaptation**:
- **Retail**: POS button prominent
- **Restaurant**: Table management
- **Pharmacy**: Prescription alerts
- **Clinic**: Appointment queue

---

### 2.2 Navigation Menu

**Purpose**: Access all app sections

**Layout**:
```
┌─────────────────────────────────┐
│  ✕      القائمة الرئيسية        │
│                                 │
│  👤 أحمد محمد                   │
│     ahmad@company.iq           │
│     🏢 الشركة الأم             │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🏠 لوحة التحكم         │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 👥 العملاء             │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 📦 المنتجات            │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 💰 المبيعات            │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 📋 الفواتير            │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 📊 التقارير            │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ ⚙️ الإعدادات            │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🔄 مزامنة              │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 🚪 تسجيل الخروج        │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

**Permissions-Based Menu**:
- Items hidden if user lacks permission
- Disabled items shown in different color

---

## 3. Customer Management

### 3.1 Customer List Screen

**Purpose**: View, search, and manage customers

**Layout**:
```
┌─────────────────────────────────┐
│  ← العملاء (245)       [+][🔍]  │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🔍 البحث بالاسم أو الهاتف │ │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ filter ▼  sort ▼        │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 👤 أحمد محمد           │   │
│  │    7701234567          │   │
│  │    Baghdad, Karrada    │   │
│  │    💳 150,000 د.ع     │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 👤 فاطمة علي           │   │
│  │    fatima@email.com    │   │
│  │    Basra, Al-Maqal     │   │
│  │    💳 75,000 د.ع      │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 👤 علي حسن             │   │
│  │    7719876543          │   │
│  │    Erbil, Ankawa       │   │
│  │    💳 0 د.ع           │   │
│  └─────────────────────────┘   │
│                                 │
│  [+] إضافة عميل جديد           │
└─────────────────────────────────┘
```

**Features**:
- Search bar (filters as user types)
- Filter dropdown (type, city, credit status)
- Sort dropdown (name, date, balance)
- Infinite scroll (load more on scroll)

**Data Display**:
- Avatar with first letter
- Name (Arabic, large)
- Contact (phone/email, smaller)
- Location (city/district)
- Balance (color-coded: green=positive, red=negative)

**Offline Behavior**:
- Show cached customer list
- Search works on cached data
- Quick add available (queued for sync)

**Empty State**:
```
┌─────────────────────────────────┐
│                                 │
│          👥                    │
│                                 │
│     لا يوجد عملاء              │
│                                 │
│  [+] إضافة أول عميل            │
└─────────────────────────────────┘
```

**Error State**:
```
┌─────────────────────────────────┐
│                                 │
│          ⚠️                     │
│                                 │
│   خطأ في تحميل العملاء          │
│                                 │
│    [🔄 إعادة المحاولة]         │
└─────────────────────────────────┘
```

---

### 3.2 Customer Details Screen

**Purpose**: View full customer information and history

**Layout**:
```
┌─────────────────────────────────┐
│  ← أحمد محمد          [✕][📞]  │
│                                 │
│  ┌─────────────────────────┐   │
│  │       👤                │   │
│  │                        │   │
│  │     أحمد محمد          │   │
│  │                        │   │
│  │  📧 ahmad@email.com    │   │
│  │  📱 7701234567         │   │
│  │  📍 بغداد، الكرادة     │   │
│  │                        │   │
│  │  💳 الرصيد: 150,000   │   │
│  └─────────────────────────┘   │
│                                 │
│  ═══ معلومات إضافية ═══        │
│  📅 تاريخ التسجيل: 2024/01/15   │
│  🏷️ النوع: عميل منتظم          │
│  💳 حد الائتمان: 500,000 د.ع  │
│                                 │
│  ═══ الإجراءات ═══             │
│  ┌──────┐ ┌──────┐ ┌──────┐   │
│  │ ✏️ │ │ 📋 │ │ 🗑️ │   │
│  │تعديل│ │فاتورة│ │حذف  │   │
│  └──────┘ └──────┘ └──────┘   │
│                                 │
│  ═══ آخر العمليات ═══          │
│  • فاتورة #1234 - 50,000 د.ع   │
│    2024/12/10                   │
│  • دفعة - 25,000 د.ع          │
│    2024/12/08                   │
│  • فاتورة #1230 - 75,000 د.ع   │
│    2024/12/01                   │
│                                 │
│  [عرض جميع العمليات]           │
└─────────────────────────────────┘
```

**Actions**:
- Edit button → Edit Customer form
- Call button → Dial phone
- Invoice button → Create invoice
- Delete button → Confirmation dialog

---

### 3.3 Add/Edit Customer Screen

**Purpose**: Create or modify customer data

**Layout**:
```
┌─────────────────────────────────┐
│  ← إضافة عميل جديد   [💾 حفظ]  │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📷 [أضف صورة]          │   │
│  └─────────────────────────┘   │
│                                 │
│  * اسم العميل                   │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  └─────────────────────────┘   │
│                                 │
│  رقم الهاتف                     │
│  ┌─────────────────────────┐   │
│  │ +964 770 123 4567      │   │
│  └─────────────────────────┘   │
│                                 │
│  البريد الإلكتروني              │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  └─────────────────────────┘   │
│                                 │
│  العنوان                        │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  │  3 أسطر                 │   │
│  └─────────────────────────┘   │
│                                 │
│  نوع العميل                     │
│  ┌─────────────────────────┐   │
│  │ ▼ منتظم                │   │
│  └─────────────────────────┘   │
│                                 │
│  حد الائتمان (د.ع)             │
│  ┌─────────────────────────┐   │
│  │ 0                      │   │
│  └─────────────────────────┘   │
│                                 │
│  ملاحظات                        │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  │  3 أسطر                 │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

**Validation Rules**:
- Name: Required, min 2 chars
- Phone: Iraqi format (+964) OR 10 digits
- Email: Optional, valid format if provided
- Address: Optional
- Customer type: Required
- Credit limit: Optional, numeric, >= 0

**Offline Behavior**:
- Save locally immediately
- Queue for sync
- Show pending status

---

## 4. Product Management

### 4.1 Product List Screen

**Purpose**: View and manage products inventory

**Layout**:
```
┌─────────────────────────────────┐
│  ← المنتجات (1,234)   [+][🔍]   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🔍 البحث باسم المنتج     │ │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ filter ▼  sort ▼        │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 حليب المراعي 1L     │   │
│  │ كود: PRD-001           │   │
│  │ المخزون: 150 وحدة      │   │
│  │ السعر: 2,500 د.ع       │   │
│  │ ⚠️ كميته منخفضة        │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 زيت عباد الشمس 2L   │   │
│  │ كود: PRD-002           │   │
│  │ المخزون: 45 وحدة       │   │
│  │ السعر: 8,000 د.ع       │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 أرز الحبة الطيبة 5KG│   │
│  │ كود: PRD-003           │   │
│  │ المخزون: 200 وحدة      │   │
│  │ السعر: 45,000 د.ع      │   │
│  └─────────────────────────┘   │
│                                 │
│  [+] إضافة منتج جديد            │
└─────────────────────────────────┘
```

**Features**:
- Search and filter
- Sort by name, code, stock, price
- Stock level indicators (low stock warning)
- Barcode scanner (if device supports)

---

### 4.2 Product Details Screen

**Purpose**: View product information and stock

**Layout**:
```
┌─────────────────────────────────┐
│  ← حليب المراعة 1L    [✕][📊]  │
│                                 │
│  ┌─────────────────────────┐   │
│  │    📷 صورة المنتج       │   │
│  └─────────────────────────┘   │
│                                 │
│  كود المنتج: PRD-001           │
│                                 │
│  ┌─────────────────────────┐   │
│  │ ✅ متوفر               │   │
│  │                        │   │
│  │ المخزون: 150 وحدة      │   │
│  │ الحد الأدنى: 20 وحدة   │   │
│  └─────────────────────────┘   │
│                                 │
│  ═══ الأسعار ═══               │
│  💰 سعر البيع: 2,500 د.ع      │
│  💸 سعر التكلفة: 1,800 د.ع    │
│  📊 هامش الربح: 28%           │
│                                 │
│  ═══ تفاصيل المخزون ═══       │
│  📦 الموقع: المخزن الرئيسي    │
│  📅 آخر تحديث: 2024/12/10     │
│  📦 الكمية المطلوبة: 100      │ (if low stock)
│                                 │
│  ═══ الإجراءات ═══             │
│  ┌──────┐ ┌──────┐ ┌──────┐   │
│  │ ✏️ │ │ ➕ │ │ 🗑️ │   │
│  │تعديل│ │إضافة│ │حذف  │   │
│  └──────┘ └──────┘ └──────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📊 تاريخ المخزون        │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📷 رمز الاستجابة       │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

---

### 4.3 Add/Edit Product Screen

**Purpose**: Create or modify product

**Layout**:
```
┌─────────────────────────────────┐
│  ← إضافة منتج جديد    [💾 حفظ]  │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📷 [التقاط صورة]       │   │
│  └─────────────────────────┘   │
│                                 │
│  * اسم المنتج                    │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  └─────────────────────────┘   │
│                                 │
│  كود المنتج                     │
│  ┌─────────────────────────┐   │
│  │ PRD-001 (تلقائي)       │   │
│  └─────────────────────────┘   │
│                                 │
│  الفئة                          │
│  ┌─────────────────────────┐   │
│  │ ▼ ألبان                │   │
│  └─────────────────────────┘   │
│                                 │
│  سعر التكلفة (د.ع)             │
│  ┌─────────────────────────┐   │
│  │ 0                      │   │
│  └─────────────────────────┘   │
│                                 │
│  سعر البيع (د.ع)                │
│  ┌─────────────────────────┐   │
│  │ 0                      │   │
│  └─────────────────────────┘   │
│                                 │
│  الكمية الابتدائية              │
│  ┌─────────────────────────┐   │
│  │ 0                      │   │
│  └─────────────────────────┘   │
│                                 │
│  الحد الأدنى للمخزون            │
│  ┌─────────────────────────┐   │
│  │ 10                     │   │
│  └─────────────────────────┘   │
│                                 │
│  الوصف                         │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  │  3 أسطر                 │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

---

## 5. Sales & Invoicing

### 5.1 Invoice Creation Screen

**Purpose**: Create new invoice/sale

**Layout**:
```
┌─────────────────────────────────┐
│  ← فاتورة جديدة    [💾 حفظ]     │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 👤 العميل: أحمد محمد   │ ▼││
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ [+ إضافة منتجات]       │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 حليب المراعي 1L     │   │
│  │ الكمية: [2] [+][-]     │   │
│  │ السعر: 2,500 × 2       │   │
│  │ المجموع: 5,000 د.ع     │   │
│  │ [🗑️]                  │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 زيت عباد 2L         │   │
│  │ الكمية: [1] [+][-]     │   │
│  │ السعر: 8,000 × 1       │   │
│  │ المجموع: 8,000 د.ع     │   │
│  │ [🗑️]                  │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ Subtotal: 13,000       │   │
│  │ ضريبة (15%): 1,950     │   │
│  │                        │   │
│  │ 💰 الإجمالي: 14,950   │   │
│  └─────────────────────────┘   │
│                                 │
│  طريقة الدفع                    │
│  ┌─────────────────────────┐   │
│  │ ○ نقدي  ○ بطاقة  ○آجل │   │
│  └─────────────────────────┘   │
│                                 │
│  ملاحظات                        │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

**Features**:
- Customer selector with search
- Product search/add
- Quantity adjustment (+/- buttons)
- Real-time total calculation
- Tax calculation (15% for Iraq)
- Payment method selection
- Save as draft option

**Business Logic**:
- Check inventory before adding
- Prevent negative quantities
- Calculate discounts if applicable
- Apply tax based on organization settings

---

### 5.2 Invoice List Screen

**Purpose**: View and manage invoices

**Layout**:
```
┌─────────────────────────────────┐
│  ← الفواتير (89)       [+][🔍]   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🔍 البحث برقم الفاتورة  │ │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ filter ▼  sort ▼        │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ فاتورة #001234         │   │
│  │ 👤 أحمد محمد           │   │
│  │ 📅 2024/12/14         │   │
│  │ 💰 150,000 د.ع        │   │
│  │ ✅ مدفوعة              │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ فاتورة #001235         │   │
│  │ 👤 فاطمة علي           │   │
│  │ 📅 2024/12/14         │   │
│  │ 💰 75,000 د.ع         │   │
│  │ ⏳ معلقة               │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ فاتورة #001236         │   │
│  │ 👤 علي حسن             │   │
│  │ 📅 2024/12/13         │   │
│  │ 💰 200,000 د.ع        │   │
│  │ ⚠️ متأخرة              │   │
│  └─────────────────────────┘   │
│                                 │
│  [+] إنشاء فاتورة جديدة          │
└─────────────────────────────────┘
```

**Filter Options**:
- Date range
- Status (paid, pending, overdue)
- Customer
- Amount range

**Status Indicators**:
- ✅ Paid (green)
- ⏳ Pending (orange)
- ⚠️ Overdue (red)
- 📄 Draft (gray)

---

### 5.3 Quick Sale Screen (POS)

**Purpose**: Fast checkout for retail

**Layout**:
```
┌─────────────────────────────────┐
│  ☰      نقطة البيع              │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🔍 مسح أو بحث           │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 حليب المراعة        │   │
│  │ الكمية: 2              │   │
│  │ السعر: 2,500 د.ع       │   │
│  │ المجموع: 5,000 د.ع     │   │
│  │ [-][+] [حذف]           │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 زيت عباد            │   │
│  │ الكمية: 1              │   │
│  │ السعر: 8,000 د.ع       │   │
│  │ المجموع: 8,000 د.ع     │   │
│  │ [-][+] [حذف]           │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ Subtotal: 13,000       │   │
│  │ ضريبة: 1,950           │   │
│  │                        │   │
│  │ TOTAL: 14,950 د.ع     │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌──────┐ ┌──────┐ ┌──────┐   │
│  │💰نقدي│ │💳بطاقة│ │💵آجل │   │
│  └──────┘ └──────┘ └──────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │   [💾 إتمام البيع]     │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

**Features**:
- Barcode scanner integration
- Product search with suggestions
- Quick quantity buttons (1, 2, 5, 10)
- Fast payment methods
- Print receipt option

---

## 6. Inventory Management

### 6.1 Stock Levels Screen

**Purpose**: Monitor inventory levels

**Layout**:
```
┌─────────────────────────────────┐
│  ← مستويات المخزون             │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 🔍 بحث في المنتجات      │ │
│  └─────────────────────────┘   │
│                                 │
│  ═══ تنبيهات المخزون ═══        │
│  ┌─────────────────────────┐   │
│  │ ⚠️ 5 منتجات قريبة النفاد│ │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 حليب المراعة 1L     │   │
│  │ المخزون: 15 وحدة       │   │
│  │ الحد الأدنى: 20        │   │
│  │ ━━━━━━━━●━━━━━━━━━ 25%   │   │
│  │ [طلب شراء] [تحديث]     │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 زيت عباد الشمس 2L   │   │
│  │ المخزون: 45 وحدة       │   │
│  │ الحد الأدنى: 30        │   │
│  │ ━━━━━━━━━━━━●━━━━ 60%   │   │
│  │ [طلب شراء] [تحديث]     │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 أرز الحبة الطيبة    │   │
│  │ المخزون: 200 وحدة      │   │
│  │ الحد الأدنى: 50        │   │
│  │ ━━━━━━━━━━━━━━━●━━ 80%  │   │
│  │             [تحديث]     │   │
│  └─────────────────────────┘   │
│                                 │
│  [طلب شراء تلقائي]              │
└─────────────────────────────────┘
```

**Visual Indicators**:
- Progress bar showing stock level
- Color coding (red < 25%, orange 25-50%, green > 50%)
- Action buttons based on stock level

---

### 6.2 Stock Movement Screen

**Purpose**: Track inventory movements

**Layout**:
```
┌─────────────────────────────────┐
│  ← حركة المخزون                 │
│                                 │
│  ┌─────────────────────────┐   │
│  │ من: 2024/12/01  إلى: اليوم││
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 حليب المراعة 1L     │   │
│  │   ↓ 50 وحدة           │   │
│  │  _reason: بيع         │   │
│  │   📅 2024/12/14 14:30 │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 حليب المراعة 1L     │   │
│  │   ↑ 100 وحدة          │   │
│  │   reason: شراء         │   │
│  │   📅 2024/12/13 10:15 │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 زيت عباد الشمس 2L   │   │
│  │   ↓ 20 وحدة           │   │
│  │   reason: بيع         │   │
│  │   📅 2024/12/13 16:45 │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📦 زيت عباد الشمس 2L   │   │
│  │   ↑ 50 وحدة           │   │
│  │   reason: مرتجع       │   │
│  │   📅 2024/12/12 11:20 │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

**Filter Options**:
- Date range
- Product
- Movement type (in, out, adjustment)
- Reason (sale, purchase, return, adjustment)

---

## 7. Reports

### 7.1 Sales Report Screen

**Purpose**: View sales analytics

**Layout**:
```
┌─────────────────────────────────┐
│  ← تقرير المبيعات               │
│                                 │
│  ┌─────────────────────────┐   │
│  │ الفترة: ديسمبر 2024    │ ▼││
│  └─────────────────────────┘   │
│                                 │
│  ═══ الملخص ═══                │
│  ┌──────┐ ┌──────┐ ┌──────┐   │
│  │💰المبيعات│ │📊عدد │ │💵المتوسط│   │
│  │5,250,000│ │ الفواتير│ │ 52,500 │   │
│  │ د.ع  │ │  100  │ │ د.ع  │   │
│  └──────┘ └──────┘ └──────┘   │
│                                 │
│  ═══ الرسم البياني ═══          │
│  ┌─────────────────────────┐   │
│  │     [📊 مخطط خطي]        │   │
│  │   يعرض المبيعات اليومية  │   │
│  │   في الفترة المحددة      │   │
│  └─────────────────────────┘   │
│                                 │
│  ═══ أفضل المنتجات ═══         │
│  1. حليب المراعة 1L - 450 وحدة │
│  2. زيت عباد 2L - 320 وحدة     │
│  3. أرز الحبة 5KG - 180 وحدة   │
│                                 │
│  ═══ المبيعات حسب المدينة ═══   │
│  بغداد: 60% (3,150,000 د.ع)    │
│  أربيل: 25% (1,312,500 د.ع)    │
│  البصرة: 15% (787,500 د.ع)     │
│                                 │
│  [📥 تصدير PDF] [📊 تقرير مفصل] │
└─────────────────────────────────┘
```

**Features**:
- Date range picker
- Interactive chart
- Top products list
- Geographic breakdown
- Export to PDF

---

## 8. Settings

### 8.1 Settings Screen

**Purpose**: Configure app preferences

**Layout**:
```
┌─────────────────────────────────┐
│  ← الإعدادات                    │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 👤 الملف الشخصي         │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 🏢 المنظمة والفروع      │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 🔔 الإشعارات            │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 🎨 المظهر               │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 🌐 اللغة والمنطقة       │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 💾 النسخ الاحتياطي      │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 📱 المزامنة             │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 🔐 الأمان               │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ ℹ️ حول التطبيق          │ >│
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 🚪 تسجيل الخروج        │   │
│  └─────────────────────────┘   │
│                                 │
│  الإصدار 1.0.0 (123)           │
└─────────────────────────────────┘
```

---

### 8.2 Organization Settings Screen

**Purpose**: Manage organization details

**Layout**:
```
┌─────────────────────────────────┐
│  ← إعدادات المنظمة              │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📷 شعار الشركة          │   │
│  └─────────────────────────┘   │
│                                 │
│  اسم المنظمة                     │
│  ┌─────────────────────────┐   │
│  │ الشركة الأم             │   │
│  └─────────────────────────┘   │
│                                 │
│  نوع النشاط                     │
│  ┌─────────────────────────┐   │
│  │ ▼ تجارة التجزئة        │   │
│  └─────────────────────────┘   │
│                                 │
│  العنوان                        │
│  ┌─────────────────────────┐   │
│  │ أربيل، كوردستان        │   │
│  └─────────────────────────┘   │
│                                 │
│  رقم الهاتف                     │
│  ┌─────────────────────────┐   │
│  │ +964 770 123 4567      │   │
│  └─────────────────────────┘   │
│                                 │
│  البريد الإلكتروني              │
│  ┌─────────────────────────┐   │
│  │ info@company.iq        │   │
│  └─────────────────────────┘   │
│                                 │
│  ضريبة القيمة المضافة (%)        │
│  ┌─────────────────────────┐   │
│  │ 15                     │   │
│  └─────────────────────────┘   │
│                                 │
│  العملة                         │
│  ┌─────────────────────────┐   │
│  │ ▼ دينار عراقي (IQD)     │   │
│  └─────────────────────────┘   │
│                                 │
│  [💾 حفظ التغييرات]             │
│                                 │
│  ═══ الفروع ═══                 │
│  ┌─────────────────────────┐   │
│  │ 🏬 فرع بغداد           │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 🏪 فرع البصرة          │   │
│  └─────────────────────────┘   │
│                                 │
│  [+] إضافة فرع جديد             │
└─────────────────────────────────┘
```

---

## 9. Sync Status

### 9.1 Sync Status Screen

**Purpose**: Monitor synchronization

**Layout**:
```
┌─────────────────────────────────┐
│  ← حالة المزامنة                │
│                                 │
│  ┌─────────────────────────┐   │
│  │ ☁️ الحالة: متصل         │   │
│  │ ⏱️ آخر مزامنة: قبل 5 دقائق││
│  └─────────────────────────┘   │
│                                 │
│  ═══ العمليات المعلقة ═══       │
│  ┌─────────────────────────┐   │
│  │ 👤 إضافة عميل: فاطمة    │   │
│  │ ⏳ في الانتظار          │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 📦 تحديث منتج: حليب     │   │
│  │ ⏳ في الانتظار          │   │
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │ 📋 فاتورة #001237      │   │
│  │ ⏳ في الانتظار          │   │
│  └─────────────────────────┘   │
│                                 │
│  المجموع: 3 عمليات             │
│                                 │
│  ┌─────────────────────────┐   │
│  │     [🔄 مزامنة الآن]    │   │
│  └─────────────────────────┘   │
│                                 │
│  ═══ التنازع ═══                │
│  ┌─────────────────────────┐   │
│  │ ⚠️ 1 تعارض             │   │
│  │                        │   │
│  │ فاتورة #001230         │   │
│  │ [عرض]                  │   │
│  └─────────────────────────┘   │
│                                 │
│  ═══ الإعدادات ═══              │
│  ☑️ مزامنة تلقائية             │
│  ☑️ مزامنة عبر Wi-Fi فقط        │
│  ☑️ مزامنة أثناء الشحن         │
│                                 │
│  [⚙️ إعدادات متقدمة]           │
└─────────────────────────────────┘
```

**Offline Indicator**:
```
┌─────────────────────────────────┐
│  📴 الوضع دون اتصال            │
│  جميع العمليات محفوظة محلياً    │
│                                 │
│  📶 سيتم المزامنة عند الاتصال  │
└─────────────────────────────────┘
```

---

## 10. Error States

### 10.1 Network Error

**Layout**:
```
┌─────────────────────────────────┐
│                                 │
│          📶                     │
│                                 │
│     لا يوجد اتصال             │
│                                 │
│  تحقق من اتصال الإنترنت        │
│  أو جرب مرة أخرى               │
│                                 │
│  ┌─────────────────────────┐   │
│  │     [🔄 إعادة المحاولة]  │   │
│  └─────────────────────────┘   │
│                                 │
│  يمكنك المتابعة في الوضع        │
│  دون اتصال                     │
└─────────────────────────────────┘
```

### 10.2 Data Not Found

**Layout**:
```
┌─────────────────────────────────┐
│                                 │
│          📭                    │
│                                 │
│       لا توجد بيانات            │
│                                 │
│  جرب تحديث الصفحة أو            │
│  إضافة بيانات جديدة             │
│                                 │
│  ┌─────────────────────────┐   │
│  │      [🔄 تحديث]        │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

---

## 11. Accessibility Features

### Screen Reader Support

**All screens include**:
- Semantic labels for all interactive elements
- Proper heading hierarchy (H1, H2, H3)
- Descriptive alt text for images
- ARIA labels for custom components
- Accessibility hints for complex interactions

**Example**:
```dart
Semantics(
  label: 'زر إضافة عميل جديد',
  hint: 'انقر لفتح نموذج إضافة عميل',
  button: true,
  child: IconButton(...),
)
```

### Keyboard Navigation

**All screens support**:
- Tab order following visual flow
- Enter/Space to activate buttons
- Escape to close dialogs
- Arrow keys for lists and menus
- Alt+Arrow for sliders

### High Contrast Mode

**All screens support**:
- Increased color contrast (7:1 minimum)
- Thicker borders and dividers
- Larger touch targets (44x44 minimum)
- Bold text for emphasis

---

## 12. Responsive Design

### Phone (360-414px width)
- Single column layout
- Full-width buttons
- Stacked navigation
- Compact lists

### Tablet (768-1024px width)
- Two-column layout where appropriate
- Side-by-side filters
- Larger touch targets
- Persistent navigation drawer

### Desktop (1200px+ width)
- Multi-column layout
- Wide tables with horizontal scroll
- Hover states
- Keyboard shortcuts

---

## 13. Performance Considerations

### Lazy Loading
- Customer list: Load 20 items at a time
- Product list: Load 50 items at a time
- Infinite scroll on all lists

### Image Optimization
- Thumbnail images for lists (200x200)
- Full-size images only on details
- WebP format when supported
- Placeholder during loading

### Caching
- Cache customer list for 1 hour
- Cache product images
- Cache recent invoices
- Show "last updated" timestamp

---

## 14. Conclusion

These UX specifications provide:

1. **Complete Screen Coverage**: All major app screens detailed
2. **User Flow Clarity**: Clear navigation between screens
3. **Business Logic Integration**: Screens reflect Iraqi business needs
4. **Offline-First Design**: All screens work without internet
5. **Arabic-Native UX**: All text and interactions in Arabic
6. **Accessibility Compliance**: WCAG 2.1 AA standards
7. **Error State Handling**: Clear error messages and recovery
8. **Performance Optimization**: Efficient data loading and caching
9. **Responsive Design**: Works on all device sizes
10. **Role-Based UI**: Screens adapt to user permissions

Each screen is designed for maximum efficiency and cultural appropriateness for Iraqi business users.

**Next Steps**: Proceed to Deliverable #17 - Flutter Core Screens Implementation
