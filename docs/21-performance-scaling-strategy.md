# OmniCore MENA - Performance & Scaling Strategy

## Executive Summary

This document outlines the comprehensive performance and scaling strategy for OmniCore MENA, designed to support growth from hundreds to thousands of Iraqi businesses. The strategy covers vertical and horizontal scaling, database optimization, caching layers, performance monitoring, and cost optimization across all system components.

**Performance Targets:**
- API Response Time: < 200ms (p95), < 500ms (p99)
- Database Query Time: < 50ms (p95), < 100ms (p99)
- Page Load Time: < 2 seconds (initial), < 500ms (subsequent)
- Mobile App Launch Time: < 2 seconds cold, < 500ms warm
- Concurrent Users: 10,000+ per region
- Database Connections: 5,000+ per cluster
- Throughput: 100,000+ requests/minute
- Availability: 99.9% uptime SLA

---

## 1. Performance Requirements & SLAs

### 1.1 Response Time SLAs

**API Endpoints:**
- Authentication endpoints: < 200ms
- Read operations: < 300ms
- Write operations: < 500ms
- Complex queries: < 1 second
- Report generation: < 5 seconds

**Frontend:**
- Initial page load: < 2 seconds
- Subsequent navigation: < 500ms
- Form submission feedback: < 200ms
- Search results: < 300ms
- Dashboard metrics: < 1 second

**Mobile App:**
- Cold start: < 2 seconds
- Warm start: < 500ms
- Screen transitions: < 200ms
- Data sync: < 5 seconds (background)
- Offline operation: Instant

### 1.2 Throughput Targets

| Component | Target | Burst | Measurement |
|-----------|--------|-------|-------------|
| API Gateway | 100,000 req/min | 150,000 req/min | Requests/minute |
| Authentication | 50,000 auth/min | 75,000 auth/min | Logins/minute |
| Database | 10,000 queries/sec | 15,000 queries/sec | Queries/second |
| Cache | 1M ops/sec | 1.5M ops/sec | Operations/second |
| Storage | 1GB/sec read | 1.5GB/sec read | Bandwidth |

---

## 2. Architecture Overview

### 2.1 Scalable Architecture

```
                           ┌─────────────────┐
                           │   Load Balancer │
                           │   (AWS ALB)     │
                           └────────┬────────┘
                                    │
                    ┌───────────────┴───────────────┐
                    │                               │
            ┌───────▼────────┐              ┌───────▼────────┐
            │ API Server 1   │              │ API Server 2   │
            │ (NestJS)       │              │ (NestJS)       │
            └───────┬────────┘              └───────┬────────┘
                    │                               │
                    └───────────────┬───────────────┘
                                    │
            ┌───────────────────────┴───────────────────────┐
            │               Cache Layer                      │
            │            (Redis Cluster)                     │
            └───────────────────────┬────────────────────────┘
                                    │
            ┌───────────────────────┴───────────────────────┐
            │            Database Cluster                   │
            │  ┌──────────┐  ┌──────────┐  ┌──────────┐     │
            │  │ Primary  │  │ Replica 1│  │ Replica 2│     │
            │  │ PostgreSQL│  │PostgreSQL│  │PostgreSQL│     │
            │  └──────────┘  └──────────┘  └──────────┘     │
            └────────────────────────────────────────────────┘
```

### 2.2 Multi-Region Architecture

```
                    ┌─────────────────┐
                    │   DNS (Route53)  │
                    │   Geo-routing   │
                    └────────┬────────┘
                             │
        ┌────────────────────┴────────────────────┐
        │                                         │
┌───────▼────────┐                      ┌────────▼────────┐
│  Iraq Region   │                      │  UAE Region     │
│                │                      │                 │
│ ┌────────────┐ │                      │ ┌────────────┐ │
│ │Load Balancer│ │                      │ │Load Balancer│ │
│ └──────┬─────┘ │                      │ └──────┬─────┘ │
│        │       │                      │        │       │
│ ┌──────▼───┐  │                      │ ┌──────▼───┐  │
│ │API Servers│  │                      │ │API Servers│  │
│ │ (Auto    │  │                      │ │ (Auto    │  │
│ │Scaling)  │  │                      │ │Scaling)  │  │
│ └──────┬───┘  │                      │ └──────┬───┘  │
│        │       │                      │        │       │
│ ┌──────▼───┐  │                      │ ┌──────▼───┐  │
│ │PostgreSQL│  │                      │ │PostgreSQL│  │
│ │Cluster   │  │                      │ │Cluster   │  │
│ └──────────┘  │                      │ └──────────┘  │
└───────────────┘                      └───────────────┘
        │                                       │
        └───────────────┬───────────────────────┘
                        │
              ┌─────────▼──────────┐
              │  Cross-Region      │
              │  Replication       │
              └────────────────────┘
```

