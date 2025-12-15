# OmniCore MENA - Developer Onboarding Guide

## Welcome to OmniCore MENA! 🎉

Welcome to the OmniCore MENA development team! This guide will help you get set up and productive as quickly as possible. OmniCore MENA is a hyper-customizable, Arabic-first Business Operating System designed specifically for Iraqi businesses.

**Quick Facts:**
- **Project Type**: Multi-platform SaaS (Backend API, Flutter Mobile, Electron Desktop)
- **Primary Language**: TypeScript, Dart
- **Database**: PostgreSQL with Prisma ORM
- **Cloud Provider**: AWS
- **Deployment**: Kubernetes (EKS)
- **Team Size**: 15-20 developers
- **Target Users**: 10,000+ Iraqi businesses

---

## 1. Project Overview

### 1.1 Vision & Mission

**Vision**: Empower Iraqi businesses with technology that understands their unique needs and culture.

**Mission**: Build a comprehensive, Arabic-first business operating system that adapts to any Iraqi business type while maintaining enterprise-grade security and reliability.

### 1.2 System Architecture

```
┌─────────────────────────────────────────────────────────┐
│                 OmniCore MENA                          │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │  Flutter     │  │   Electron   │  │   Web API    │  │
│  │   Mobile     │  │   Desktop    │  │   Gateway    │  │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  │
│         │                  │                  │          │
│         └──────────────────┼──────────────────┘          │
│                              │                              │
│              ┌──────────────▼──────────────┐              │
│              │      API Gateway            │              │
│              │     (NestJS + GraphQL)     │              │
│              └──────────────┬──────────────┘              │
│                               │                            │
│  ┌────────────────────────────▼─────────────────────────┐│
│  │           Backend Services (NestJS)                  ││
│  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐        ││
│  │  │ Auth   │ │Sales   │ │Inventory│ │Reports │        ││
│  │  └────────┘ └────────┘ └────────┘ └────────┘        ││
│  └────────────────────┬───────────────────────────────┘│
│                       │                                 │
│  ┌────────────────────▼───────────────────────────────┐│
│  │              Data Layer                            ││
│  │  ┌──────────────┐  ┌──────────────┐               ││
│  │  │ PostgreSQL   │  │   Redis      │               ││
│  │  │  (Primary)   │  │   Cache      │               ││
│  │  └──────────────┘  └──────────────┘               ││
│  └────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────┘
```

### 1.3 Business Types Supported

1. **Retail Stores**: Point of sale, inventory management
2. **Wholesale**: Credit management, bulk operations
3. **Restaurants**: Table management, kitchen display
4. **Pharmacies**: Prescription tracking, drug interactions
5. **Clinics**: Patient records, appointments
6. **Warehouses**: Location tracking, batch management
7. **Factories**: Production orders, BOM management
8. **Service Businesses**: Work orders, time tracking

---

## 2. Development Environment Setup

### 2.1 Prerequisites

**Required Software:**
- Node.js 18+ and npm
- Docker Desktop
- Git 2.30+
- Visual Studio Code or WebStorm
- Flutter SDK 3.16+
- Android Studio (for mobile development)
- Xcode (for iOS development, macOS only)
- PostgreSQL 15+ (via Docker)
- Redis 7+ (via Docker)

**Recommended VS Code Extensions:**
- TypeScript and JavaScript Language Features
- Dart
- Flutter
- Prisma
- REST Client
- GitLens
- ESLint
- Prettier
- YAML
- Docker

### 2.2 Repository Setup

```bash
# Clone the main repository
git clone https://github.com/omnicore-mena/omnicore-mena.git
cd omnicore-mena

# Set up Git hooks
npm install -g husky
husky install

# Set up Git configuration
git config user.name "Your Name"
git config user.email "your.email@omnicore.iq"

# Set up pre-commit hooks
npm run prepare

# Configure remote access (if using SSH)
git remote set-url origin git@github.com:omnicore-mena/omnicore-mena.git
```

### 2.3 Backend Setup

