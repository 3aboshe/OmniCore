# OmniCore MENA - Backend Module Structure

## Executive Summary

OmniCore's backend is built on NestJS with a modular architecture following Domain-Driven Design (DDD) principles. The system is organized into feature modules with clear separation of concerns, supporting multi-tenancy, offline-first operations, and extensive customization for Iraqi businesses.

---

## Directory Structure

```
backend/
├── src/
│   ├── main.ts                    # Application entry point
│   ├── app.module.ts              # Root module
│   ├── config/                    # Configuration files
│   │   ├── database.config.ts     # Database configuration
│   │   ├── redis.config.ts        # Redis configuration
│   │   ├── s3.config.ts           # File storage config
│   │   └── validation.config.ts   # Validation rules
│   │
│   ├── common/                    # Shared utilities
│   │   ├── decorators/
│   │   │   ├── organization.decorator.ts    # Organization context
│   │   │   ├── user.decorator.ts            # User context
│   │   │   ├── roles.decorator.ts           # Role-based access
│   │   │   └── permissions.decorator.ts     # Permission-based access
│   │   │
│   │   ├── guards/
│   │   │   ├── auth.guard.ts                # JWT authentication
│   │   │   ├── roles.guard.ts               # Role authorization
│   │   │   ├── policies.guard.ts            # Policy evaluation
│   │   │   └── organization.guard.ts        # Tenant isolation
│   │   │
│   │   ├── interceptors/
│   │   │   ├── logging.interceptor.ts       # Request logging
│   │   │   ├── audit.interceptor.ts         # Audit trail
│   │   │   ├── transform.interceptor.ts     # Response transformation
│   │   │   └── cache.interceptor.ts         # Response caching
│   │   │
│   │   ├── filters/
│   │   │   ├── http-exception.filter.ts    # Global exception handling
│   │   │   └── validation.filter.ts         # Validation errors
│   │   │
│   │   ├── pipes/
│   │   │   ├── validation.pipe.ts           # Input validation
│   │   │   ├── transform.pipe.ts            # Data transformation
│   │   │   └── parse-int.pipe.ts            # Type parsing
│   │   │
│   │   ├── middlewares/
│   │   │   ├── organization.middleware.ts   # Organization context
│   │   │   ├── correlation-id.middleware.ts # Request correlation
│   │   │   └── rate-limit.middleware.ts     # Rate limiting
│   │   │
│   │   ├── constants/
│   │   │   ├── roles.constants.ts           # Role definitions
│   │   │   ├── permissions.constants.ts     # Permission definitions
│   │   │   └── status.constants.ts          # Status codes
│   │   │
│   │   ├── utils/
│   │   │   ├── date.util.ts                 # Date utilities
│   │   │   ├── currency.util.ts             # IQD currency utilities
│   │   │   ├── encryption.util.ts           # Encryption/decryption
│   │   │   └── qr-code.util.ts              # QR code generation
│   │   │
│   │   └── types/
│   │       ├── api.types.ts                 # API response types
│   │       ├── pagination.types.ts          # Pagination types
│   │       └── filter.types.ts              # Filter types
│   │
│   ├── auth/                      # Authentication module
│   │   ├── auth.module.ts
│   │   ├── auth.controller.ts
│   │   ├── auth.service.ts
│   │   ├── dto/
│   │   │   ├── login.dto.ts
│   │   │   ├── register.dto.ts
│   │   │   ├── refresh-token.dto.ts
│   │   │   ├── forgot-password.dto.ts
│   │   │   └── reset-password.dto.ts
│   │   │
│   │   ├── strategies/
│   │   │   ├── jwt.strategy.ts              # JWT strategy
│   │   │   ├── jwt-refresh.strategy.ts      # Refresh token strategy
│   │   │   └── local.strategy.ts            # Local strategy
│   │   │
│   │   └── guards/
│   │       └── jwt-auth.guard.ts
│   │
│   ├── users/                     # User management
│   │   ├── users.module.ts
│   │   ├── users.controller.ts
│   │   ├── users.service.ts
│   │   ├── dto/
│   │   │   ├── create-user.dto.ts
│   │   │   ├── update-user.dto.ts
│   │   │   ├── change-password.dto.ts
│   │   │   └── user-query.dto.ts
│   │   │
│   │   └── entities/
│   │       └── user.entity.ts
│   │
│   ├── organizations/             # Organization management
│   │   ├── organizations.module.ts
│   │   ├── organizations.controller.ts
│   │   ├── organizations.service.ts
│   │   ├── dto/
│   │   │   ├── create-organization.dto.ts
│   │   │   ├── update-organization.dto.ts
│   │   │   └── organization-settings.dto.ts
│   │   │
│   │   └── entities/
│   │       └── organization.entity.ts
│   │
│   ├── branches/                  # Branch management
│   │   ├── branches.module.ts
│   │   ├── branches.controller.ts
│   │   ├── branches.service.ts
│   │   ├── dto/
│   │   │   ├── create-branch.dto.ts
│   │   │   └── update-branch.dto.ts
│   │   │
│   │   └── entities/
│   │       └── branch.entity.ts
│   │
│   ├── roles-policies/            # RBAC & Policy engine
│   │   ├── roles-policies.module.ts
│   │   ├── roles/
│   │   │   ├── roles.controller.ts
│   │   │   ├── roles.service.ts
│   │   │   └── dto/
│   │   │       ├── create-role.dto.ts
│   │   │       └── update-role.dto.ts
│   │   │
│   │   ├── policies/
│   │   │   ├── policies.controller.ts
│   │   │   ├── policies.service.ts
│   │   │   ├── policy-engine.service.ts    # Policy evaluation engine
│   │   │   └── dto/
│   │   │       ├── create-policy.dto.ts
│   │   │       └── update-policy.dto.ts
│   │   │
│   │   └── entities/
│   │       ├── role.entity.ts
│   │       └── policy.entity.ts
│   │
│   ├── customers/                 # Customer management
│   │   ├── customers.module.ts
│   │   ├── customers.controller.ts
│   │   ├── customers.service.ts
│   │   ├── dto/
│   │   │   ├── create-customer.dto.ts
│   │   │   ├── update-customer.dto.ts
│   │   │   └── customer-query.dto.ts
│   │   │
│   │   ├── entities/
│   │   │   └── customer.entity.ts
│   │   │
│   │   └── services/
│   │       └── credit.service.ts           # Credit management
│   │
│   ├── suppliers/                 # Supplier management
│   │   ├── suppliers.module.ts
│   │   ├── suppliers.controller.ts
│   │   ├── suppliers.service.ts
│   │   ├── dto/
│   │   │   ├── create-supplier.dto.ts
│   │   │   └── update-supplier.dto.ts
│   │   │
│   │   └── entities/
│   │       └── supplier.entity.ts
│   │
│   ├── inventory/                 # Product & inventory management
│   │   ├── inventory.module.ts
│   │   ├── products/
│   │   │   ├── products.controller.ts
│   │   │   ├── products.service.ts
│   │   │   ├── dto/
│   │   │   │   ├── create-product.dto.ts
│   │   │   │   ├── update-product.dto.ts
│   │   │   │   └── product-query.dto.ts
│   │   │   │
│   │   │   └── entities/
│   │   │       └── product.entity.ts
│   │   │
│   │   ├── categories/
│   │   │   ├── categories.controller.ts
│   │   │   ├── categories.service.ts
│   │   │   └── entities/
│   │   │       └── category.entity.ts
│   │   │
│   │   ├── stock/
│   │   │   ├── stock.controller.ts
│   │   │   ├── stock.service.ts
│   │   │   ├── dto/
│   │   │   │   ├── stock-movement.dto.ts
│   │   │   │   └── stock-adjustment.dto.ts
│   │   │   │
│   │   │   └── entities/
│   │   │       └── stock-movement.entity.ts
│   │   │
│   │   └── services/
│   │       ├── barcode.service.ts          # Barcode generation
│   │       ├── low-stock.service.ts        # Low stock alerts
│   │       └── inventory-sync.service.ts   # Sync inventory
│   │
│   ├── sales/                     # Sales & invoicing
│   │   ├── sales.module.ts
│   │   ├── invoices/
│   │   │   ├── invoices.controller.ts
│   │   │   ├── invoices.service.ts
│   │   │   ├── invoice-generator.service.ts # PDF generation
│   │   │   ├── dto/
│   │   │   │   ├── create-invoice.dto.ts
│   │   │   │   ├── update-invoice.dto.ts
│   │   │   │   └── invoice-query.dto.ts
│   │   │   │
│   │   │   └── entities/
│   │   │       ├── invoice.entity.ts
│   │   │       ├── invoice-item.entity.ts
│   │   │       └── payment.entity.ts
│   │   │
│   │   ├── pos/                   # Point of sale
│   │   │   ├── pos.controller.ts
│   │   │   ├── pos.service.ts
│   │   │   └── dto/
│   │   │       ├── quick-sale.dto.ts
│   │   │       └── return.dto.ts
│   │   │
│   │   └── services/
│   │       ├── pricing.service.ts          # Dynamic pricing
│   │       ├── discount.service.ts         # Discount calculations
│   │       └── tax.service.ts              # Tax calculations
│   │
│   ├── purchase-orders/           # Purchase orders
│   │   ├── purchase-orders.module.ts
│   │   ├── purchase-orders.controller.ts
│   │   ├── purchase-orders.service.ts
│   │   ├── dto/
│   │   │   ├── create-purchase-order.dto.ts
│   │   │   ├── update-purchase-order.dto.ts
│   │   │   └── purchase-order-query.dto.ts
│   │   │
│   │   └── entities/
│   │       ├── purchase-order.entity.ts
│   │       └── purchase-order-item.entity.ts
│   │
│   ├── workflows/                 # Workflow engine
│   │   ├── workflows.module.ts
│   │   ├── workflows.controller.ts
│   │   ├── workflows.service.ts
│   │   ├── state-machine.service.ts        # State machine engine
│   │   ├── dto/
│   │   │   ├── create-workflow.dto.ts
│   │   │   ├── transition.dto.ts
│   │   │   └── workflow-definition.dto.ts
│   │   │
│   │   └── entities/
│   │       ├── workflow.entity.ts
│   │       └── workflow-instance.entity.ts
│   │
│   ├── reports/                   # Reporting & analytics
│   │   ├── reports.module.ts
│   │   ├── reports.controller.ts
│   │   ├── reports.service.ts
│   │   ├── report-builder.service.ts       # Dynamic report builder
│   │   ├── dto/
│   │   │   ├── sales-report.dto.ts
│   │   │   ├── inventory-report.dto.ts
│   │   │   ├── customer-report.dto.ts
│   │   │   └── custom-report.dto.ts
│   │   │
│   │   └── generators/
│   │       ├── pdf-generator.service.ts
│   │       ├── excel-generator.service.ts
│   │       └── csv-generator.service.ts
│   │
│   ├── sync/                      # Offline sync engine
│   │   ├── sync.module.ts
│   │   ├── sync.controller.ts
│   │   ├── sync.service.ts
│   │   ├── conflict-resolution.service.ts  # Conflict resolution
│   │   ├── dto/
│   │   │   ├── sync-push.dto.ts
│   │   │   ├── sync-pull.dto.ts
│   │   │   └── sync-status.dto.ts
│   │   │
│   │   └── entities/
│   │       ├── sync-operation.entity.ts
│   │       └── sync-metadata.entity.ts
│   │
│   ├── notifications/             # Notification system
│   │   ├── notifications.module.ts
│   │   ├── notifications.controller.ts
│   │   ├── notifications.service.ts
│   │   ├── email.service.ts               # Email notifications
│   │   ├── sms.service.ts                 # SMS notifications
│   │   ├── push.service.ts                # Push notifications
│   │   ├── whatsapp.service.ts            # WhatsApp integration
│   │   │
│   │   ├── templates/
│   │   │   ├── email-templates/
│   │   │   │   ├── invoice-approved.ar.html
│   │   │   │   ├── invoice-approved.en.html
│   │   │   │   ├── low-stock.ar.html
│   │   │   │   └── low-stock.en.html
│   │   │   │
│   │   │   └── sms-templates/
│   │   │       ├── invoice-approved.ar.txt
│   │   │       └── invoice-approved.en.txt
│   │   │
│   │   └── dto/
│   │       ├── send-notification.dto.ts
│   │       └── notification-template.dto.ts
│   │
│   ├── files/                     # File management
│   │   ├── files.module.ts
│   │   ├── files.controller.ts
│   │   ├── files.service.ts
│   │   ├── upload.service.ts               # File upload
│   │   ├── image-processor.service.ts      # Image processing
│   │   ├── dto/
│   │   │   ├── upload-file.dto.ts
│   │   │   └── file-query.dto.ts
│   │   │
│   │   └── entities/
│   │       └── file.entity.ts
│   │
│   ├── audit/                     # Audit logging
│   │   ├── audit.module.ts
│   │   ├── audit.controller.ts
│   │   ├── audit.service.ts
│   │   ├── audit-logger.service.ts         # Audit trail
│   │   ├── log-parser.service.ts           # Parse audit logs
│   │   ├── dto/
│   │   │   ├── audit-query.dto.ts
│   │   │   └── audit-report.dto.ts
│   │   │
│   │   └── entities/
│   │       └── audit-log.entity.ts
│   │
│   ├── extensions/                # Extension system
│   │   ├── extensions.module.ts
│   │   ├── extensions.controller.ts
│   │   ├── extensions.service.ts
│   │   ├── plugin-manager.service.ts       # Plugin management
│   │   ├── sandbox.service.ts              # Extension sandbox
│   │   ├── dto/
│   │   │   ├── install-extension.dto.ts
│   │   │   └── extension-config.dto.ts
│   │   │
│   │   └── entities/
│   │       ├── extension.entity.ts
│   │       └── extension-config.entity.ts
│   │
│   ├── customization/             # Custom fields & terminology
│   │   ├── customization.module.ts
│   │   ├── custom-fields/
│   │   │   ├── custom-fields.controller.ts
│   │   │   ├── custom-fields.service.ts
│   │   │   ├── dynamic-form.service.ts      # Dynamic form builder
│   │   │   └── dto/
│   │   │       ├── create-custom-field.dto.ts
│   │   │       └── custom-field-value.dto.ts
│   │   │
│   │   ├── terminology/
│   │   │   ├── terminology.controller.ts
│   │   │   ├── terminology.service.ts
│   │   │   └── dto/
│   │   │       └── update-terminology.dto.ts
│   │   │
│   │   └── entities/
│   │       ├── custom-field.entity.ts
│   │       ├── custom-field-value.entity.ts
│   │       └── terminology.entity.ts
│   │
│   └── database/                  # Database utilities
│       ├── database.module.ts
│       ├── prisma/
│       │   ├── prisma.module.ts
│       │   ├── prisma.service.ts
│       │   └── prisma.middleware.ts        # RLS middleware
│       │
│       └── migrations/
│           └── seed/
│               ├── data/
│               │   ├── roles.seeds.ts
│               │   ├── permissions.seeds.ts
│               │   └── business-types.seeds.ts
│               │
│               └── seeds.ts
│
├── prisma/
│   ├── schema.prisma
│   ├── migrations/
│   └── seed.ts
│
├── test/
│   ├── unit/                      # Unit tests
│   ├── integration/               # Integration tests
│   └── e2e/                       # End-to-end tests
│
├── scripts/
│   ├── build.sh
│   ├── start.sh
│   ├── migrate.sh
│   └── seed.sh
│
├── docker/
│   ├── Dockerfile
│   ├── docker-compose.yml
│   └── nginx.conf
│
└── docs/
    ├── api/
    │   ├── openapi.json
    │   └── openapi.yaml
    └── development/
        ├── setup.md
        ├── testing.md
        └── deployment.md
```