---

## 3. Database Performance Optimization

### 3.1 Query Optimization

**Indexing Strategy:**

```sql
-- Primary indexes for multi-tenant queries
CREATE INDEX CONCURRENTLY idx_customers_org_id
  ON customers(organization_id, created_at DESC);

CREATE INDEX CONCURRENTLY idx_products_org_category
  ON products(organization_id, category, name);

CREATE INDEX CONCURRENTLY idx_invoices_org_status_date
  ON invoices(organization_id, status, issue_date DESC);

CREATE INDEX CONCURRENTLY idx_invoice_items_invoice_id
  ON invoice_items(invoice_id);

-- Partial indexes for active records
CREATE INDEX CONCURRENTLY idx_customers_active
  ON customers(organization_id, name)
  WHERE deleted = false;

CREATE INDEX CONCURRENTLY idx_products_in_stock
  ON products(organization_id, stock)
  WHERE stock > 0;

-- Composite indexes for complex queries
CREATE INDEX CONCURRENTLY idx_invoices_customer_org_date
  ON invoices(customer_id, organization_id, issue_date DESC);

-- Text search indexes
CREATE INDEX CONCURRENTLY idx_customers_search
  ON customers USING gin(to_tsvector('arabic', name || ' ' || COALESCE(email, '')));

-- Covering indexes for read-heavy queries
CREATE INDEX CONCURRENTLY idx_customers_org_list
  ON customers(organization_id, id, name, email, phone)
  INCLUDE (created_at, updated_at);
```

**Query Performance Optimization:**

```typescript
// Example: Optimized customer list query
async function getCustomers(organizationId: string, options: {
  page?: number;
  limit?: number;
  search?: string;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}) {
  const { page = 1, limit = 20, search, sortBy = 'created_at', sortOrder = 'desc' } = options;
  const offset = (page - 1) * limit;

  // Use covering index and limit result set
  const query = prisma.customer.findMany({
    where: {
      organizationId,
      deleted: false,
      ...(search && {
        OR: [
          { name: { contains: search, mode: 'insensitive' } },
          { email: { contains: search, mode: 'insensitive' } },
          { phone: { contains: search, mode: 'insensitive' } },
        ],
      }),
    },
    select: {
      id: true,
      name: true,
      email: true,
      phone: true,
      balance: true,
      createdAt: true,
    },
    orderBy: {
      [sortBy]: sortOrder,
    },
    skip: offset,
    take: limit,
  });

  return query;
}
```

### 3.2 Connection Pooling

**PostgreSQL Configuration:**

```ini
# postgresql.conf
max_connections = 200
shared_buffers = 256MB
effective_cache_size = 1GB
maintenance_work_mem = 64MB
checkpoint_completion_target = 0.9
wal_buffers = 16MB
default_statistics_target = 100
random_page_cost = 1.1
effective_io_concurrency = 200

# Connection pool settings
max_prepared_transactions = 200
```

**Application Connection Pool:**

```typescript
// Backend connection pool configuration
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient({
  datasources: {
    db: {
      url: process.env.DATABASE_URL,
    },
  },
  // Connection pool settings
  __internal: {
    engine: {
      connectionLimit: 20,
    },
  },
});

// For high-traffic queries
const highTrafficQuery = async () => {
  const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
    max: 30,
    min: 10,
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 2000,
  });

  const client = await pool.connect();
  try {
    // Execute query with client
    const result = await client.query('SELECT * FROM customers WHERE organization_id = $1', [orgId]);
    return result.rows;
  } finally {
    client.release();
  }
};
```

### 3.3 Database Scaling

**Read Replicas:**

