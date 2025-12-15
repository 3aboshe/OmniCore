# OmniCore MENA - Auth, Policies & Audit Implementation

## Executive Summary

This document outlines the implementation of OmniCore's security infrastructure including JWT authentication, role-based access control (RBAC), policy engine, and comprehensive audit logging. The system is designed to meet Iraqi business security requirements while providing flexibility for customization.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         SECURITY ARCHITECTURE                               │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │   Client     │  │   API        │  │   Auth       │  │   Policy     │   │
│  │   (Flutter)  │◄─┤   Gateway    │◄─┤   Service    │◄─┤   Engine     │   │
│  │              │  │              │  │              │  │              │   │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘   │
│                                │              │                           │
│                                ▼              ▼                           │
│                        ┌──────────────┐  ┌──────────────┐                │
│                        │   Audit      │  │   Database   │                │
│                        │   Service    │  │   (RLS)      │                │
│                        └──────────────┘  └──────────────┘                │
│                                                                             │
│  Authentication Flow:                                                       │
│  1. Client → Login credentials                                              │
│  2. Auth Service → Validate & generate JWT                                  │
│  3. Client → API request with JWT                                           │
│  4. API Gateway → Validate JWT                                              │
│  5. Policy Engine → Check permissions                                       │
│  6. Audit Service → Log request                                             │
│  7. Database → Enforce RLS                                                  │
│  8. Response → Client                                                       │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 1. JWT Authentication Implementation

### Token Structure

#### Access Token (JWT)
```typescript
// JWT Payload Structure
interface JwtPayload {
  // Standard claims
  sub: string;                    // User ID
  iat: number;                    // Issued at
  exp: number;                    // Expires at
  jti: string;                    // JWT ID (for revocation)

  // Custom claims
  organizationId: string;         // Organization UUID
  branchId?: string;              // Branch UUID (optional)
  role: string;                   // User role
  permissions: string[];          // Cached permissions
  language: string;               // User language (ar/en)
  tokenType: 'access';            // Token type
}
```

**Example JWT Header:**
```json
{
  "alg": "RS256",
  "typ": "JWT",
  "kid": "key-2025-01"
}
```

**Example JWT Payload:**
```json
{
  "sub": "123e4567-e89b-12d3-a456-426614174000",
  "organizationId": "987fcdeb-51a2-43d1-9c4f-123456789abc",
  "branchId": "abc12345-6789-4abc-def0-123456789abc",
  "role": "manager",
  "permissions": [
    "invoice:create",
    "invoice:read",
    "customer:read"
  ],
  "language": "ar",
  "iat": 1640995200,
  "exp": 1640998800,
  "jti": "token-uuid-123",
  "tokenType": "access"
}
```

#### Refresh Token
```typescript
interface RefreshTokenPayload {
  sub: string;                    // User ID
  iat: number;
  exp: number;
  jti: string;
  tokenType: 'refresh';
  sessionId: string;              // Session identifier
  organizationId: string;
}
```

### Token Generation

```typescript
// auth/token.service.ts
@Injectable()
export class TokenService {
  constructor(
    private jwtService: JwtService,
    private prisma: PrismaService,
  ) {}

  async generateTokens(user: User): Promise<TokenPair> {
    // Generate access token (15 minutes)
    const accessToken = await this.jwtService.signAsync(
      {
        sub: user.id,
        organizationId: user.organizationId,
        branchId: user.branchId,
        role: user.role,
        permissions: await this.getUserPermissions(user),
        language: user.language,
        tokenType: 'access',
      },
      {
        expiresIn: '15m',
        algorithm: 'RS256',
      },
    );

    // Generate refresh token (7 days)
    const sessionId = generateUUID();
    const refreshToken = await this.jwtService.signAsync(
      {
        sub: user.id,
        sessionId,
        organizationId: user.organizationId,
        tokenType: 'refresh',
      },
      {
        expiresIn: '7d',
        algorithm: 'RS256',
      },
    );

    // Store refresh token in database
    await this.prisma.session.create({
      data: {
        userId: user.id,
        tokenHash: await this.hashToken(refreshToken),
        refreshTokenHash: await this.hashToken(refreshToken), // Store hash
        expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
      },
    });

    return {
      accessToken,
      refreshToken,
      expiresIn: 900, // 15 minutes in seconds
    };
  }

  async validateAccessToken(token: string): Promise<JwtPayload> {
    try {
      const payload = await this.jwtService.verifyAsync<JwtPayload>(token, {
        algorithms: ['RS256'],
      });

      // Verify token type
      if (payload.tokenType !== 'access') {
        throw new UnauthorizedException('Invalid token type');
      }

      // Check if token is revoked (implement token blacklist if needed)
      const isRevoked = await this.isTokenRevoked(token);
      if (isRevoked) {
        throw new UnauthorizedException('Token revoked');
      }

      return payload;
    } catch (error) {
      throw new UnauthorizedException('Invalid token');
    }
  }
}
```