---

## Module Architecture

### Core Modules

#### 1. Auth Module
```typescript
// auth/auth.module.ts
@Module({
  imports: [
    UsersModule,
    PassportModule,
    JwtModule.registerAsync({
      useFactory: () => ({
        secret: process.env.JWT_SECRET,
        signOptions: {
          expiresIn: '15m',
        },
      }),
    }),
    JwtRefreshModule.registerAsync({
      useFactory: () => ({
        secret: process.env.JWT_REFRESH_SECRET,
        signOptions: {
          expiresIn: '7d',
        },
      }),
    }),
  ],
  controllers: [AuthController],
  providers: [
    AuthService,
    LocalStrategy,
    JwtStrategy,
    JwtRefreshStrategy,
  ],
  exports: [AuthService],
})
export class AuthModule {}
```

**Features:**
- JWT authentication with refresh tokens
- Multi-factor authentication support
- Session management
- Password reset flow
- OAuth integration (Google, Microsoft)

#### 2. Users Module
```typescript
// users/users.module.ts
@Module({
  imports: [PrismaModule],
  controllers: [UsersController],
  providers: [UsersService],
  exports: [UsersService],
})
export class UsersModule {}

// users/users.service.ts
@Injectable()
export class UsersService {
  constructor(private prisma: PrismaService) {}

  async create(createUserDto: CreateUserDto): Promise<User> {
    // Hash password
    const hashedPassword = await bcrypt.hash(createUserDto.password, 12);

    // Create user with organization context
    return this.prisma.user.create({
      data: {
        ...createUserDto,
        passwordHash: hashedPassword,
        organizationId: this.organizationContext.getOrganizationId(),
      },
    });
  }

  async findAll(query: UserQueryDto): Promise<PaginatedResult<User>> {
    const { page, limit, search, role, isActive } = query;

    const where = {
      organizationId: this.organizationContext.getOrganizationId(),
      ...(search && {
        OR: [
          { firstName: { contains: search, mode: 'insensitive' } },
          { lastName: { contains: search, mode: 'insensitive' } },
          { email: { contains: search, mode: 'insensitive' } },
        ],
      }),
      ...(role && { role }),
      ...(isActive !== undefined && { isActive }),
    };

    const [users, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        skip: (page - 1) * limit,
        take: limit,
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.user.count({ where }),
    ]);

    return {
      data: users,
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }
}
```