```yaml
# Kubernetes deployment for read replicas
apiVersion: apps/v1
kind: Deployment
metadata:
  name: postgresql-replica
spec:
  replicas: 3
  template:
    spec:
      containers:
      - name: postgres
        image: postgres:15
        env:
        - name: POSTGRES_MASTER_SERVICE
          value: "postgresql-master"
        - name: POSTGRES_REPLICA_MODE
          value: "slave"
        resources:
          requests:
            memory: "512Mi"
            cpu: "500m"
          limits:
            memory: "2Gi"
            cpu: "2000m"
```

**Connection Routing:**

```typescript
// Read/write splitting
class DatabaseRouter {
  async query(sql: string, params: any[]) {
    // Route write queries to primary
    if (this.isWriteQuery(sql)) {
      return this.primaryPool.query(sql, params);
    }

    // Route read queries to least loaded replica
    const replica = this.selectReplica();
    return replica.query(sql, params);
  }

  private selectReplica() {
    return this.replicaPools.reduce((least, replica) =>
      replica.activeConnections < least.activeConnections ? replica : least
    );
  }
}
```

---

## 4. Caching Strategy

### 4.1 Multi-Level Caching

```
┌─────────────────────────────────────┐
│          Application Cache          │
│        (In-Memory L1)               │
│        TTL: 5 minutes               │
│     Cache Hit: ~80%                 │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│         Redis Cache Layer           │
│          (Distributed L2)           │
│         TTL: 1 hour                 │
│      Cache Hit: ~95%                │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│          Database                   │
│          (Source of Truth)          │
│                                      │
└─────────────────────────────────────┘
```

### 4.2 Redis Implementation

**Cache Configuration:**

```typescript
// Redis cache service
import Redis from 'ioredis';

class CacheService {
  private redis: Redis;

  constructor() {
    this.redis = new Redis({
      host: process.env.REDIS_HOST,
      port: parseInt(process.env.REDIS_PORT || '6379'),
      password: process.env.REDIS_PASSWORD,
      db: 0,
      maxRetriesPerRequest: 3,
      retryDelayOnFailover: 100,
      enableReadyCheck: true,
      lazyConnect: true,
    });
  }

  async get<T>(key: string): Promise<T | null> {
    const value = await this.redis.get(key);
    return value ? JSON.parse(value) : null;
  }

  async set(key: string, value: any, ttlSeconds: number = 3600): Promise<void> {
    await this.redis.setex(key, ttlSeconds, JSON.stringify(value));
  }

  async invalidate(pattern: string): Promise<void> {
    const keys = await this.redis.keys(pattern);
    if (keys.length > 0) {
      await this.redis.del(...keys);
    }
  }

  async invalidateOrganization(orgId: string): Promise<void> {
    // Invalidate all cached data for an organization
    const patterns = [
      `org:${orgId}:customers:*`,
      `org:${orgId}:products:*`,
      `org:${orgId}:invoices:*`,
      `org:${orgId}:dashboard:*`,
    ];

    for (const pattern of patterns) {
      await this.invalidate(pattern);
    }
  }
}

// Usage in service
class CustomerService {
  constructor(
    private cache: CacheService,
    private repository: CustomerRepository,
  ) {}

  async getCustomers(organizationId: string) {
    const cacheKey = `org:${organizationId}:customers:list`;

    // Try cache first
    let customers = await this.cache.get<Customer[]>(cacheKey);

    if (!customers) {
      // Cache miss - fetch from database
      customers = await this.repository.findMany({ organizationId });

      // Store in cache with 1 hour TTL
      await this.cache.set(cacheKey, customers, 3600);
    }

    return customers;
  }
}
```

**Cache Invalidation Strategy:**