### Key Management

```typescript
// auth/key-management.service.ts
@Injectable()
export class KeyManagementService {
  private keys: Map<string, CryptoKey> = new Map();

  constructor() {
    // Load RSA key pair on initialization
    this.loadKeys();
  }

  private async loadKeys(): Promise<void> {
    // Load private key for signing
    const privateKeyPem = process.env.JWT_PRIVATE_KEY;
    this.keys.set(
      'private',
      await crypto.subtle.importKey(
        'pkcs8',
        Buffer.from(privateKeyPem, 'base64'),
        {
          name: 'RSASSA-PKCS1-v1_5',
          hash: 'SHA-256',
        },
        false,
        ['sign'],
      ),
    );

    // Load public key for verification
    const publicKeyPem = process.env.JWT_PUBLIC_KEY;
    this.keys.set(
      'public',
      await crypto.subtle.importKey(
        'spki',
        Buffer.from(publicKeyPem, 'base64'),
        {
          name: 'RSASSA-PKCS1-v1_5',
          hash: 'SHA-256',
        },
        false,
        ['verify'],
      ),
    );
  }

  getPrivateKey(): CryptoKey {
    return this.keys.get('private');
  }

  getPublicKey(): CryptoKey {
    return this.keys.get('public');
  }

  async rotateKeys(): Promise<void> {
    // Generate new key pair
    const { publicKey, privateKey } = await crypto.subtle.generateKey(
      {
        name: 'RSASSA-PKCS1-v1_5',
        modulusLength: 2048,
        publicExponent: new Uint8Array([1, 0, 1]),
        hash: 'SHA-256',
      },
      true,
      ['sign', 'verify'],
    );

    // Store new keys
    const kid = `key-${Date.now()}`;
    this.keys.set(kid, publicKey);

    // Log key rotation
    await this.auditService.log({
      action: 'key_rotation',
      details: { kid },
    });
  }
}
```

### Password Security

```typescript
// auth/password.service.ts
@Injectable()
export class PasswordService {
  private readonly SALT_ROUNDS = 12; // NIST recommended

  async hashPassword(password: string): Promise<string> {
    return bcrypt.hash(password, this.SALT_ROUNDS);
  }

  async verifyPassword(password: string, hash: string): Promise<boolean> {
    return bcrypt.compare(password, hash);
  }

  validatePasswordStrength(password: string): PasswordValidationResult {
    const errors: string[] = [];

    // Minimum length
    if (password.length < 8) {
      errors.push('Password must be at least 8 characters');
    }

    // Check for uppercase
    if (!/[A-Z]/.test(password)) {
      errors.push('Password must contain at least one uppercase letter');
    }

    // Check for lowercase
    if (!/[a-z]/.test(password)) {
      errors.push('Password must contain at least one lowercase letter');
    }

    // Check for numbers
    if (!/\d/.test(password)) {
      errors.push('Password must contain at least one number');
    }

    // Check for special characters
    if (!/[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>/?]/.test(password)) {
      errors.push('Password must contain at least one special character');
    }

    // Check against common passwords
    if (this.isCommonPassword(password)) {
      errors.push('Password is too common');
    }

    return {
      isValid: errors.length === 0,
      errors,
      strength: this.calculateStrength(password),
    };
  }

  private calculateStrength(password: string): number {
    let score = 0;

    // Length
    score += Math.min(password.length * 2, 30);

    // Character variety
    if (/[a-z]/.test(password)) score += 10;
    if (/[A-Z]/.test(password)) score += 10;
    if (/\d/.test(password)) score += 10;
    if (/[!@#$%^&*]/.test(password)) score += 10;

    // Penalties
    if (/(.)\1{2,}/.test(password)) score -= 10; // Repeated chars
    if (/123|abc|qwe/i.test(password)) score -= 15; // Sequential

    return Math.max(0, Math.min(100, score));
  }

  private isCommonPassword(password: string): boolean {
    const commonPasswords = [
      'password',
      '123456',
      'qwerty',
      'admin',
      'letmein',
      // ... add more
    ];
    return commonPasswords.includes(password.toLowerCase());
  }
}
```

### Multi-Factor Authentication (MFA)