#### 3. Organizations Module
```typescript
// organizations/organizations.module.ts
@Module({
  imports: [PrismaModule, BranchesModule],
  controllers: [OrganizationsController],
  providers: [OrganizationsService],
  exports: [OrganizationsService],
})
export class OrganizationsModule {}

// organizations/organizations.service.ts
@Injectable()
export class OrganizationsService {
  constructor(
    private prisma: PrismaService,
    private branchesService: BranchesService,
  ) {}

  async create(createOrgDto: CreateOrganizationDto): Promise<Organization> {
    return this.prisma.$transaction(async (tx) => {
      // Create organization
      const organization = await tx.organization.create({
        data: {
          ...createOrgDto,
          // Apply business type-specific settings
          settings: this.getDefaultSettings(createOrgDto.businessType),
        },
      });

      // Create default branch
      await tx.branch.create({
        data: {
          organizationId: organization.id,
          name: 'Main Branch',
          code: 'MAIN',
          isActive: true,
        },
      });

      // Create default roles
      await this.createDefaultRoles(tx, organization.id, createOrgDto.businessType);

      return organization;
    });
  }

  private getDefaultSettings(businessType: string): Json {
    const settings = {
      currency: 'IQD',
      timezone: 'Asia/Baghdad',
      language: 'ar',
    };

    switch (businessType) {
      case 'pharmacy':
        return {
          ...settings,
          features: {
            prescriptions: true,
            drugInteractions: true,
            controlledSubstances: true,
          },
        };
      case 'restaurant':
        return {
          ...settings,
          features: {
            tableManagement: true,
            kitchenDisplay: true,
            menuItems: true,
          },
        };
      // Add other business types
      default:
        return settings;
    }
  }
}
```