```typescript
// Event-driven cache invalidation
class CacheInvalidationService {
  constructor(private cache: CacheService) {}

  @EventPattern('customer.created')
  async handleCustomerCreated(data: CustomerCreatedEvent) {
    await this.invalidateOrganizationCache(data.organizationId);
  }

  @EventPattern('customer.updated')
  async handleCustomerUpdated(data: CustomerUpdatedEvent) {
    await this.invalidateCustomerCache(data.organizationId, data.customerId);
    await this.invalidateOrganizationCache(data.organizationId);
  }

  @EventPattern('customer.deleted')
  async handleCustomerDeleted(data: CustomerDeletedEvent) {
    await this.invalidateCustomerCache(data.organizationId, data.customerId);
    await this.invalidateOrganizationCache(data.organizationId);
  }

  private async invalidateOrganizationCache(organizationId: string) {
    await this.cache.invalidate(`org:${organizationId}:*`);
  }

  private async invalidateCustomerCache(organizationId: string, customerId: string) {
    await this.cache.invalidate(`org:${organizationId}:customer:${customerId}`);
  }
}
```

### 4.3 Application-Level Caching

```typescript
// Decorator-based caching
@Cacheable('customers')
async getCustomer(id: string): Promise<Customer> {
  return this.repository.findById(id);
}

@CacheInvalidate('customers')
async updateCustomer(id: string, data: UpdateCustomerDto): Promise<Customer> {
  return this.repository.update(id, data);
}

// Manual cache control
class DashboardService {
  async getDashboardMetrics(organizationId: string) {
    // Check cache
    const cached = await this.cache.get(`org:${orgId}:dashboard:metrics`);

    if (cached) {
      return cached;
    }

    // Compute metrics
    const metrics = await this.computeMetrics(organizationId);

    // Store with 5-minute TTL
    await this.cache.set(
      `org:${orgId}:dashboard:metrics`,
      metrics,
      300
    );

    return metrics;
  }
}
```

---

## 5. API Performance Optimization

### 5.1 Response Optimization

**Compression:**

```typescript
// Enable gzip compression
import compression from 'compression';
import express from 'express';

const app = express();

app.use(compression({
  filter: (req, res) => {
    // Don't compress responses if client doesn't support it
    return /json|text|javascript|css/.test(res.getHeader('Content-Type') || '');
  },
  level: 6, // Compression level (0-9)
}));

// Enable gzip for specific routes
app.get('/api/reports', compression(), asyncHandler(async (req, res) => {
  const reports = await getReports(req.organizationId);
  res.json(reports);
}));
```

**Response Pagination:**

```typescript
// Cursor-based pagination for large datasets
class PaginationService {
  async getPaginatedResults<T>(
    query: PrismaQuery,
    options: {
      limit: number;
      cursor?: string;
    }
  ): Promise<PaginatedResult<T>> {
    const { limit, cursor } = options;

    const results = await prisma.$queryRaw<
      T[]
    >`
      SELECT * FROM ${query.table}
      WHERE ${query.where}
      ${cursor ? Prisma.sql`AND id > ${cursor}` : Prisma.empty}
      ORDER BY id ASC
      LIMIT ${limit + 1}
    `;

    const hasNextPage = results.length > limit;
    const items = hasNextPage ? results.slice(0, -1) : results;
    const nextCursor = hasNextPage ? items[items.length - 1].id : null;

    return {
      items,
      nextCursor,
      hasNextPage,
    };
  }
}

// Usage in controller
@Get('customers')
async getCustomers(
  @Query('limit') limit: string = '20',
  @Query('cursor') cursor?: string,
) {
  const result = await this.customerService.getPaginatedCustomers({
    limit: parseInt(limit),
    cursor,
  });

  return result;
}
```

### 5.2 Request Optimization

**Batching:**

```typescript
// Batch multiple requests
class BatchService {
  async processBatch(requests: BatchRequest[]) {
    // Group requests by type
    const grouped = this.groupByType(requests);

    // Process groups in parallel
    const results = await Promise.all([
      this.processCustomers(grouped.customers),
      this.processProducts(grouped.products),
      this.processInvoices(grouped.invoices),
    ]);

    return this.mapResults(requests, results);
  }
}

// Client-side batching
class ApiClient {
  private batchQueue: Map<string, any[]> = new Map();
  private batchTimer: NodeJS.Timeout | null = null;

  async get<T>(endpoint: string, params?: any): Promise<T> {
    const key = `${endpoint}:${JSON.stringify(params)}`;

    if (!this.batchQueue.has(key)) {
      this.batchQueue.set(key, []);
    }

    return new Promise((resolve) => {
      this.batchQueue.get(key)!.push({ resolve, params });
      this.scheduleBatch();
    });
  }

  private scheduleBatch() {
    if (this.batchTimer) return;

    this.batchTimer = setTimeout(() => {
      this.executeBatch();
    }, 50); // Batch every 50ms
  }

  private async executeBatch() {
    const batches = Array.from(this.batchQueue.entries());
    this.batchQueue.clear();
    this.batchTimer = null;

    // Send batch request
    await this.httpClient.post('/api/batch', {
      requests: batches.map(([key, items]) => ({
        key,
        params: items[0].params,
      })),
    });
  }
}
```