```bash
# Navigate to backend directory
cd backend

# Install dependencies
npm install

# Set up environment variables
cp .env.example .env.development
# Edit .env.development with your configuration

# Start PostgreSQL and Redis via Docker
docker-compose up -d

# Run database migrations
npx prisma migrate dev

# Seed database with sample data
npx prisma db seed

# Start development server
npm run start:dev

# Verify backend is running
curl http://localhost:3000/health
```

**Environment Variables (.env.development):**

```env
# Database
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/omnicore_dev?schema=public"

# Redis
REDIS_URL="redis://localhost:6379"

# JWT
JWT_SECRET="your-super-secret-development-key-change-in-production"
JWT_EXPIRES_IN="15m"
REFRESH_TOKEN_EXPIRES_IN="7d"

# Server
PORT=3000
NODE_ENV="development"

# AWS (for development, use local alternatives)
AWS_REGION="us-east-1"
AWS_ACCESS_KEY_ID="your-access-key"
AWS_SECRET_ACCESS_KEY="your-secret-key"
S3_BUCKET="omnicore-dev-bucket"

# Monitoring
SENTRY_DSN="your-sentry-dsn"

# Email (use MailHog for development)
SMTP_HOST="localhost"
SMTP_PORT="1025"
SMTP_USER=""
SMTP_PASS=""
SMTP_FROM="noreply@omnicore.iq"

# Frontend URL (for CORS)
FRONTEND_URL="http://localhost:3000"
```

### 2.4 Mobile App Setup (Flutter)

```bash
# Navigate to Flutter directory
cd flutter_app

# Install dependencies
flutter pub get

# Generate icons (if needed)
flutter pub run flutter_launcher_icons:main

# Check Flutter environment
flutter doctor

# Set up Android emulator or iOS simulator
flutter emulators --create

# Run app on connected device/emulator
flutter run

# Run tests
flutter test

# Run integration tests
flutter test integration_test/
```

**Configuration (lib/config/app_config.dart):**

```dart
class AppConfig {
  static const String apiBaseUrl = 'http://localhost:3000/api/v1';
  static const String wsUrl = 'ws://localhost:3000';
  static const bool isProduction = false;
  static const String environment = 'development';

  // Feature flags
  static const bool enableOfflineMode = true;
  static const bool enablePushNotifications = true;
  static const bool enableBiometrics = true;
}
```

### 2.5 Desktop App Setup (Electron)

```bash
# Navigate to Electron directory
cd electron_app

# Install dependencies
npm install

# Set up environment
cp .env.example .env.development

# Build renderer
cd renderer
npm install
npm run build
cd ..

# Start Electron app
npm run electron

# Build installers
npm run build
```

### 2.6 Shared Packages Setup

```bash
# Install shared packages (if using monorepo)
npm install

# Build shared packages
npm run build:shared

# Run type checking
npm run type-check
```

---

## 3. Project Structure

### 3.1 Repository Structure

```
omnicore-mena/
├── backend/                    # NestJS API server
│   ├── src/
│   │   ├── modules/           # Feature modules
│   │   ├── common/            # Shared utilities
│   │   ├── config/            # Configuration
│   │   ├── database/          # Database setup
│   │   └── main.ts            # Entry point
│   ├── prisma/                # Database schema & migrations
│   ├── test/                  # E2E tests
│   └── package.json
├── flutter_app/               # Flutter mobile app
│   ├── lib/
│   │   ├── features/          # Feature modules
│   │   ├── shared/            # Shared widgets
│   │   ├── core/              # Core functionality
│   │   └── main.dart
│   ├── android/
│   ├── ios/
│   ├── test/
│   └── pubspec.yaml
├── electron_app/              # Electron desktop app
│   ├── main/                  # Main process
│   ├── preload/               # Preload scripts
│   ├── renderer/              # React frontend
│   ├── database/              # SQLite schema
│   └── package.json
├── shared/                    # Shared packages
│   ├── types/                 # TypeScript types
│   ├── utils/                 # Shared utilities
│   └── constants/             # Shared constants
├── docs/                      # Documentation
├── scripts/                   # Build & deployment scripts
├── infra/                     # Infrastructure (Terraform)
└── README.md
```

### 3.2 Backend Module Structure