### Business Modules

#### 4. Sales Module
```typescript
// sales/sales.module.ts
@Module({
  imports: [
    PrismaModule,
    InventoryModule,
    CustomersModule,
    WorkflowsModule,
    NotificationsModule,
  ],
  controllers: [InvoicesController],
  providers: [
    InvoicesService,
    InvoiceGeneratorService,
    PricingService,
    DiscountService,
  ],
  exports: [InvoicesService],
})
export class SalesModule {}

// sales/invoices/invoices.service.ts
@Injectable()
export class InvoicesService {
  constructor(
    private prisma: PrismaService,
    private workflowsService: WorkflowsService,
    private notificationsService: NotificationsService,
  ) {}

  async create(createInvoiceDto: CreateInvoiceDto): Promise<Invoice> {
    const organizationId = this.organizationContext.getOrganizationId();

    return this.prisma.$transaction(async (tx) => {
      // Calculate totals
      const items = await Promise.all(
        createInvoiceDto.items.map(async (item) => {
          const product = await tx.product.findFirst({
            where: {
              id: item.productId,
              organizationId,
            },
          });

          if (!product) {
            throw new NotFoundException('Product not found');
          }

          const lineTotal = item.quantity * item.unitPrice;
          const discountAmount = lineTotal * (item.discountPercent || 0) / 100;
          const taxableAmount = lineTotal - discountAmount;
          const taxAmount = taxableAmount * (item.taxPercent || 0) / 100;

          return {
            productId: item.productId,
            description: item.description || product.name,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            discountPercent: item.discountPercent,
            taxPercent: item.taxPercent,
            lineTotal: lineTotal - discountAmount + taxAmount,
          };
        }),
      );

      const subtotal = items.reduce((sum, item) => sum + item.lineTotal, 0);
      const totalAmount = subtotal;

      // Create invoice
      const invoice = await tx.invoice.create({
        data: {
          organizationId,
          branchId: createInvoiceDto.branchId,
          invoiceNumber: await this.generateInvoiceNumber(tx, organizationId),
          customerId: createInvoiceDto.customerId,
          subtotal,
          totalAmount,
          createdById: this.userContext.getUserId(),
          items: {
            create: items,
          },
        },
        include: {
          items: true,
          customer: true,
        },
      });

      // Update inventory
      await this.updateInventory(tx, organizationId, items);

      // Process workflow
      await this.workflowsService.processInvoiceWorkflow(invoice.id, 'create');

      // Send notification
      await this.notificationsService.sendInvoiceCreated(invoice);

      return invoice;
    });
  }

  private async updateInventory(
    tx: Prisma.TransactionClient,
    organizationId: string,
    items: InvoiceItem[],
  ): Promise<void> {
    for (const item of items) {
      // Create stock movement
      await tx.stockMovement.create({
        data: {
          organizationId,
          branchId: this.branchContext.getBranchId(),
          productId: item.productId,
          type: 'out',
          quantity: -item.quantity,
          referenceType: 'invoice',
          referenceId: item.invoiceId,
        },
      });
    }
  }
}
```

