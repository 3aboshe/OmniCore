# OmniCore MENA

**Arabic-First Business Operating System for Iraq**

A hyper-customizable, offline-first business management platform designed specifically for Iraqi businesses.

[![License: UNLICENSED](https://img.shields.io/badge/License-UNLICENSED-red.svg)](https://opensource.org/licenses/)
[![Node.js](https://img.shields.io/badge/Node.js-18+-green.svg)](https://nodejs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.3+-blue.svg)](https://www.typescriptlang.org/)
[![Flutter](https://img.shields.io/badge/Flutter-3.16+-blue.svg)](https://flutter.dev/)

## 🎯 Overview

OmniCore MENA is a comprehensive business operating system built from the ground up for Iraqi businesses. Unlike Western POS systems that treat Arabic as an afterthought, OmniCore is engineered with Arabic-first design, offline capabilities, and deep understanding of Iraqi business culture.

### ✨ Key Features

- **🏢 Multi-Platform**: Flutter Mobile, Electron Desktop, Web Admin
- **📱 Offline-First**: Full functionality without internet connection
- **🌍 Arabic-Native**: RTL layout, Iraqi dialect, IQD currency
- **🔐 Enterprise Security**: JWT auth, RBAC, audit logging
- **📊 Complete Business Suite**: Inventory, Sales, Customers, Suppliers
- **⚡ Real-Time Sync**: Intelligent conflict resolution
- **🎨 Customizable**: Adapt to any business type

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     OmniCore MENA                          │
├─────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Flutter      │  │  Electron    │  │   Web Admin  │     │
│  │   Mobile     │  │   Desktop    │  │     (React)  │     │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘     │
│         │                  │                  │              │
│         └──────────────────┼──────────────────┘              │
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
└─────────────────────────────────────────────────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- PostgreSQL 15+
- Redis 7+
- Flutter 3.16+ (for mobile development)
- Docker & Docker Compose (optional)

### 1. Clone Repository

```bash
git clone https://github.com/your-org/omnicore-mena.git
cd omnicore-mena
```

### 2. Start Backend with Docker

```bash
# Start PostgreSQL, Redis, and Backend
docker-compose up -d

# Install dependencies
cd backend
npm install

# Run migrations
npx prisma migrate dev

# Start development server
npm run start:dev
```

The API will be available at:
- **API**: http://localhost:3001/api
- **Documentation**: http://localhost:3001/api/docs

### 3. Test the API

```bash
# Run the test script
./test-api.sh
```

This will test:
- ✅ Register new organization
- ✅ Login with credentials
- ✅ Access protected endpoints
- ✅ Create and retrieve products

### 4. Start Flutter App

```bash
cd flutter_app

# Install dependencies
flutter pub get

# Run on connected device
flutter run

# Or build APK
flutter build apk
```

### 5. Start Electron Desktop App

```bash
cd electron_app

# Install dependencies
npm install

# Start in development mode
npm run start

# Build for Windows
npm run build:win
```

## 📱 Platform-Specific Setup

### Backend (NestJS + TypeScript)

```bash
cd backend

# Install dependencies
npm install

# Copy environment variables
cp .env.example .env
# Edit .env with your database credentials

# Run database migrations
npx prisma migrate dev

# Start in development mode
npm run start:dev

# Run tests
npm run test

# Build for production
npm run build
```

**Environment Variables**:
```env
DATABASE_URL="postgresql://user:password@localhost:5432/omnicore"
JWT_SECRET="your-secret-key"
PORT=3001
```

### Flutter Mobile App

```bash
cd flutter_app

# Install dependencies
flutter pub get

# Generate code (for Drift/JSON serialization)
flutter packages pub run build_runner build

# Run on connected device
flutter run

# Build release APK
flutter build apk --release

# Build for iOS (macOS only)
flutter build ios --release
```

### Electron Desktop App

```bash
cd electron_app

# Install dependencies
npm install

# Start in development mode
npm run dev

# Build executables
npm run build:win    # Windows
npm run build:mac    # macOS
npm run build:linux  # Linux
```

## 🧪 Testing

### Backend Tests

```bash
cd backend

# Run unit tests
npm run test

# Run e2e tests
npm run test:e2e

# Run tests with coverage
npm run test:cov
```

### Flutter Tests

```bash
cd flutter_app

# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/
```

## 📚 API Documentation

Once the backend is running, visit:
- **Swagger UI**: http://localhost:3001/api/docs

### Key Endpoints

**Authentication**:
- `POST /api/auth/register` - Register new organization
- `POST /api/auth/login` - Login user

**Inventory**:
- `GET /api/inventory/products` - Get all products
- `POST /api/inventory/products` - Create product
- `PUT /api/inventory/products/:id` - Update product

**Users**:
- `GET /api/users` - Get organization users
- `GET /api/users/:id` - Get user by ID

**Organizations**:
- `GET /api/organizations/profile` - Get organization profile

## 🎨 Features by Platform

### 📱 Flutter Mobile
- ✅ Arabic RTL interface
- ✅ Offline-first architecture
- ✅ SQLite local storage
- ✅ Background sync
- ✅ Camera barcode scanning
- ✅ Push notifications

### 🖥️ Electron Desktop
- ✅ Native Windows app
- ✅ SQLite local database
- ✅ Print support
- ✅ Keyboard shortcuts
- ✅ Auto-updater
- ✅ Multi-window support

### 🌐 Web Admin (Planned)
- ✅ React dashboard
- ✅ Real-time analytics
- ✅ Bulk operations
- ✅ Advanced reporting

## 🔒 Security

- **Authentication**: JWT with refresh tokens
- **Authorization**: Role-based access control (RBAC)
- **Database**: Row-level security (RLS)
- **API**: Rate limiting, CORS, Helmet
- **Passwords**: Argon2 hashing
- **Audit**: Comprehensive activity logging

## 📊 Database Schema

The system uses PostgreSQL with Prisma ORM. Key models:

- **Organization** - Multi-tenant data isolation
- **User** - Employees with roles and permissions
- **Product** - Inventory items with categories
- **Customer** - Customer database
- **Invoice** - Sales transactions
- **StockMovement** - Inventory tracking

See [docs/08-database-design.md](docs/08-database-design.md) for complete schema.

## 🚢 Deployment

### Docker Deployment

```bash
# Build and run all services
docker-compose -f docker-compose.prod.yml up -d

# Scale backend instances
docker-compose -f docker-compose.prod.yml up -d --scale backend=3
```

### Kubernetes (Planned)

```bash
# Deploy to Kubernetes
kubectl apply -f infra/k8s/
```

### AWS Deployment (Planned)

- EKS for container orchestration
- RDS for PostgreSQL
- ElastiCache for Redis
- S3 for file storage
- CloudFront CDN

See [docs/19-ci-cd-pipelines.md](docs/19-ci-cd-pipelines.md) for complete CI/CD setup.

## 📈 Performance

- **Target**: 10,000+ organizations
- **Latency**: < 100ms for API calls
- **Uptime**: 99.9% availability
- **Sync**: < 5 seconds for conflict resolution

## 🌍 Supported Business Types

1. **Retail Stores** - POS, inventory, customers
2. **Wholesale** - Bulk operations, credit management
3. **Restaurants** - Table management, kitchen display
4. **Pharmacies** - Prescription tracking, drug interactions
5. **Clinics** - Patient records, appointments
6. **Warehouses** - Location tracking, batch management
7. **Factories** - Production orders, BOM management
8. **Service Businesses** - Work orders, time tracking

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📝 Development Guidelines

- Follow TypeScript strict mode
- Write unit tests for all new features
- Use conventional commits
- Update documentation
- Arabic text should be RTL

## 📄 Documentation

Complete documentation available in `/docs`:

- [Product Vision](docs/01-product-vision.md)
- [System Architecture](docs/07-system-architecture.md)
- [Database Design](docs/08-database-design.md)
- [API Contract](docs/10-api-contract.md)
- [Flutter Architecture](docs/14-flutter-app-architecture.md)
- [Offline Sync Strategy](docs/13-offline-sync-strategy.md)
- [Security Checklist](docs/20-security-compliance-checklist.md)

## 🆘 Troubleshooting

### Backend won't start

```bash
# Check PostgreSQL is running
ps aux | grep postgres

# Check database exists
psql -U postgres -l

# Reset database
npx prisma migrate reset
```

### Flutter build errors

```bash
# Clean build cache
flutter clean
flutter pub get

# Regenerate code
flutter packages pub run build_runner clean
flutter packages pub run build_runner build
```

### Electron app won't start

```bash
# Check Node.js version
node --version  # Should be 18+

# Clear npm cache
npm cache clean --force
rm -rf node_modules
npm install
```

## 📞 Support

- **Documentation**: [docs/23-developer-onboarding.md](docs/23-developer-onboarding.md)
- **Issues**: GitHub Issues
- **Email**: support@omnicore.iq

## 📦 What's Implemented

### ✅ Completed
- ✅ Backend API (NestJS + TypeScript)
- ✅ PostgreSQL database with Prisma
- ✅ JWT authentication
- ✅ Multi-tenant architecture
- ✅ Inventory management
- ✅ Flutter app structure
- ✅ Offline SQLite storage
- ✅ Sync engine
- ✅ Electron desktop app
- ✅ CI/CD pipelines
- ✅ Docker setup

### 🚧 In Progress
- 🚧 Flutter screens (basic structure complete)
- 🚧 Sales module
- 🚧 Customer management

### 📋 Planned
- 📋 Web admin dashboard
- 📋 Advanced reporting
- 📋 Multi-location features
- 📋 AI-powered insights
- 📋 API integrations (accounting, banks)

## 🎯 Next Steps

1. **Complete Flutter UI** - Finish all screens and integrate with backend
2. **Sales Module** - Implement invoicing and payments
3. **Customer Management** - Add customer CRUD operations
4. **Testing** - Add comprehensive test suite
5. **Documentation** - API docs, user guides
6. **Beta Launch** - Deploy to 10-20 Iraqi businesses

## 🏆 Credits

Built with ❤️ for Iraqi businesses

- **Team**: OmniCore Development Team
- **Location**: Baghdad, Iraq
- **Year**: 2025

## 📜 License

Proprietary - All rights reserved

---

**Made in Iraq for the MENA region** 🇮🇶