```typescript
// auth/mfa.service.ts
@Injectable()
export class MfaService {
  async generateSecret(): Promise<string> {
    const secret = speakeasy.generateSecret({
      name: 'OmniCore MENA',
      issuer: 'OmniCore',
    });
    return secret.base32;
  }

  async generateQRCode(user: User, secret: string): Promise<string> {
    const otpauthUrl = speakeasy.otpauthURL({
      secret,
      label: `OmniCore:${user.email}`,
      issuer: 'OmniCore',
    });
    return qrcode.imageSync(otpauthUrl, { type: 'png' });
  }

  async verifyToken(secret: string, token: string): Promise<boolean> {
    return speakeasy.totp.verify({
      secret,
      encoding: 'base32',
      token,
      window: 1, // Allow 30-second window
    });
  }

  async generateBackupCodes(userId: string): Promise<string[]> {
    const codes = Array.from({ length: 10 }, () =>
      crypto.randomBytes(4).toString('hex').toUpperCase(),
    );

    // Hash and store codes
    const hashedCodes = await Promise.all(
      codes.map((code) => this.hashToken(code)),
    );

    await this.prisma.user.update({
      where: { id: userId },
      data: {
        mfaBackupCodes: hashedCodes,
      },
    });

    return codes; // Return plain codes to user (shown only once)
  }

  async verifyBackupCode(userId: string, code: string): Promise<boolean> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { mfaBackupCodes: true, mfaEnabled: true },
    });

    if (!user.mfaEnabled || !user.mfaBackupCodes) {
      return false;
    }

    const hashedCode = await this.hashToken(code);

    // Check if code exists and not used
    const codeIndex = user.mfaBackupCodes.indexOf(hashedCode);
    if (codeIndex === -1) {
      return false;
    }

    // Mark code as used
    const updatedCodes = [...user.mfaBackupCodes];
    updatedCodes[codeIndex] = null;

    await this.prisma.user.update({
      where: { id: userId },
      data: { mfaBackupCodes: updatedCodes },
    });

    return true;
  }
}
```

---

## 2. Policy Engine Implementation

### Policy Evaluation

```typescript
// policies/policy-engine.service.ts
@Injectable()
export class PolicyEngine {
  constructor(
    private prisma: PrismaService,
    private cache: Cache,
  ) {}

  async evaluate(context: PolicyContext): Promise<boolean> {
    // Get all applicable policies
    const policies = await this.getApplicablePolicies(
      context.organizationId,
      context.resource,
      context.action,
    );

    // Sort by priority (higher first)
    policies.sort((a, b) => b.priority - a.priority);

    // Evaluate each policy
    for (const policy of policies) {
      const matches = await this.evaluatePolicy(policy, context);

      if (matches) {
        return policy.effect === 'allow';
      }
    }

    // Default: deny if no policy allows
    return false;
  }

  private async evaluatePolicy(
    policy: Policy,
    context: PolicyContext,
  ): Promise<boolean> {
    // Check if policy applies to user
    if (!this.appliesToUser(policy, context)) {
      return false;
    }

    // Evaluate conditions
    const conditionsMet = await this.evaluateConditions(
      policy.conditions,
      context,
    );

    return conditionsMet;
  }

  private async evaluateConditions(
    conditions: PolicyCondition[],
    context: PolicyContext,
  ): Promise<boolean> {
    if (!conditions || conditions.length === 0) {
      return true;
    }

    for (const condition of conditions) {
      const met = await this.evaluateCondition(condition, context);
      if (!met) {
        return false;
      }
    }

    return true;
  }

  private async evaluateCondition(
    condition: PolicyCondition,
    context: PolicyContext,
  ): Promise<boolean> {
    let value: any;

    switch (condition.type) {
      case 'role':
        value = context.userRole;
        break;

      case 'time':
        value = context.currentTime.toTimeString().substring(0, 5);
        break;

      case 'location':
        value = context.branchId;
        break;

      case 'state':
        value = context.resourceData?.status;
        break;

      case 'ownership':
        value = context.resourceData?.createdById;
        break;

      case 'field':
        value = context.resourceData?.[condition.field];
        break;

      case 'amount':
        value = context.resourceData?.totalAmount;
        break;

      case 'custom':
        // Execute custom function
        value = await this.executeCustomFunction(condition, context);
        break;

      default:
        return false;
    }

    return this.compare(value, condition.operator, condition.value);
  }

  private compare(
    actual: any,
    operator: string,
    expected: any,
  ): boolean {
    switch (operator) {
      case 'equals':
        return actual === expected;
      case 'not_equals':
        return actual !== expected;
      case 'in':
        return Array.isArray(expected) && expected.includes(actual);
      case 'not_in':
        return Array.isArray(expected) && !expected.includes(actual);
      case 'greater_than':
        return Number(actual) > Number(expected);
      case 'less_than':
        return Number(actual) < Number(expected);
      case 'greater_than_or_equal':
        return Number(actual) >= Number(expected);
      case 'less_than_or_equal':
        return Number(actual) <= Number(expected);
      case 'contains':
        return String(actual).includes(String(expected));
      case 'matches':
        return new RegExp(expected).test(String(actual));
      case 'between':
        return (
          Array.isArray(expected) &&
          Number(actual) >= Number(expected[0]) &&
          Number(actual) <= Number(expected[1])
        );
      default:
        return false;
    }
  }

  private appliesToUser(policy: Policy, context: PolicyContext): boolean {
    // Check role
    if (policy.subjects?.roles?.length) {
      if (!policy.subjects.roles.includes(context.userRole)) {
        return false;
      }
    }

    // Check specific users
    if (policy.subjects?.users?.length) {
      if (!policy.subjects.users.includes(context.userId)) {
        return false;
      }
    }

    return true;
  }
}

// Policy Context Interface
interface PolicyContext {
  userId: string;
  userRole: string;
  organizationId: string;
  branchId?: string;
  resource: string;
  action: string;
  resourceId?: string;
  resourceData?: any;
  currentTime: Date;
}
```