#### 5. Inventory Module
```typescript
// inventory/inventory.module.ts
@Module({
  imports: [PrismaModule],
  controllers: [ProductsController, CategoriesController, StockController],
  providers: [
    ProductsService,
    CategoriesService,
    StockService,
    BarcodeService,
    LowStockService,
  ],
  exports: [ProductsService, StockService],
})
export class InventoryModule {}

// inventory/products/products.service.ts
@Injectable()
export class ProductsService {
  constructor(
    private prisma: PrismaService,
    private barcodeService: BarcodeService,
    private lowStockService: LowStockService,
  ) {}

  async create(createProductDto: CreateProductDto): Promise<Product> {
    const organizationId = this.organizationContext.getOrganizationId();

    // Generate SKU if not provided
    const sku = createProductDto.sku || await this.generateSKU(organizationId);

    // Generate barcode
    const barcode = await this.barcodeService.generateBarcode();

    return this.prisma.product.create({
      data: {
        ...createProductDto,
        sku,
        barcode,
        organizationId,
      },
    });
  }

  async search(query: string): Promise<Product[]> {
    const organizationId = this.organizationContext.getOrganizationId();

    return this.prisma.product.findMany({
      where: {
        organizationId,
        isActive: true,
        OR: [
          {
            name: {
              contains: query,
              mode: 'insensitive',
            },
          },
          {
            sku: {
              contains: query,
              mode: 'insensitive',
            },
          },
          {
            barcode: {
              contains: query,
            },
          },
        ],
      },
      take: 50, // Limit results
    });
  }

  async getLowStock(): Promise<Product[]> {
    const organizationId = this.organizationContext.getOrganizationId();

    return this.prisma.product.findMany({
      where: {
        organizationId,
        trackInventory: true,
        isActive: true,
        // Using raw query for comparison
        // WHERE stock < reorder_point
      },
    });
  }
}
```

### Customization Modules

#### 6. Custom Fields Module
```typescript
// customization/custom-fields/custom-fields.module.ts
@Module({
  imports: [PrismaModule],
  controllers: [CustomFieldsController],
  providers: [CustomFieldsService, DynamicFormService],
  exports: [CustomFieldsService],
})
export class CustomFieldsModule {}

// customization/custom-fields/custom-fields.service.ts
@Injectable()
export class CustomFieldsService {
  constructor(private prisma: PrismaService) {}

  async create(createFieldDto: CreateCustomFieldDto): Promise<CustomField> {
    const organizationId = this.organizationContext.getOrganizationId();

    // Validate field type
    this.validateFieldType(createFieldDto.fieldType);

    return this.prisma.customField.create({
      data: {
        ...createFieldDto,
        organizationId,
      },
    });
  }

  async getFormSchema(entityType: string): Promise<FormSchema> {
    const organizationId = this.organizationContext.getOrganizationId();

    const [standardFields, customFields] = await Promise.all([
      this.getStandardFields(entityType),
      this.prisma.customField.findMany({
        where: {
          organizationId,
          entityType,
        },
        orderBy: { order: 'asc' },
      }),
    ]);

    return {
      entityType,
      fields: [...standardFields, ...customFields],
    };
  }

  async setFieldValue(
    entityId: string,
    fieldKey: string,
    value: any,
  ): Promise<void> {
    const organizationId = this.organizationContext.getOrganizationId();

    const customField = await this.prisma.customField.findFirst({
      where: {
        organizationId,
        fieldKey,
      },
    });

    if (!customField) {
      throw new NotFoundException('Custom field not found');
    }

    // Validate value
    this.validateFieldValue(customField, value);

    await this.prisma.customFieldValue.upsert({
      where: {
        customFieldId_entityId: {
          customFieldId: customField.id,
          entityId,
        },
      },
      create: {
        customFieldId: customField.id,
        entityId,
        value,
      },
      update: {
        value,
      },
    });
  }
}
```