```
backend/src/modules/
├── auth/
│   ├── dto/                   # Data transfer objects
│   ├── entities/              # TypeORM entities
│   ├── guards/                # Auth guards
│   ├── strategies/            # Passport strategies
│   ├── auth.controller.ts     # HTTP controllers
│   ├── auth.service.ts        # Business logic
│   └── auth.module.ts         # Module definition
├── customers/
│   ├── dto/
│   ├── entities/
│   ├── customers.controller.ts
│   ├── customers.service.ts
│   └── customers.module.ts
├── products/
├── invoices/
└── ...
```

---

## 4. Coding Standards & Guidelines

### 4.1 TypeScript/JavaScript Standards

**Naming Conventions:**
- Use PascalCase for classes: `class CustomerService`
- Use camelCase for variables and functions: `getCustomerById`
- Use UPPER_CASE for constants: `MAX_RETRY_COUNT`
- Use kebab-case for file names: `customer-service.ts`
- Use meaningful names: `getActiveCustomersByOrganizationId`

**Code Style:**

```typescript
// ✅ Good
interface CustomerDto {
  readonly id: string;
  readonly name: string;
  readonly email?: string;
  readonly phone?: string;
}

class CustomerService {
  constructor(
    private readonly customerRepository: ICustomerRepository,
    private readonly logger: Logger,
  ) {}

  async findById(id: string): Promise<Customer | null> {
    try {
      this.logger.log(`Finding customer with ID: ${id}`);
      const customer = await this.customerRepository.findOne(id);

      if (!customer) {
        this.logger.warn(`Customer not found: ${id}`);
        return null;
      }

      this.logger.log(`Customer found: ${customer.id}`);
      return customer;
    } catch (error) {
      this.logger.error(`Error finding customer: ${id}`, error.stack);
      throw error;
    }
  }
}

// ❌ Bad
class cust {
  constructor(r) {
    this.r = r;
  }
  async f(id) {
    return this.r.find(id);
  }
}
```

**File Organization:**
```typescript
// 1. Imports (external libraries)
// 2. Imports (internal modules)
// 3. Types/Interfaces
// 4. Constants
// 5. Services/Controllers/Providers
// 6. Exports
```

### 4.2 Dart/Flutter Standards

**Naming Conventions:**
- Use PascalCase for classes: `class CustomerService`
- Use camelCase for variables and functions: `getCustomerById`
- Use UPPER_CASE for constants: `MAX_RETRY_COUNT`
- Use snake_case for file names: `customer_service.dart`

**Code Style:**

```dart
// ✅ Good
class CustomerService {
  final CustomerRepository _repository;
  final Logger _logger;

  CustomerService(this._repository, this._logger);

  Future<Customer?> findById(String id) async {
    try {
      _logger.info('Finding customer with ID: $id');
      final customer = await _repository.findOne(id);

      if (customer == null) {
        _logger.warning('Customer not found: $id');
        return null;
      }

      _logger.info('Customer found: ${customer.id}');
      return customer;
    } catch (e, stackTrace) {
      _logger.error('Error finding customer: $id', e, stackTrace);
      rethrow;
    }
  }
}

// Widget with const constructor
class CustomerListItem extends StatelessWidget {
  final Customer customer;

  const CustomerListItem({
    super.key,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(customer.name),
      subtitle: Text(customer.email ?? ''),
      onTap: () => Navigator.pushNamed(
        context,
        '/customers/${customer.id}',
      ),
    );
  }
}
```

### 4.3 Code Documentation

**TSDoc for TypeScript:**

```typescript
/**
 * Retrieves a customer by their unique identifier.
 *
 * @param id - The unique identifier of the customer
 * @returns A Promise that resolves to the customer if found, null otherwise
 * @throws {NotFoundException} - If the customer does not exist
 * @throws {DatabaseException} - If there's an error accessing the database
 *
 * @example
 * ```typescript
 * const customer = await customerService.findById('cust_123');
 * if (customer) {
 *   console.log(customer.name);
 * }
 * ```
 */
async findById(id: string): Promise<Customer | null> {
  // Implementation
}
```

**DartDoc for Dart:**