---

## 6. Frontend Performance

### 6.1 Flutter Performance

**Widget Optimization:**

```dart
// Use const constructors
const CustomerListItem({
  super.key,
  required this.customer,
}) : super(key: ValueKey(customer.id));

// Use RepaintBoundary for expensive widgets
class CustomerList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ListView.builder(
        itemCount: customers.length,
        itemBuilder: (context, index) {
          return CustomerListItem(customer: customers[index]);
        },
      ),
    );
  }
}

// Use AutomaticKeepAliveClientMixin for tab views
class DashboardTab extends StatefulWidget
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView.builder(
      // ... build content
    );
  }
}

// Lazy loading for long lists
class CustomerList extends StatefulWidget {
  @override
  _CustomerListState createState() => _CustomerListState();
}

class _CustomerListState extends State<CustomerList> {
  final ScrollController _scrollController = ScrollController();
  List<Customer> _customers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadCustomers();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      _loadCustomers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      itemCount: _customers.length + 1,
      itemBuilder: (context, index) {
        if (index < _customers.length) {
          return CustomerListItem(customer: _customers[index]);
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
```

**Image Optimization:**

```dart
// Compressed and cached images
class OptimizedImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const OptimizedImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      memCacheWidth: (width * 2).toInt(),
      memCacheHeight: (height * 2).toInt(),
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          width: width,
          height: height,
          color: Colors.grey[300],
        ),
      ),
      errorWidget: (context, url, error) => Icon(Icons.error),
    );
  }
}
```

### 6.2 Bundle Optimization

```yaml
# flutter_app/build.gradle
android {
    buildTypes {
        release {
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'),
                          'proguard-rules.pro'
        }
    }
}
```

```dart
// Code splitting with lazy imports
void _navigateToReports() async {
  // Dynamically import the reports module
  final reportsModule = await import('./reports/reports_module.dart');
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => reportsModule.ReportsScreen(),
    ),
  );
}
```

---

## 7. Electron Desktop Performance

### 7.1 Memory Management

```javascript
// main.js - Memory optimization
app.commandLine.appendSwitch('--max-memory', '2GB');
app.commandLine.appendSwitch('--disable-gpu-sandbox');
app.commandLine.appendSwitch('--no-sandbox');

// Renderer process cleanup
mainWindow.on('closed', () => {
  mainWindow = null;
  // Force garbage collection
  if (global.gc) {
    global.gc();
  }
});

// Clear cache periodically
setInterval(() => {
  if (session.defaultSession) {
    session.defaultSession.clearCache();
  }
}, 30 * 60 * 1000); // Every 30 minutes
```

### 7.2 Lazy Loading

```javascript
// preload.js - Lazy load heavy modules
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {
  // Lazy load database module
  getDatabase: () => {
    const Database = require('./database');
    return new Database();
  },

  // Lazy load export module
  exportData: async (format, data) => {
    const ExportModule = await import('./export');
    return ExportModule.export(format, data);
  },
});
```

---

## 8. Load Balancing

### 8.1 Application Load Balancer

```yaml
# Kubernetes Service with load balancing
apiVersion: v1
kind: Service
metadata:
  name: omnicore-api-service
spec:
  selector:
    app: omnicore-api
  ports:
  - port: 80
    targetPort: 3000
  type: LoadBalancer
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: omnicore-api-deployment
spec:
  replicas: 5
  selector:
    matchLabels:
      app: omnicore-api
  template:
    metadata:
      labels:
        app: omnicore-api
    spec:
      containers:
      - name: api
        image: omnicore/api:latest
        ports:
        - containerPort: 3000
        resources:
          requests:
            memory: "512Mi"
            cpu: "500m"
          limits:
            memory: "1Gi"
            cpu: "1000m"
        env:
        - name: NODE_ENV
          value: "production"
```