#### 7. Workflows Module
```typescript
// workflows/workflows.module.ts
@Module({
  imports: [PrismaModule],
  controllers: [WorkflowsController],
  providers: [WorkflowsService, StateMachineService],
  exports: [WorkflowsService],
})
export class WorkflowsModule {}

// workflows/workflows.service.ts
@Injectable()
export class WorkflowsService {
  constructor(
    private prisma: PrismaService,
    private stateMachineService: StateMachineService,
  ) {}

  async create(createWorkflowDto: CreateWorkflowDto): Promise<Workflow> {
    const organizationId = this.organizationContext.getOrganizationId();

    // Validate workflow definition
    this.stateMachineService.validateDefinition(createWorkflowDto.definition);

    return this.prisma.workflow.create({
      data: {
        ...createWorkflowDto,
        organizationId,
      },
    });
  }

  async transition(
    entityId: string,
    transitionName: string,
  ): Promise<WorkflowInstance> {
    // Get workflow instance
    const instance = await this.prisma.workflowInstance.findUnique({
      where: { entityId },
      include: { workflow: true },
    });

    if (!instance) {
      throw new NotFoundException('Workflow instance not found');
    }

    // Get current state
    const currentState = instance.currentState;

    // Find transition
    const transition = this.stateMachineService.findTransition(
      instance.workflow.definition,
      currentState,
      transitionName,
    );

    if (!transition) {
      throw new BadRequestException('Invalid transition');
    }

    // Validate transition conditions
    await this.validateTransitionConditions(instance, transition);

    // Execute transition
    const newState = transition.to;

    // Update instance
    const history = [...instance.history, {
      from: currentState,
      to: newState,
      transition: transitionName,
      timestamp: new Date(),
      userId: this.userContext.getUserId(),
    }];

    return this.prisma.workflowInstance.update({
      where: { entityId },
      data: {
        currentState: newState,
        history,
        updatedAt: new Date(),
      },
    });
  }

  async processInvoiceWorkflow(invoiceId: string, action: string): Promise<void> {
    const invoice = await this.prisma.invoice.findUnique({
      where: { id: invoiceId },
    });

    if (!invoice) return;

    // Find workflow for invoices
    const workflow = await this.prisma.workflow.findFirst({
      where: {
        entityType: 'invoice',
        isActive: true,
      },
    });

    if (!workflow) return;

    // Create or update workflow instance
    await this.prisma.workflowInstance.upsert({
      where: { entityId: invoiceId },
      create: {
        workflowId: workflow.id,
        entityId: invoiceId,
        currentState: workflow.initialState,
        history: [],
      },
      update: {},
    });

    // Process based on action
    if (action === 'create' && invoice.status === 'draft') {
      await this.transition(invoiceId, 'submit');
    }
  }
}
```

### Sync Module

#### 8. Sync Module
```typescript
// sync/sync.module.ts
@Module({
  imports: [PrismaModule],
  controllers: [SyncController],
  providers: [
    SyncService,
    ConflictResolutionService,
  ],
  exports: [SyncService],
})
export class SyncModule {}

// sync/sync.service.ts
@Injectable()
export class SyncService {
  constructor(
    private prisma: PrismaService,
    private conflictResolutionService: ConflictResolutionService,
  ) {}

  async pushOperations(operations: SyncOperationDto[]): Promise<SyncResult> {
    const organizationId = this.organizationContext.getOrganizationId();
    const userId = this.userContext.getUserId();

    const results: SyncOperationResult[] = [];

    for (const operation of operations) {
      try {
        // Check for conflicts
        const conflict = await this.detectConflict(
          organizationId,
          operation.entityType,
          operation.entityId,
          operation.version,
        );

        if (conflict) {
          // Attempt automatic resolution
          const resolved = await this.conflictResolutionService.resolve(
            operation,
            conflict,
          );

          if (resolved) {
            results.push({
              entityId: operation.entityId,
              status: 'synced',
              version: resolved.version,
            });
          } else {
            results.push({
              entityId: operation.entityId,
              status: 'conflict',
              conflict: conflict,
            });
          }
        } else {
          // Apply operation
          await this.applyOperation(operation, organizationId, userId);

          results.push({
            entityId: operation.entityId,
            status: 'synced',
            version: operation.version,
          });
        }
      } catch (error) {
        results.push({
          entityId: operation.entityId,
          status: 'failed',
          error: error.message,
        });
      }
    }

    return { results };
  }

  async pullChanges(lastSyncTimestamp: Date): Promise<SyncPullResult> {
    const organizationId = this.organizationContext.getOrganizationId();

    // Get changes since last sync
    const changes = await this.prisma.syncMetadata.findMany({
      where: {
        organizationId,
        lastModified: {
          gt: lastSyncTimestamp,
        },
      },
      orderBy: { lastModified: 'asc' },
    });

    // Group by entity type
    const changesByType = this.groupChangesByType(changes);

    // Fetch actual data
    const data = await this.fetchEntityData(organizationId, changesByType);

    return {
      timestamp: new Date(),
      changes: data,
    };
  }

  private async detectConflict(
    organizationId: string,
    entityType: string,
    entityId: string,
    clientVersion: number,
  ): Promise<SyncConflict | null> {
    const metadata = await this.prisma.syncMetadata.findUnique({
      where: {
        organizationId_entityType_entityId: {
          organizationId,
          entityType,
          entityId,
        },
      },
    });

    if (!metadata) {
      return null;
    }

    if (metadata.version > clientVersion) {
      return {
        entityType,
        entityId,
        serverVersion: metadata.version,
        clientVersion,
        lastModified: metadata.lastModified,
      };
    }

    return null;
  }
}
```

---

## Guards & Interceptors

### Auth Guard
```typescript
// common/guards/jwt-auth.guard.ts
@Injectable()
export class JwtAuthGuard extends AuthGuard('jwt') {
  constructor(private reflector: Reflector) {
    super();
  }

  canActivate(context: ExecutionContext) {
    const isPublic = this.reflector.getAllAndOverride<boolean>('isPublic', [
      context.getHandler(),
      context.getClass(),
    ]);

    if (isPublic) {
      return true;
    }

    return super.canActivate(context);
  }
}
```

### Roles Guard
```typescript
// common/guards/roles.guard.ts
@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredRoles = this.reflector.getAllAndOverride<string[]>('roles', [
      context.getHandler(),
      context.getClass(),
    ]);

    if (!requiredRoles) {
      return true;
    }

    const { user } = context.switchToHttp().getRequest();
    return requiredRoles.some((role) => user.role === role);
  }
}
```