### Business-Specific Policies

#### Retail: Cash Handling Policy
```typescript
// policies/retail-policies.ts
export const RETAIL_POLICIES: CreatePolicyDto[] = [
  {
    name: 'Cash Drawer Limit',
    description: 'Cashiers cannot process sales over 500,000 IQD',
    resource: 'sale',
    action: 'create',
    effect: 'allow',
    priority: 10,
    conditions: [
      {
        type: 'role',
        operator: 'equals',
        value: 'cashier',
      },
      {
        type: 'amount',
        operator: 'less_than_or_equal',
        value: 500000,
      },
    ],
  },
  {
    name: 'Manager Override',
    description: 'Managers can process any sale',
    resource: 'sale',
    action: 'create',
    effect: 'allow',
    priority: 20,
    conditions: [
      {
        type: 'role',
        operator: 'equals',
        value: 'manager',
      },
    ],
  },
];
```

#### Pharmacy: Controlled Substances Policy
```typescript
// policies/pharmacy-policies.ts
export const PHARMACY_POLICIES: CreatePolicyDto[] = [
  {
    name: 'Controlled Substances Access',
    description: 'Only pharmacists can dispense controlled substances',
    resource: 'prescription',
    action: 'dispense',
    effect: 'allow',
    priority: 20,
    conditions: [
      {
        type: 'role',
        operator: 'equals',
        value: 'pharmacist',
      },
      {
        type: 'field',
        field: 'is_controlled',
        operator: 'equals',
        value: true,
      },
    ],
  },
  {
    name: 'Prescription Validation',
    description: 'Prescriptions must have valid doctor license',
    resource: 'prescription',
    action: 'validate',
    effect: 'allow',
    priority: 15,
    conditions: [
      {
        type: 'field',
        field: 'doctor_license',
        operator: 'not_equals',
        value: null,
      },
    ],
  },
];
```

---

## 3. Role-Based Access Control (RBAC)

### Role Hierarchy

```typescript
// roles/role-hierarchy.service.ts
@Injectable()
export class RoleHierarchyService {
  private roleHierarchy: Map<string, string[]> = new Map([
    ['owner', ['administrator', 'manager']],
    ['administrator', ['manager', 'accountant']],
    ['manager', ['employee']],
    ['pharmacist', ['pharmacy_tech']],
    ['warehouse_manager', ['warehouse_supervisor']],
  ]);

  async getEffectivePermissions(roleName: string): Promise<Permission[]> {
    // Get base permissions
    const basePermissions = await this.getRolePermissions(roleName);

    // Get inherited permissions
    const inheritedRoles = this.roleHierarchy.get(roleName) || [];
    const inheritedPermissions = await Promise.all(
      inheritedRoles.map((role) => this.getEffectivePermissions(role)),
    );

    // Combine permissions
    const allPermissions = [
      ...basePermissions,
      ...inheritedPermissions.flat(),
    ];

    // Remove duplicates
    return this.deduplicatePermissions(allPermissions);
  }

  async checkPermission(
    userId: string,
    resource: string,
    action: string,
  ): Promise<boolean> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { role: true },
    });

    if (!user) {
      return false;
    }

    const permissions = await this.getEffectivePermissions(user.role);
    const requiredPermission = `${resource}:${action}`;

    return permissions.some((p) => p.name === requiredPermission);
  }

  private async getRolePermissions(roleName: string): Promise<Permission[]> {
    const role = await this.prisma.role.findFirst({
      where: {
        name: roleName,
      },
    });

    if (!role) {
      return [];
    }

    return role.permissions as Permission[];
  }

  private deduplicatePermissions(
    permissions: Permission[],
  ): Permission[] {
    const seen = new Set<string>();
    return permissions.filter((p) => {
      const key = p.name;
      if (seen.has(key)) {
        return false;
      }
      seen.add(key);
      return true;
    });
  }
}
```