### 8.2 Health Checks

```typescript
// Health check endpoint
@Get('health')
@Public()
async healthCheck() {
  const checks = await Promise.allSettled([
    this.checkDatabase(),
    this.checkRedis(),
    this.checkExternalServices(),
  ]);

  const status = checks.every(check => check.status === 'fulfilled')
    ? 'healthy'
    : 'unhealthy';

  return {
    status,
    timestamp: new Date().toISOString(),
    checks: {
      database: checks[0].status === 'fulfilled' ? 'up' : 'down',
      redis: checks[1].status === 'fulfilled' ? 'up' : 'down',
      external: checks[2].status === 'fulfilled' ? 'up' : 'down',
    },
    uptime: process.uptime(),
    memory: process.memoryUsage(),
  };
}
```

---

## 9. Auto-Scaling Configuration

### 9.1 Horizontal Pod Autoscaler

```yaml
# Kubernetes HPA
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: omnicore-api-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: omnicore-api-deployment
  minReplicas: 3
  maxReplicas: 20
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 300
      policies:
      - type: Percent
        value: 10
        periodSeconds: 60
    scaleUp:
      stabilizationWindowSeconds: 60
      policies:
      - type: Percent
        value: 50
        periodSeconds: 60
```

### 9.2 Vertical Pod Autoscaler

```yaml
# Kubernetes VPA
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: omnicore-api-vpa
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: omnicore-api-deployment
  updatePolicy:
    updateMode: "Auto"
  resourcePolicy:
    containerPolicies:
    - containerName: api
      maxAllowed:
        cpu: "2"
        memory: "2Gi"
      minAllowed:
        cpu: "100m"
        memory: "128Mi"
```

---

## 10. CDN & Asset Optimization

### 10.1 CloudFront Configuration

```javascript
// CloudFront distribution configuration
const distribution = {
  CallerReference: Date.now().toString(),
  DefaultCacheBehavior: {
    TargetOriginId: 'omnicore-origin',
    ViewerProtocolPolicy: 'redirect-to-https',
    CachePolicyId: 'managed-caching-optimized',
    OriginRequestPolicyId: 'managed-origin-request-all',
    ResponseHeadersPolicyId: 'managed-security-headers-policy',
    Compress: true,
  },
  Origins: [
    {
      Id: 'omnicore-origin',
      DomainName: 'api.omnicore.iq',
      CustomOriginConfig: {
        HTTPPort: 443,
        OriginProtocolPolicy: 'https-only',
      },
    },
  ],
  DefaultRootObject: 'index.html',
  Enabled: true,
  PriceClass: 'PriceClass_100',
};
```

### 10.2 Asset Optimization

```typescript
// Image optimization service
class ImageOptimizationService {
  async optimizeImage(
    originalUrl: string,
    options: {
      width?: number;
      height?: number;
      quality?: number;
      format?: 'webp' | 'jpeg' | 'png';
    }
  ) {
    const { width, height, quality = 80, format = 'webp' } = options;

    // Use Cloudinary or similar service
    const optimizedUrl = `https://res.cloudinary.com/omnicore/image/fetch/
      f_${format},
      q_${quality},
      ${width ? `w_${width},` : ''}
      ${height ? `h_${height},` : ''}
      c_limit,
      ${originalUrl}`;

    return optimizedUrl;
  }

  generateResponsiveImages(originalUrl: string) {
    const sizes = [400, 800, 1200, 1600];

    return sizes.map(size => ({
      url: this.optimizeImage(originalUrl, { width: size, format: 'webp' }),
      size,
    }));
  }
}
```

---

## 11. Performance Monitoring

### 11.1 Application Performance Monitoring

```typescript
// OpenTelemetry instrumentation
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { LoggerMiddleware } from './common/middleware/logger.middleware';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // Enable OpenTelemetry
  const { NodeSDK } = require('@opentelemetry/sdk-node');
  const { getNodeAutoInstrumentations } = require('@opentelemetry/auto-instrumentations-node');
  const { OTLPTraceExporter } = require('@opentelemetry/exporter-trace-otlp-http');

  const sdk = new NodeSDK({
    traceExporter: new OTLPTraceExporter({
      url: 'https://api.omnicore.iq/v1/traces',
    }),
    instrumentations: [getNodeAutoInstrumentations()],
  });

  sdk.start();

  // Add performance middleware
  app.use(LoggerMiddleware);

  await app.listen(3000);
}
```