### Policies Guard
```typescript
// common/guards/policies.guard.ts
@Injectable()
export class PoliciesGuard implements CanActivate {
  constructor(private reflector: Reflector, private policyEngine: PolicyEngine) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const policyRequirement = this.reflector.getAllAndOverride<PolicyRequirement>(
      'policy',
      [context.getHandler(), context.getClass()],
    );

    if (!policyRequirement) {
      return true;
    }

    const { user, params, body } = context.switchToHttp().getRequest();

    const contextData = {
      userId: user.id,
      userRole: user.role,
      organizationId: user.organizationId,
      branchId: user.branchId,
      resource: policyRequirement.resource,
      action: policyRequirement.action,
      resourceId: params.id,
      resourceData: body,
    };

    return this.policyEngine.evaluate(contextData);
  }
}
```

### Audit Interceptor
```typescript
// common/interceptors/audit.interceptor.ts
@Injectable()
export class AuditInterceptor implements NestInterceptor {
  constructor(private auditService: AuditService) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<any> {
    const request = context.switchToHttp().getRequest();
    const { method, url, user, body, params } = request;

    // Skip audit for certain endpoints
    if (this.shouldSkipAudit(url)) {
      return next.handle();
    }

    const auditData = {
      action: method.toLowerCase(),
      entity: this.extractEntityFromUrl(url),
      entityId: params.id,
      userId: user?.id,
      organizationId: user?.organizationId,
      changes: body,
      timestamp: new Date(),
    };

    // Log in background
    this.auditService.log(auditData).catch(console.error);

    return next.handle();
  }

  private shouldSkipAudit(url: string): boolean {
    const skipPaths = ['/health', '/metrics', '/sync/status'];
    return skipPaths.some((path) => url.startsWith(path));
  }

  private extractEntityFromUrl(url: string): string {
    // Extract entity name from URL
    const parts = url.split('/');
    return parts[2]; // /api/{entity}/...
  }
}
```

---

## DTOs (Data Transfer Objects)

### Create Invoice DTO
```typescript
// sales/invoices/dto/create-invoice.dto.ts
export class CreateInvoiceDto {
  @IsUUID()
  branchId: string;

  @IsUUID()
  customerId: string;

  @IsOptional()
  @IsDateString()
  dueDate?: string;

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateInvoiceItemDto)
  items: CreateInvoiceItemDto[];

  @IsOptional()
  @IsString()
  notes?: string;

  @IsOptional()
  @IsString()
  paymentMethod?: string;
}

export class CreateInvoiceItemDto {
  @IsUUID()
  productId: string;

  @IsString()
  @MinLength(1)
  description: string;

  @IsNumber()
  @Min(0.01)
  quantity: number;

  @IsNumber()
  @Min(0)
  unitPrice: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  @Max(100)
  discountPercent?: number;

  @IsOptional()
  @IsNumber()
  @Min(0)
  @Max(100)
  taxPercent?: number;
}
```

### Custom Field DTO
```typescript
// customization/custom-fields/dto/create-custom-field.dto.ts
export class CreateCustomFieldDto {
  @IsString()
  @IsIn(['product', 'customer', 'invoice', 'supplier', 'user'])
  entityType: string;

  @IsString()
  @Matches(/^[a-z_]+$/)
  fieldKey: string;

  @IsString()
  @IsIn([
    'text',
    'textarea',
    'number',
    'date',
    'datetime',
    'boolean',
    'email',
    'phone',
    'url',
    'currency',
    'select',
    'multi_select',
    'lookup',
  ])
  fieldType: string;

  @IsObject()
  @ValidateNested()
  @Type(() => TranslationDto)
  label: TranslationDto;

  @IsOptional()
  @IsObject()
  @ValidateNested()
  @Type(() => TranslationDto)
  helpText?: TranslationDto;

  @IsBoolean()
  @IsOptional()
  isRequired?: boolean;

  @IsBoolean()
  @IsOptional()
  isUnique?: boolean;

  @IsBoolean()
  @IsOptional()
  isReadOnly?: boolean;

  @IsOptional()
  @IsObject()
  defaultValue?: any;

  @IsOptional()
  @IsObject()
  validationRules?: any;

  @IsOptional()
  @IsObject()
  uiConfig?: any;

  @IsNumber()
  @IsOptional()
  order?: number;
}
```

---

## Pipes & Filters

### Validation Pipe
```typescript
// common/pipes/validation.pipe.ts
@Injectable()
export class ValidationPipe implements PipeTransform {
  constructor(private validatorOptions: ValidationPipeOptions) {}

  transform(value: any, metadata: ArgumentMetadata) {
    if (!this.validatorOptions.whitelist) {
      return value;
    }

    // Remove unknown properties
    const metatype = metadata.metatype;
    if (!metatype || !this.isFormData(metatype)) {
      return value;
    }

    const allowedProperties = this.getAllowedProperties(metatype);
    const sanitized = {};

    for (const property of allowedProperties) {
      if (value.hasOwnProperty(property)) {
        sanitized[property] = value[property];
      }
    }

    return sanitized;
  }

  private isFormData(metatype: any): boolean {
    const types = [String, Boolean, Number, Array, Object];
    return !types.includes(metatype);
  }

  private getAllowedProperties(metatype: any): string[] {
    // Get properties from DTO class
    const properties = [];
    // Implementation to extract properties
    return properties;
  }
}
```