### Permission Definitions

```typescript
// roles/permissions.constant.ts
export const ROLE_PERMISSIONS: Record<string, Permission[]> = {
  owner: [
    { name: '*:*', description: 'All permissions' },
  ],

  administrator: [
    { name: 'user:*', description: 'User management' },
    { name: 'role:*', description: 'Role management' },
    { name: 'organization:*', description: 'Organization management' },
    { name: 'invoice:*', description: 'Invoice management' },
    { name: 'product:*', description: 'Product management' },
    { name: 'customer:*', description: 'Customer management' },
    { name: 'report:*', description: 'Reports access' },
    { name: 'settings:*', description: 'System settings' },
  ],

  manager: [
    { name: 'invoice:create', description: 'Create invoices' },
    { name: 'invoice:read', description: 'View invoices' },
    { name: 'invoice:update', description: 'Update invoices' },
    { name: 'invoice:approve', description: 'Approve invoices' },
    { name: 'product:read', description: 'View products' },
    { name: 'product:update', description: 'Update products' },
    { name: 'customer:create', description: 'Create customers' },
    { name: 'customer:read', description: 'View customers' },
    { name: 'customer:update', description: 'Update customers' },
    { name: 'report:sales', description: 'Sales reports' },
    { name: 'report:inventory', description: 'Inventory reports' },
  ],

  cashier: [
    { name: 'invoice:create', description: 'Create invoices' },
    { name: 'invoice:read', description: 'View invoices' },
    { name: 'product:read', description: 'View products' },
    { name: 'customer:create', description: 'Create customers' },
    { name: 'customer:read', description: 'View customers' },
    { name: 'pos:quick-sale', description: 'Quick sale' },
  ],

  inventory_clerk: [
    { name: 'product:create', description: 'Create products' },
    { name: 'product:read', description: 'View products' },
    { name: 'product:update', description: 'Update products' },
    { name: 'stock:read', description: 'View stock' },
    { name: 'stock:adjust', description: 'Adjust stock' },
    { name: 'stock:movement', description: 'Stock movements' },
  ],

  pharmacist: [
    { name: 'prescription:read', description: 'View prescriptions' },
    { name: 'prescription:dispense', description: 'Dispense medications' },
    { name: 'product:read', description: 'View products' },
    { name: 'customer:read', description: 'View customers' },
    { name: 'drug-interaction:check', description: 'Check drug interactions' },
    { name: 'controlled-substance:log', description: 'Log controlled substances' },
  ],

  accountant: [
    { name: 'invoice:read', description: 'View invoices' },
    { name: 'invoice:update', description: 'Update invoices' },
    { name: 'payment:create', description: 'Record payments' },
    { name: 'payment:read', description: 'View payments' },
    { name: 'report:financial', description: 'Financial reports' },
    { name: 'report:tax', description: 'Tax reports' },
  ],
};
```

---

## 4. Session Management

```typescript
// auth/session.service.ts
@Injectable()
export class SessionService {
  async createSession(userId: string): Promise<Session> {
    // Invalidate existing sessions for user (optional)
    // await this.prisma.session.deleteMany({ where: { userId } });

    const session = await this.prisma.session.create({
      data: {
        userId,
        tokenHash: this.generateSecureToken(),
        refreshTokenHash: this.generateSecureToken(),
        expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000), // 7 days
      },
    });

    return session;
  }

  async validateSession(sessionId: string, token: string): Promise<boolean> {
    const session = await this.prisma.session.findUnique({
      where: { id: sessionId },
    });

    if (!session) {
      return false;
    }

    // Check expiry
    if (session.expiresAt < new Date()) {
      await this.deleteSession(sessionId);
      return false;
    }

    // Verify token
    return session.tokenHash === await this.hashToken(token);
  }

  async refreshSession(
    sessionId: string,
    refreshToken: string,
  ): Promise<TokenPair> {
    const session = await this.prisma.session.findUnique({
      where: { id: sessionId },
      include: { user: true },
    });

    if (!session) {
      throw new UnauthorizedException('Invalid session');
    }

    // Verify refresh token
    const isValid = session.refreshTokenHash === await this.hashToken(refreshToken);
    if (!isValid) {
      throw new UnauthorizedException('Invalid refresh token');
    }

    // Generate new tokens
    const tokens = await this.tokenService.generateTokens(session.user);

    // Update session with new token
    await this.prisma.session.update({
      where: { id: sessionId },
      data: {
        tokenHash: await this.hashToken(tokens.accessToken),
        refreshTokenHash: await this.hashToken(tokens.refreshToken),
        expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
      },
    });

    return tokens;
  }

  async deleteSession(sessionId: string): Promise<void> {
    await this.prisma.session.delete({
      where: { id: sessionId },
    });
  }

  async invalidateAllUserSessions(userId: string): Promise<void> {
    await this.prisma.session.deleteMany({
      where: { userId },
    });
  }

  async cleanupExpiredSessions(): Promise<number> {
    const result = await this.prisma.session.deleteMany({
      where: {
        expiresAt: {
          lt: new Date(),
        },
      },
    });

    return result.count;
  }
}
```