```dart
/// Retrieves a customer by their unique identifier.
///
/// This method queries the database to find a customer with the given [id].
/// Returns null if no customer is found.
///
/// Throws a [DatabaseException] if there's an error accessing the database.
///
/// Example:
/// ```dart
/// final customer = await customerService.findById('cust_123');
/// if (customer != null) {
///   print(customer.name);
/// }
/// ```
Future<Customer?> findById(String id) async {
  // Implementation
}
```

---

## 5. Git Workflow

### 5.1 Branching Strategy

We use a **GitFlow** branching strategy:

- `main`: Production-ready code
- `develop`: Integration branch for features
- `feature/*`: New features
- `bugfix/*`: Bug fixes
- `hotfix/*`: Urgent production fixes
- `release/*`: Release preparation

### 5.2 Creating a Feature Branch

```bash
# Create feature branch from develop
git checkout develop
git pull origin develop
git checkout -b feature/add-customer-export

# Make your changes
# ... write code, tests, documentation

# Commit changes with conventional commit messages
git add .
git commit -m "feat: add customer export to PDF functionality"

# Push to remote
git push origin feature/add-customer-export

# Create pull request on GitHub
# Request review from team members
```

### 5.3 Commit Message Convention

We follow **Conventional Commits**:

```
type(scope): subject

body (optional)

footer (optional)
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks
- `perf`: Performance improvements
- `ci`: CI/CD changes

**Examples:**

```bash
feat(auth): add two-factor authentication
fix(api): resolve customer search pagination issue
docs(readme): update installation instructions
style(ui): format customer list component
refactor(database): optimize invoice query performance
test(auth): add unit tests for MFA
chore(deps): update Prisma to v5.1.0
```

### 5.4 Pull Request Process

1. **Before Creating PR:**
   - Run all tests: `npm test`
   - Run linting: `npm run lint`
   - Run type checking: `npm run type-check`
   - Update documentation if needed
   - Ensure all tests pass in CI

2. **PR Template:**
   ```markdown
   ## Description
   Brief description of changes

   ## Type of Change
   - [ ] Bug fix
   - [ ] New feature
   - [ ] Breaking change
   - [ ] Documentation update

   ## Testing
   - [ ] Unit tests pass
   - [ ] Integration tests pass
   - [ ] Manual testing completed

   ## Checklist
   - [ ] Code follows project style guidelines
   - [ ] Self-review completed
   - [ ] Code is well-commented
   - [ ] Documentation updated
   - [ ] No new warnings

   ## Screenshots (if applicable)
   ```

3. **Code Review Process:**
   - At least 2 approvals required
   - Address all comments
   - Re-request review after changes
   - Merge after approval

---

## 6. Testing Guidelines

### 6.1 Testing Strategy

**Testing Pyramid:**
- **Unit Tests**: 70% - Test individual functions/methods
- **Integration Tests**: 20% - Test module interactions
- **E2E Tests**: 10% - Test complete user workflows

### 6.2 Backend Testing

**Unit Tests (Jest):**

```typescript
// backend/test/unit/customer.service.spec.ts
describe('CustomerService', () => {
  let service: CustomerService;
  let repository: MockCustomerRepository;

  beforeEach(async () => {
    repository = new MockCustomerRepository();
    service = new CustomerService(repository, new Logger());
  });

  it('should find customer by id', async () => {
    // Arrange
    const customerId = 'cust_123';
    const expectedCustomer = {
      id: customerId,
      name: 'Ahmed Mohammed',
      email: 'ahmed@example.com',
    };
    repository.findOne.mockResolvedValue(expectedCustomer);

    // Act
    const result = await service.findById(customerId);

    // Assert
    expect(result).toBeDefined();
    expect(result?.id).toBe(customerId);
    expect(result?.name).toBe('Ahmed Mohammed');
    expect(repository.findOne).toHaveBeenCalledWith(customerId);
  });

  it('should return null if customer not found', async () => {
    // Arrange
    const customerId = 'nonexistent';
    repository.findOne.mockResolvedValue(null);

    // Act
    const result = await service.findById(customerId);

    // Assert
    expect(result).toBeNull();
  });
});
```

**Run Tests:**

```bash
# Unit tests
cd backend
npm test

# Unit tests with coverage
npm run test:coverage

# Watch mode
npm run test:watch

# Integration tests
npm run test:e2e

# All tests
npm run test:all
```

### 6.3 Flutter Testing

**Widget Tests:**

```dart
// flutter_app/test/widgets/customer_list_item_test.dart
void main() {
  testWidgets('should display customer name and email',
      (WidgetTester tester) async {
    // Arrange
    final customer = Customer(
      id: 'cust_123',
      name: 'Ahmed Mohammed',
      email: 'ahmed@example.com',
    );

    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: CustomerListItem(customer: customer),
      ),
    );

    // Assert
    expect(find.text('Ahmed Mohammed'), findsOneWidget);
    expect(find.text('ahmed@example.com'), findsOneWidget);
  });
}
```

**Unit Tests:**

```dart
// flutter_app/test/services/customer_service_test.dart
void main() {
  group('CustomerService', () {
    late CustomerService service;
    late MockCustomerRepository repository;

    setUp(() {
      repository = MockCustomerRepository();
      service = CustomerService(repository);
    });

    test('should return customer by id', () async {
      // Arrange
      final customerId = 'cust_123';
      final expectedCustomer = Customer(
        id: customerId,
        name: 'Ahmed Mohammed',
      );
      repository.mockFindById(customerId, expectedCustomer);

      // Act
      final result = await service.findById(customerId);

      // Assert
      expect(result, isNotNull);
      expect(result?.id, equals(customerId));
      expect(result?.name, equals('Ahmed Mohammed'));
    });
  });
}
```

**Run Tests:**

```bash
cd flutter_app
flutter test
flutter test --coverage
flutter test integration_test/
```

---

## 7. Database & Migrations

### 7.1 Prisma Schema

```prisma
// backend/prisma/schema.prisma
model Customer {
  id                String   @id @default(cuid())
  organizationId    String
  name              String
  email             String?  @db.VarChar(255)
  phone             String?  @db.VarChar(20)
  address           String?  @db.Text
  createdAt         DateTime @default(now())
  updatedAt         DateTime @updatedAt
  deletedAt         DateTime?

  // Indexes
  @@index([organizationId])
  @@index([organizationId, name])
  @@map("customers")
}
```

### 7.2 Creating Migrations

```bash
# Create a new migration
cd backend
npx prisma migrate dev --name add_customer_export_fields

# This will:
# 1. Generate migration SQL
# 2. Update schema.prisma
# 3. Generate Prisma client

# Apply migration to database
npx prisma migrate deploy

# Reset database (development only)
npx prisma migrate reset

# View migration history
npx prisma migrate status

# Create and apply migration in one command
npx prisma db push
```

### 7.3 Database Seeding

```typescript
// backend/prisma/seed.ts
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  // Create organization
  const organization = await prisma.organization.create({
    data: {
      name: 'Demo Company',
      industry: 'retail',
      country: 'IQ',
    },
  });

  // Create users
  await prisma.user.create({
    data: {
      email: 'admin@demo.com',
      name: 'Admin User',
      organizationId: organization.id,
      role: 'ADMIN',
    },
  });

  // Create sample customers
  for (let i = 1; i <= 50; i++) {
    await prisma.customer.create({
      data: {
        name: `Customer ${i}`,
        email: `customer${i}@example.com`,
        phone: `+964770${String(i).padStart(7, '0')}`,
        organizationId: organization.id,
      },
    });
  }
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
```

**Run Seeding:**

```bash
cd backend
npx prisma db seed
```

---

## 8. API Documentation

### 8.1 OpenAPI Specification

API documentation is automatically generated from OpenAPI specifications:

- **Development**: http://localhost:3000/api/docs
- **Staging**: https://staging-api.omnicore.iq/api/docs
- **Production**: https://api.omnicore.iq/api/docs

### 8.2 Testing APIs

Use the provided **REST Client** file:

```typescript
// backend/test/api.rest
### Login
POST http://localhost:3000/auth/login
Content-Type: application/json

{
  "email": "admin@demo.com",
  "password": "password123"
}

### Get Customers
GET http://localhost:3000/customers
Authorization: Bearer {{token}}

### Create Customer
POST http://localhost:3000/customers
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "name": "New Customer",
  "email": "new@example.com",
  "phone": "+9647701234567"
}
```

### 8.3 Postman Collection

Import the Postman collection for comprehensive API testing:

```
docs/postman/OmniCore-MENA.postman_collection.json
```

---

## 9. Debugging & Development Tools

### 9.1 Backend Debugging

**VS Code Debug Configuration:**

```json
// .vscode/launch.json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Debug NestJS",
      "type": "node",
      "request": "launch",
      "program": "${workspaceFolder}/backend/node_modules/.bin/nest",
      "args": ["start", "--debug", "ts-node"],
      "cwd": "${workspaceFolder}/backend",
      "console": "integratedTerminal",
      "internalConsoleOptions": "neverOpen"
    }
  ]
}
```

**Logging:**

```typescript
// Use NestJS Logger
export class CustomerService {
  private readonly logger = new Logger(CustomerService.name);

  async findById(id: string): Promise<Customer> {
    this.logger.log(`Finding customer: ${id}`);
    this.logger.debug(`Debug info: ${JSON.stringify({ id })}`);

    try {
      const customer = await this.repository.findOne(id);
      this.logger.log(`Customer found: ${customer.id}`);
      return customer;
    } catch (error) {
      this.logger.error(`Error finding customer: ${id}`, error.stack);
      throw error;
    }
  }
}
```

### 9.2 Flutter Debugging

**Debug Mode:**

```bash
# Run in debug mode with hot reload
flutter run

# Run with debugging enabled
flutter run --debug

# Inspect widget tree
# Use Flutter Inspector in VS Code or Android Studio

# Debug on specific device
flutter run -d <device-id>
```

**Logging in Flutter:**

```dart
// Use logger package
import 'package:logger/logger.dart';

final logger = Logger();

void debugCustomer(Customer customer) {
  logger.d('Customer: ${customer.name}');
  logger.i('Customer created: ${customer.id}');
  logger.w('Customer has low balance: ${customer.balance}');
  logger.e('Error loading customer', customer.id);
}
```

---

## 10. Deployment Process

### 10.1 Development Deployment

```bash
# Deploy to development environment
npm run deploy:dev

# This will:
# 1. Build the application
# 2. Run tests
# 3. Deploy to dev cluster
# 4. Run database migrations
# 5. Verify deployment
```

### 10.2 Staging Deployment

```bash
# Deploy to staging (automatic on merge to develop)
npm run deploy:staging

# Manual staging deployment
git checkout develop
git pull origin develop
npm run deploy:staging
```

### 10.3 Production Deployment

```bash
# Production deployment (automatic on merge to main)
npm run deploy:prod

# Manual production deployment (requires approval)
git checkout main
git pull origin main
npm run deploy:prod
```

---

## 11. Common Tasks & Workflows

### 11.1 Adding a New Feature

1. **Create Feature Branch**
   ```bash
   git checkout develop
   git pull origin develop
   git checkout -b feature/add-reporting-module
   ```

2. **Implement Feature**
   - Backend: Add controllers, services, DTOs
   - Mobile: Add screens, providers, widgets
   - Desktop: Add views, services, IPC handlers

3. **Add Tests**
   - Unit tests for new code
   - Integration tests if needed

4. **Update Documentation**
   - API documentation
   - README updates
   - Inline code comments

5. **Create Pull Request**
   - Fill out PR template
   - Link related issues
   - Request reviews

6. **Address Feedback**
   - Respond to review comments
   - Make requested changes
   - Re-request review

7. **Merge**
   - Squash and merge to develop
   - Delete feature branch

### 11.2 Fixing a Bug

1. **Create Bugfix Branch**
   ```bash
   git checkout develop
   git pull origin develop
   git checkout -b bugfix/fix-customer-search-issue
   ```

2. **Write Test First**
   - Create test that reproduces the bug
   - Verify test fails

3. **Fix the Bug**
   - Implement the fix
   - Verify test passes

4. **Run All Tests**
   ```bash
   npm test
   ```

5. **Create PR**
   - Link to issue
   - Explain the fix

6. **Merge**
   ```bash
   git checkout develop
   git pull origin develop
   git merge bugfix/fix-customer-search-issue
   git push origin develop
   ```

### 11.3 Hotfix for Production

1. **Create Hotfix Branch**
   ```bash
   git checkout main
   git pull origin main
   git checkout -b hotfix/fix-critical-payment-bug
   ```

2. **Fix the Bug**
   - Minimal changes only
   - No new features

3. **Test Thoroughly**
   ```bash
   npm run test:e2e
   ```

4. **Create PR to Main**
   - Mark as hotfix
   - Request urgent review

5. **Deploy Immediately**
   ```bash
   npm run deploy:prod
   ```

6. **Merge to Develop**
   ```bash
   git checkout develop
   git merge main
   git push origin develop
   ```

---

## 12. Performance Guidelines

### 12.1 Backend Performance

**Database Queries:**
```typescript
// ❌ Bad: N+1 query problem
const customers = await customerService.findAll();
for (const customer of customers) {
  customer.invoices = await invoiceService.findByCustomerId(customer.id);
}

// ✅ Good: Use eager loading or joins
const customers = await customerService.findAllWithInvoices();

// Or use Prisma include
const customers = await prisma.customer.findMany({
  include: {
    invoices: true,
  },
});
```

**Caching:**
```typescript
// Use caching for frequently accessed data
@Cacheable('customers')
async findAll(): Promise<Customer[]> {
  return this.repository.findAll();
}

@CacheInvalidate('customers')
async create(customer: CreateCustomerDto): Promise<Customer> {
  const newCustomer = await this.repository.create(customer);
  return newCustomer;
}
```

### 12.2 Mobile Performance

**Widget Optimization:**
```dart
// Use const constructors
const CustomerListItem({required this.customer});

// Use RepaintBoundary for expensive widgets
RepaintBoundary(
  child: HeavyWidget(),
);

// Use AutomaticKeepAliveClientMixin for list views
class CustomerList extends StatefulWidget
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView.builder(...);
  }
}
```

---

## 13. Security Best Practices

### 13.1 Input Validation

**Backend:**
```typescript
// Always validate inputs
class CreateCustomerDto {
  @IsString()
  @IsNotEmpty()
  @MinLength(2)
  @MaxLength(100)
  name: string;

  @IsEmail()
  email?: string;

  @IsOptional()
  @IsPhoneNumber('IQ')
  phone?: string;
}
```

**Mobile:**
```dart
// Validate forms
final formKey = GlobalKey<FormState>();

bool validateForm() {
  if (!formKey.currentState?.validate() ?? false) {
    return false;
  }
  return true;
}
```

### 13.2 Authentication

**Backend:**
```typescript
// Use guards for protected routes
@Controller('customers')
@UseGuards(JwtAuthGuard)
export class CustomersController {
  @Get()
  async findAll(@Req() req) {
    // req.user contains authenticated user
    return this.customerService.findAll(req.user.organizationId);
  }
}
```

**Mobile:**
```dart
// Securely store tokens
final storage = FlutterSecureStorage();
await storage.write(key: 'access_token', value: token);

// Clear on logout
await storage.delete(key: 'access_token');
```

### 13.3 SQL Injection Prevention

```typescript
// ✅ Good: Use Prisma/ORM with parameterized queries
const customers = await prisma.customer.findMany({
  where: {
    organizationId,
    name: {
      contains: searchTerm,
    },
  },
});

// ❌ Bad: Never use string concatenation
const query = `SELECT * FROM customers WHERE name = '${name}'`;
```

---

## 14. Code Review Guidelines

### 14.1 Review Checklist

**For Authors:**
- [ ] Code follows style guidelines
- [ ] All tests pass
- [ ] Code is well-documented
- [ ] No debug code committed
- [ ] Console logs removed
- [ ] TODO/FIXME comments addressed
- [ ] Self-review completed

**For Reviewers:**
- [ ] Code logic is sound
- [ ] Tests are adequate
- [ ] Security considerations addressed
- [ ] Performance impact considered
- [ ] Edge cases handled
- [ ] Error handling present
- [ ] Documentation updated

### 14.2 Code Review Etiquette

**Be Kind and Constructive:**
```
✅ Good: "Consider using a map here for O(1) lookup instead of array.find"

❌ Bad: "This is wrong, fix it"
```

**Ask Questions:**
```
✅ Good: "Can you explain why you chose this approach?"

❌ Bad: "This won't work"
```

**Be Specific:**
```
✅ Good: "The error handling on line 45 doesn't catch timeouts. Consider adding a catch for TimeoutException."

❌ Bad: "Error handling is missing"
```

---

## 15. Resources & References

### 15.1 Documentation Links

- **Project Wiki**: https://github.com/omnicore-mena/wiki
- **API Docs**: https://docs.omnicore.iq/api
- **Architecture Diagrams**: https://github.com/omnicore-mena/architecture
- **Confluence**: https://omnicore.atlassian.net

### 15.2 Useful Commands

```bash
# Backend
cd backend
npm run start:dev        # Start dev server
npm run test             # Run tests
npm run lint             # Lint code
npm run format           # Format code
npm run type-check       # Type check

# Mobile
cd flutter_app
flutter doctor           # Check environment
flutter pub get          # Install dependencies
flutter run              # Run app
flutter test             # Run tests

# Database
npx prisma studio        # Open Prisma Studio
npx prisma migrate dev   # Create migration
npx prisma db seed       # Seed database
```

### 15.3 Slack Channels

- `#general` - General discussion
- `#dev` - Development questions
- `#deployments` - Deployment notifications
- `#incidents` - Incident response
- `#announcements` - Team announcements
- `#random` - Water cooler chat

### 15.4 Meeting Schedule

- **Daily Standup**: 9:00 AM (Baghdad time)
- **Sprint Planning**: Every 2 weeks, Monday 10:00 AM
- **Retrospective**: End of sprint
- **Tech Talk**: Every Friday 3:00 PM

---

## 16. Troubleshooting Guide

### 16.1 Common Issues

**Backend Won't Start:**
```bash
# Check if PostgreSQL is running
docker ps | grep postgres

# Check environment variables
cat .env.development

# Check for port conflicts
lsof -i :3000

# Restart services
docker-compose restart
```

**Database Connection Errors:**
```bash
# Verify DATABASE_URL
echo $DATABASE_URL

# Test connection
npx prisma db pull

# Reset database (dev only)
npx prisma migrate reset
```

**Mobile App Won't Build:**
```bash
# Clean build
flutter clean
flutter pub get
flutter build apk

# Check Flutter doctor
flutter doctor

# Verify Android SDK
flutter doctor --android-licenses
```

### 16.2 Getting Help

1. **Check Documentation** - Wiki, README, API docs
2. **Search Slack** - Someone might have asked before
3. **Ask in #dev** - Describe your issue with logs
4. **Pair Programming** - Schedule a session with a senior dev
5. **Office Hours** - Lead engineers available Mon-Fri 2-4 PM

---

## 17. Next Steps

### Week 1 Goals

- [ ] Complete development environment setup
- [ ] Clone repository and run applications locally
- [ ] Review all project documentation
- [ ] Set up Slack and GitHub access
- [ ] Attend team meetings
- [ ] Fix a "good first issue" bug
- [ ] Complete security training

### Month 1 Goals

- [ ] Build and deploy your first feature
- [ ] Participate in code reviews
- [ ] Present a tech talk
- [ ] Contribute to documentation
- [ ] Shadow a senior dev for a complex task

### 3 Months Goals

- [ ] Become proficient in all three platforms (Backend, Mobile, Desktop)
- [ ] Lead a small feature development
- [ ] Mentor a new team member
- [ ] Contribute to architectural decisions

---

## Welcome to the Team! 🎊

We're excited to have you on board! Don't hesitate to ask questions - the team is here to help you succeed. Remember, every expert was once a beginner.

**Your Buddy**: You will be assigned a mentor who will help you get started. They will check in with you regularly and answer any questions.

**Key Contacts:**
- **Tech Lead**: tech-lead@omnicore.iq
- **HR**: hr@omnicore.iq
- **IT Support**: it-support@omnicore.iq

Happy coding! 🚀

---

**Document Version**: 1.0
**Last Updated**: December 2024
**Maintained By**: Engineering Team