### Transform Pipe
```typescript
// common/pipes/transform.pipe.ts
@Injectable()
export class TransformPipe implements PipeTransform {
  transform(value: any, metadata: ArgumentMetadata): any {
    const { type, data } = metadata;

    // Transform based on custom decorator
    if (type === ArgumentType.PARAM && data === 'id') {
      return this.parseUUID(value);
    }

    if (type === ArgumentType.PARAM && data === 'date') {
      return new Date(value);
    }

    if (type === ArgumentType.BODY && data === 'amount') {
      return this.parseCurrency(value);
    }

    return value;
  }

  private parseUUID(value: string): string {
    const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
    if (!uuidRegex.test(value)) {
      throw new BadRequestException('Invalid UUID');
    }
    return value;
  }

  private parseCurrency(value: any): number {
    if (typeof value === 'string') {
      // Remove IQD formatting
      return parseFloat(value.replace(/[^\d.-]/g, ''));
    }
    return value;
  }
}
```

---

## Middleware

### Organization Middleware
```typescript
// common/middleware/organization.middleware.ts
@Injectable()
export class OrganizationMiddleware implements NestMiddleware {
  constructor(private prisma: PrismaService) {}

  async use(req: Request, res: Response, next: NextFunction) {
    // Extract organization from header or subdomain
    const orgId = req.headers['x-organization-id'] as string;

    if (orgId) {
      // Validate organization exists
      const organization = await this.prisma.organization.findUnique({
        where: { id: orgId },
      });

      if (!organization) {
        throw new UnauthorizedException('Invalid organization');
      }

      // Attach to request
      (req as any).organization = organization;
    }

    next();
  }
}
```

---

## Module Dependencies

```
AppModule
├── AuthModule
├── UsersModule
├── OrganizationsModule
├── BranchesModule
├── RolesPoliciesModule
│   ├── RolesService
│   └── PoliciesService
├── CustomersModule
├── SuppliersModule
├── InventoryModule
│   ├── ProductsService
│   ├── CategoriesService
│   └── StockService
├── SalesModule
│   ├── InvoicesService
│   └── POSService
├── PurchaseOrdersModule
├── WorkflowsModule
│   └── StateMachineService
├── ReportsModule
│   └── ReportBuilderService
├── SyncModule
│   └── ConflictResolutionService
├── NotificationsModule
│   ├── EmailService
│   ├── SMSService
│   └── WhatsAppService
├── FilesModule
│   └── UploadService
├── AuditModule
│   └── AuditLoggerService
├── ExtensionsModule
│   └── PluginManagerService
├── CustomizationModule
│   ├── CustomFieldsService
│   └── TerminologyService
└── DatabaseModule
    └── PrismaService
```

---

## Error Handling

### Global Exception Filter
```typescript
// common/filters/http-exception.filter.ts
@Catch()
export class HttpExceptionFilter implements ExceptionFilter {
  catch(exception: unknown, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest<Request>();

    let status = 500;
    let message = 'Internal server error';

    if (exception instanceof HttpException) {
      status = exception.getStatus();
      const exceptionResponse = exception.getResponse();
      message = typeof exceptionResponse === 'string'
        ? exceptionResponse
        : (exceptionResponse as any).message;
    } else if (exception instanceof PrismaClientKnownRequestError) {
      status = 400;
      message = this.handlePrismaError(exception);
    }

    const errorResponse = {
      statusCode: status,
      message,
      timestamp: new Date().toISOString(),
      path: request.url,
      method: request.method,
    };

    // Log error
    console.error('Error:', errorResponse);

    response.status(status).json(errorResponse);
  }

  private handlePrismaError(error: PrismaClientKnownRequestError): string {
    switch (error.code) {
      case 'P2002':
        return 'A record with this data already exists';
      case 'P2025':
        return 'Record not found';
      default:
        return 'Database error';
    }
  }
}
```

---

## Testing Structure

### Unit Tests
```typescript
// users/users.service.spec.ts
describe('UsersService', () => {
  let service: UsersService;
  let prisma: PrismaService;

  beforeEach(async () => {
    const module = await Test.createTestingModule({
      providers: [
        UsersService,
        {
          provide: PrismaService,
          useValue: {
            user: {
              create: jest.fn(),
              findMany: jest.fn(),
              findUnique: jest.fn(),
            },
          },
        },
      ],
    }).compile();

    service = module.get<UsersService>(UsersService);
    prisma = module.get<PrismaService>(PrismaService);
  });

  it('should create a user', async () => {
    const createUserDto = {
      email: 'test@example.com',
      firstName: 'Test',
      lastName: 'User',
      password: 'password123',
      role: 'employee',
    };

    jest.spyOn(prisma.user, 'create').mockResolvedValue({
      id: '1',
      ...createUserDto,
      organizationId: 'org-1',
    });

    const result = await service.create(createUserDto);

    expect(result).toBeDefined();
    expect(result.email).toBe(createUserDto.email);
  });
});
```

---

## Conclusion

OmniCore's backend module structure provides:

1. **Clear Separation**: Each feature in its own module
2. **Single Responsibility**: Each service has one clear purpose
3. **Dependency Injection**: All dependencies injected via NestJS
4. **Reusability**: Common utilities in shared modules
5. **Testability**: Each module easily testable in isolation
6. **Scalability**: Easy to add new features and modules
7. **Security**: Guards, interceptors, and middleware for security
8. **Audit Trail**: Comprehensive logging and auditing
9. **Customization**: Dynamic forms and workflows
10. **Offline Support**: Sync engine with conflict resolution

The architecture supports all 8 Iraqi business types through modular, configurable services.

**Next Steps**: Proceed to Deliverable #10 - API Contract (OpenAPI)