---

## 5. Audit Logging Implementation

### Audit Service

```typescript
// audit/audit.service.ts
@Injectable()
export class AuditService {
  constructor(private prisma: PrismaService) {}

  async log(entry: AuditLogEntry): Promise<void> {
    // Add metadata
    const auditEntry = {
      organizationId: entry.organizationId,
      userId: entry.userId,
      action: entry.action,
      entity: entry.entity,
      entityId: entry.entityId,
      changes: entry.changes,
      ipAddress: entry.ipAddress,
      userAgent: entry.userAgent,
      timestamp: new Date(),
    };

    // Store in database (async, don't wait)
    this.prisma.auditLog.create({
      data: auditEntry,
    }).catch((error) => {
      // Log error but don't throw (audit failure shouldn't break business logic)
      console.error('Failed to write audit log:', error);
    });

    // Send to SIEM (Security Information and Event Management)
    this.sendToSiem(auditEntry).catch(console.error);
  }

  async logUserAction(
    userId: string,
    action: string,
    resource: string,
    details?: any,
  ): Promise<void> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { organizationId: true },
    });

    if (!user) return;

    await this.log({
      organizationId: user.organizationId,
      userId,
      action,
      entity: resource,
      changes: details,
    });
  }

  async logDataChange(
    organizationId: string,
    userId: string,
    entity: string,
    entityId: string,
    operation: 'create' | 'update' | 'delete',
    before?: any,
    after?: any,
  ): Promise<void> {
    const changes = {
      operation,
      before: operation === 'delete' ? before : undefined,
      after: operation === 'create' || operation === 'update' ? after : undefined,
    };

    await this.log({
      organizationId,
      userId,
      action: `${operation}_${entity}`,
      entity,
      entityId,
      changes,
    });
  }

  async logAuthentication(
    organizationId: string,
    userId: string,
    action: 'login' | 'logout' | 'failed_login',
    ipAddress: string,
    userAgent: string,
    success: boolean,
  ): Promise<void> {
    await this.log({
      organizationId,
      userId: success ? userId : undefined,
      action: `auth.${action}`,
      entity: 'user',
      entityId: success ? userId : undefined,
      changes: {
        success,
        ipAddress,
        userAgent,
      },
    });
  }

  async logPermissionCheck(
    organizationId: string,
    userId: string,
    resource: string,
    action: string,
    result: 'allow' | 'deny',
    reason: string,
  ): Promise<void> {
    await this.log({
      organizationId,
      userId,
      action: 'permission_check',
      entity: resource,
      changes: {
        action,
        result,
        reason,
      },
    });
  }

  async logSecurityEvent(
    organizationId: string,
    event: SecurityEventType,
    severity: 'low' | 'medium' | 'high' | 'critical',
    details: any,
  ): Promise<void> {
    await this.log({
      organizationId,
      action: `security.${event}`,
      entity: 'security',
      changes: {
        event,
        severity,
        details,
      },
    });

    // Alert on high/critical events
    if (severity === 'high' || severity === 'critical') {
      await this.alertSecurityTeam(event, details);
    }
  }

  async getAuditLogs(
    organizationId: string,
    filters: AuditLogFilters,
  ): Promise<PaginatedResult<AuditLog>> {
    const where = {
      organizationId,
      ...(filters.userId && { userId: filters.userId }),
      ...(filters.action && { action: { contains: filters.action } }),
      ...(filters.entity && { entity: filters.entity }),
      ...(filters.startDate && {
        timestamp: { gte: filters.startDate },
      }),
      ...(filters.endDate && {
        timestamp: { lte: filters.endDate },
      }),
    };

    const [logs, total] = await Promise.all([
      this.prisma.auditLog.findMany({
        where,
        skip: (filters.page - 1) * filters.limit,
        take: filters.limit,
        orderBy: { timestamp: 'desc' },
        include: {
          user: {
            select: {
              id: true,
              email: true,
              firstName: true,
              lastName: true,
            },
          },
        },
      }),
      this.prisma.auditLog.count({ where }),
    ]);

    return {
      data: logs,
      meta: {
        total,
        page: filters.page,
        limit: filters.limit,
        totalPages: Math.ceil(total / filters.limit),
      },
    };
  }

  private async sendToSiem(entry: any): Promise<void> {
    // Send to SIEM system (Splunk, ELK, etc.)
    // Example: send to Elasticsearch
    await this.elasticsearch.index({
      index: 'audit-logs',
      body: entry,
    });
  }

  private async alertSecurityTeam(
    event: SecurityEventType,
    details: any,
  ): Promise<void> {
    // Send alert to security team
    // Email, Slack, PagerDuty, etc.
    await this.notificationService.sendSecurityAlert({
      event,
      details,
    });
  }
}
```