**Custom Metrics:**

```typescript
// Performance metrics service
@Injectable()
export class MetricsService {
  private counter = new Counter({
    name: 'api_requests_total',
    help: 'Total number of API requests',
    labelNames: ['method', 'route', 'status'],
  });

  private histogram = new Histogram({
    name: 'api_request_duration_seconds',
    help: 'API request duration in seconds',
    labelNames: ['method', 'route'],
    buckets: [0.1, 0.5, 1, 2, 5],
  });

  recordRequest(method: string, route: string, status: number, duration: number) {
    this.counter.inc({ method, route, status });
    this.histogram.observe({ method, route }, duration);
  }

  // Database query performance
  private dbHistogram = new Histogram({
    name: 'db_query_duration_seconds',
    help: 'Database query duration in seconds',
    labelNames: ['query_type', 'table'],
  });

  recordDbQuery(queryType: string, table: string, duration: number) {
    this.dbHistogram.observe({ queryType, table }, duration);
  }
}
```

### 11.2 Real User Monitoring

```typescript
// Frontend performance tracking
class PerformanceTracker {
  static trackPageLoad(pageName: string) {
    if (typeof window !== 'undefined' && 'performance' in window) {
      window.addEventListener('load', () => {
        const navigation = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming;

        const metrics = {
          page: pageName,
          loadTime: navigation.loadEventEnd - navigation.navigationStart,
          domContentLoaded: navigation.domContentLoadedEventEnd - navigation.navigationStart,
          firstPaint: performance.getEntriesByName('first-paint')[0]?.startTime,
          firstContentfulPaint: performance.getEntriesByName('first-contentful-paint')[0]?.startTime,
        };

        this.sendMetrics(metrics);
      });
    }
  }

  static trackApiCall(endpoint: string, duration: number) {
    this.sendMetrics({
      type: 'api_call',
      endpoint,
      duration,
    });
  }

  private static sendMetrics(data: any) {
    // Send to analytics service
    navigator.sendBeacon('/api/analytics', JSON.stringify({
      ...data,
      timestamp: Date.now(),
      userAgent: navigator.userAgent,
    }));
  }
}
```

---

## 12. Performance Testing

### 12.1 Load Testing

```yaml
# K6 load testing script
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '2m', target: 100 }, // Ramp up to 100 users
    { duration: '5m', target: 100 }, // Stay at 100 users
    { duration: '2m', target: 200 }, // Ramp up to 200 users
    { duration: '5m', target: 200 }, // Stay at 200 users
    { duration: '2m', target: 0 },   // Ramp down
  ],
};

const BASE_URL = 'https://api.omnicore.iq';

export default function () {
  // Login
  const loginResponse = http.post(`${BASE_URL}/auth/login`, {
    email: 'test@example.com',
    password: 'test123',
  });

  check(loginResponse, {
    'login successful': (r) => r.status === 200,
  });

  const token = loginResponse.json('accessToken');

  // Get customers
  const customersResponse = http.get(`${BASE_URL}/customers`, {
    headers: {
      Authorization: `Bearer ${token}`,
    },
  });

  check(customersResponse, {
    'customers loaded': (r) => r.status === 200,
    'response time < 300ms': (r) => r.timings.duration < 300,
  });

  sleep(1);
}
```

### 12.2 Database Performance Testing

```sql
-- Benchmark query performance
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.*, COUNT(i.id) as invoice_count
FROM customers c
LEFT JOIN invoices i ON c.id = i.customer_id
WHERE c.organization_id = 'org-123'
GROUP BY c.id
ORDER BY c.created_at DESC
LIMIT 20;
```

---

## 13. Cost Optimization

### 13.1 Resource Right-Sizing

```yaml
# Spot instances for non-critical workloads
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-generator
spec:
  replicas: 2
  template:
    spec:
      nodeSelector:
        node-type: spot
      tolerations:
      - key: "spot"
        operator: "Equal"
        value: "true"
        effect: "NoSchedule"
      containers:
      - name: report-generator
        image: omnicore/reports:latest
        resources:
          requests:
            cpu: "500m"
            memory: "1Gi"
          limits:
            cpu: "1000m"
            memory: "2Gi"
```