### Audit Log Entry Types

```typescript
// audit/audit.types.ts
type SecurityEventType =
  | 'multiple_failed_logins'
  | 'suspicious_activity'
  | 'privilege_escalation'
  | 'data_breach_attempt'
  | 'rate_limit_exceeded'
  | 'unauthorized_access_attempt';

interface AuditLogEntry {
  organizationId: string;
  userId?: string;
  action: string;
  entity?: string;
  entityId?: string;
  changes?: any;
  ipAddress?: string;
  userAgent?: string;
}

interface AuditLogFilters {
  userId?: string;
  action?: string;
  entity?: string;
  startDate?: Date;
  endDate?: Date;
  page?: number;
  limit?: number;
}
```

---

## 6. Guards & Decorators Implementation

### JWT Auth Guard

```typescript
// common/guards/jwt-auth.guard.ts
@Injectable()
export class JwtAuthGuard extends AuthGuard('jwt') {
  constructor(
    private reflector: Reflector,
    private tokenService: TokenService,
    private auditService: AuditService,
  ) {
    super();
  }

  async canActivate(context: ExecutionContext): Promise<boolean> {
    // Check if endpoint is public
    const isPublic = this.reflector.getAllAndOverride<boolean>('isPublic', [
      context.getHandler(),
      context.getClass(),
    ]);

    if (isPublic) {
      return true;
    }

    const request = context.switchToHttp().getRequest();
    const response = context.switchToHttp().getResponse();

    try {
      // Validate JWT token
      const token = this.extractToken(request);
      const payload = await this.tokenService.validateAccessToken(token);

      // Attach user to request
      request.user = payload;

      // Set organization context
      this.setOrganizationContext(request, payload.organizationId);

      // Log successful authentication
      await this.auditService.logAuthentication(
        payload.organizationId,
        payload.sub,
        'login',
        request.ip,
        request.headers['user-agent'],
        true,
      );

      // Add token info to response headers
      response.setHeader('X-Token-Type', payload.tokenType);
      response.setHeader('X-User-ID', payload.sub);

      return true;
    } catch (error) {
      // Log failed authentication
      const organizationId = request.headers['x-organization-id'];
      if (organizationId) {
        await this.auditService.logAuthentication(
          organizationId,
          null,
          'failed_login',
          request.ip,
          request.headers['user-agent'],
          false,
        );
      }

      throw new UnauthorizedException('Invalid or expired token');
    }
  }

  private extractToken(request: Request): string {
    const authHeader = request.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new UnauthorizedException('No token provided');
    }
    return authHeader.substring(7);
  }

  private setOrganizationContext(request: Request, organizationId: string): void {
    request.organizationId = organizationId;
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

    if (!requiredRoles || requiredRoles.length === 0) {
      return true;
    }

    const request = context.switchToHttp().getRequest();
    const user = request.user;

    if (!user) {
      throw new UnauthorizedException('User not authenticated');
    }

    const hasRole = requiredRoles.some((role) => user.role === role);

    if (!hasRole) {
      throw new ForbiddenException('Insufficient role');
    }

    return true;
  }
}
```

### Policy Guard

```typescript
// common/guards/policies.guard.ts
@Injectable()
export class PoliciesGuard implements CanActivate {
  constructor(
    private reflector: Reflector,
    private policyEngine: PolicyEngine,
    private auditService: AuditService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const policyRequirement = this.reflector.getAllAndOverride<PolicyRequirement>(
      'policy',
      [context.getHandler(), context.getClass()],
    );

    if (!policyRequirement) {
      return true;
    }

    const request = context.switchToHttp().getRequest();
    const user = request.user;

    if (!user) {
      throw new UnauthorizedException('User not authenticated');
    }

    const contextData: PolicyContext = {
      userId: user.sub,
      userRole: user.role,
      organizationId: user.organizationId,
      branchId: user.branchId,
      resource: policyRequirement.resource,
      action: policyRequirement.action,
      resourceId: request.params.id,
      resourceData: request.body,
      currentTime: new Date(),
    };

    const hasPermission = await this.policyEngine.evaluate(contextData);

    // Log permission check
    await this.auditService.logPermissionCheck(
      user.organizationId,
      user.sub,
      policyRequirement.resource,
      policyRequirement.action,
      hasPermission ? 'allow' : 'deny',
      hasPermission ? 'Policy allows' : 'Policy denies',
    );

    if (!hasPermission) {
      throw new ForbiddenException('Access denied by policy');
    }

    return true;
  }
}
```

### Decorators

```typescript
// common/decorators/auth.decorator.ts
export const Public = () => SetMetadata('isPublic', true);

export const Roles = (...roles: string[]) => SetMetadata('roles', roles);

export const Policy = (resource: string, action: string) =>
  SetMetadata('policy', { resource, action });

export const RequirePermission = (permission: string) =>
  SetMetadata('permission', permission);

// Usage in controllers
@Controller('invoices')
export class InvoicesController {
  @Post()
  @UseGuards(JwtAuthGuard)
  @Policy('invoice', 'create')
  async create(@Body() dto: CreateInvoiceDto) {
    return this.invoicesService.create(dto);
  }

  @Get()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('manager', 'administrator')
  async findAll() {
    return this.invoicesService.findAll();
  }

  @Put(':id')
  @UseGuards(JwtAuthGuard)
  @Policy('invoice', 'update')
  async update(
    @Param('id') id: string,
    @Body() dto: UpdateInvoiceDto,
  ) {
    return this.invoicesService.update(id, dto);
  }
}
```

---

## 7. Row-Level Security (RLS)

```typescript
// database/rls.middleware.ts
@Injectable()
export class RlsMiddleware implements NestMiddleware {
  constructor(private prisma: PrismaService) {}

  async use(req: Request, res: Response, next: NextFunction) {
    const user = (req as any).user;

    if (user) {
      // Set organization context for Prisma
      await this.prisma.$executeRaw`
        SELECT set_config('app.current_org_id', ${user.organizationId}, true)
      `;
    }

    next();
  }
}
```

### Database RLS Policies

```sql
-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;

-- Policy: Users can only see their organization data
CREATE POLICY users_org_isolation ON users
  FOR ALL
  TO application_role
  USING (organization_id = current_setting('app.current_org_id')::uuid);

CREATE POLICY products_org_isolation ON products
  FOR ALL
  TO application_role
  USING (organization_id = current_setting('app.current_org_id')::uuid);

CREATE POLICY invoices_org_isolation ON invoices
  FOR ALL
  TO application_role
  USING (organization_id = current_setting('app.current_org_id')::uuid);
```

---

## 8. Security Best Practices

### Token Security

1. **Short-lived access tokens**: 15 minutes
2. **Refresh token rotation**: Single-use
3. **Token revocation**: Maintain blacklist for compromised tokens
4. **Key rotation**: Rotate RSA keys every 6 months
5. **Secure storage**: Store tokens securely on client

### Password Security

1. **bcrypt hashing**: Cost factor 12 (NIST recommended)
2. **Password complexity**: Minimum 8 chars, mixed case, numbers, symbols
3. **Password history**: Prevent reuse of last 5 passwords
4. **Password expiration**: Optional, configurable (default: 90 days)
5. **Account lockout**: Lock after 5 failed attempts for 15 minutes

### API Security

1. **Rate limiting**: Per-endpoint limits
2. **Input validation**: All inputs validated
3. **SQL injection prevention**: Parameterized queries only
4. **XSS protection**: Sanitize all outputs
5. **CSRF protection**: For state-changing operations
6. **HTTPS only**: All communication encrypted

### Session Security

1. **Secure cookies**: HttpOnly, Secure, SameSite=strict
2. **Session timeout**: Auto-logout after inactivity
3. **Concurrent sessions**: Limit to 3 per user
4. **Session invalidation**: On logout, password change, suspicious activity

---

## Conclusion

OmniCore's security implementation provides:

1. **JWT Authentication**: Secure token-based auth with refresh rotation
2. **Password Security**: bcrypt hashing with complexity requirements
3. **MFA Support**: TOTP and backup codes
4. **Policy Engine**: Context-aware authorization
5. **RBAC**: Role hierarchy with permission inheritance
6. **Session Management**: Secure session handling
7. **Comprehensive Audit**: All actions logged with details
8. **RLS**: Database-level tenant isolation
9. **Guards & Decorators**: Easy to use security annotations
10. **Best Practices**: Industry-standard security measures

The system meets Iraqi business security requirements while providing flexibility for customization and extension.

**Next Steps**: Proceed to Deliverable #12 - Workflow & Automation Engine Implementation