### 13.2 Reserved Capacity

```typescript
// Reserved instance management
class ReservedCapacityManager {
  async allocateReservedInstances() {
    // Analyze historical usage
    const baseline = await this.analyzeBaselineUsage();

    // Calculate optimal reserved capacity
    const reservedCapacity = {
      database: Math.ceil(baseline.dbPeak * 0.7),
      compute: Math.ceil(baseline.computePeak * 0.6),
      storage: Math.ceil(baseline.storageUsed * 0.8),
    };

    // Provision reserved instances
    await this.provisionReservedCapacity(reservedCapacity);

    return reservedCapacity;
  }
}
```

---

## 14. Optimization Strategies Summary

### 14.1 Backend Optimization

1. **Database**
   - Optimized indexes
   - Query optimization
   - Connection pooling
   - Read replicas
   - Partitioning for large tables

2. **Caching**
   - Multi-level caching (L1, L2, L3)
   - Redis cluster
   - Cache invalidation strategy
   - Application-level caching

3. **API**
   - Response compression
   - Pagination (cursor-based)
   - Request batching
   - GraphQL for complex queries

### 14.2 Frontend Optimization

1. **Flutter**
   - Widget optimization
   - Lazy loading
   - Image optimization
   - Bundle splitting

2. **Desktop**
   - Memory management
   - Lazy loading
   - Background processing

### 14.3 Infrastructure

1. **Scaling**
   - Horizontal pod autoscaling
   - Vertical pod autoscaling
   - Load balancing
   - Multi-region deployment

2. **Performance**
   - CDN for static assets
   - Image optimization
   - Compression
   - Caching headers

---

## 15. Performance Budget

### 15.1 API Performance Budget

| Endpoint | p50 | p95 | p99 | Target |
|----------|-----|-----|-----|--------|
| /auth/login | 150ms | 200ms | 300ms | < 200ms |
| /customers | 200ms | 300ms | 500ms | < 300ms |
| /invoices | 250ms | 400ms | 600ms | < 500ms |
| /reports | 500ms | 1000ms | 2000ms | < 1000ms |

### 15.2 Database Performance Budget

| Query Type | p50 | p95 | p99 | Target |
|------------|-----|-----|-----|--------|
| Simple SELECT | 10ms | 30ms | 50ms | < 50ms |
| Complex JOIN | 50ms | 100ms | 200ms | < 100ms |
| Aggregation | 100ms | 300ms | 500ms | < 300ms |
| Full-text search | 100ms | 250ms | 400ms | < 250ms |

---

## 16. Monitoring Dashboard

### 16.1 Key Performance Indicators

```typescript
// Dashboard metrics
const performanceMetrics = {
  api: {
    requestsPerSecond: 1000,
    averageResponseTime: 200,
    errorRate: 0.1,
    availability: 99.9,
  },
  database: {
    queriesPerSecond: 500,
    averageQueryTime: 50,
    connectionPoolUtilization: 70,
    slowQueries: 5,
  },
  cache: {
    hitRate: 95,
    misses: 5,
    memoryUsage: '2GB',
  },
};
```

---

## 17. Conclusion

This performance and scaling strategy provides:

1. **Performance Targets**: Clear SLAs for all components
2. **Database Optimization**: Indexing, query optimization, scaling
3. **Multi-Level Caching**: L1, L2, L3 cache hierarchy
4. **API Optimization**: Compression, pagination, batching
5. **Frontend Performance**: Widget optimization, lazy loading
6. **Auto-Scaling**: HPA, VPA, load balancing
7. **Monitoring**: APM, custom metrics, RUM
8. **Performance Testing**: Load testing, benchmarking
9. **Cost Optimization**: Reserved capacity, right-sizing
10. **Performance Budget**: Defined targets with monitoring

The strategy ensures OmniCore MENA can scale efficiently from hundreds to thousands of Iraqi businesses while maintaining excellent performance.

**Next Steps**: Proceed to Deliverable #22 - Backup & Disaster Recovery
