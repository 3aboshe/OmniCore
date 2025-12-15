import { Injectable, UnauthorizedException, ConflictException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../prisma/prisma.service';
import { LoginDto } from './dto/login.dto';
import { RegisterDto } from './dto/register.dto';
import * as bcrypt from 'bcrypt';
import { v4 as uuidv4 } from 'uuid';

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwtService: JwtService,
  ) {}

  async register(registerDto: RegisterDto) {
    const { organizationName, businessType, email, password, firstName, lastName, phoneNumber } = registerDto;

    // Check if organization already exists
    const existingOrg = await this.prisma.organization.findFirst({
      where: { name: organizationName },
    });

    if (existingOrg) {
      throw new ConflictException('Organization already exists');
    }

    // Check if user already exists
    const existingUser = await this.prisma.user.findUnique({
      where: { email },
    });

    if (existingUser) {
      throw new ConflictException('User already exists');
    }

    // Hash password
    const saltRounds = 12;
    const passwordHash = await bcrypt.hash(password, saltRounds);

    // Create organization and admin user in a transaction
    const result = await this.prisma.$transaction(async (tx) => {
      // Create organization
      const organization = await tx.organization.create({
        data: {
          name: organizationName,
          businessType,
        },
      });

      // Create default branch
      const branch = await tx.branch.create({
        data: {
          organizationId: organization.id,
          name: 'Main Branch',
        },
      });

      // Create admin user
      const user = await tx.user.create({
        data: {
          organizationId: organization.id,
          branchId: branch.id,
          email,
          passwordHash,
          firstName,
          lastName,
          phoneNumber,
          status: 'ACTIVE',
        },
      });

      // Create admin role
      const adminRole = await tx.role.create({
        data: {
          name: 'ADMIN',
          description: 'Administrator',
          isSystemRole: true,
        },
      });

      // Assign role to user
      await tx.userRole.create({
        data: {
          userId: user.id,
          roleId: adminRole.id,
        },
      });

      // Create default permissions
      const permissions = [
        'users:create', 'users:read', 'users:update', 'users:delete',
        'products:create', 'products:read', 'products:update', 'products:delete',
        'customers:create', 'customers:read', 'customers:update', 'customers:delete',
        'invoices:create', 'invoices:read', 'invoices:update', 'invoices:delete',
      ];

      for (const perm of permissions) {
        const [resource, action] = perm.split(':');
        await tx.permission.upsert({
          where: { name: perm },
          create: { name: perm, resource, action },
          update: {},
        });
      }

      // Assign all permissions to admin role
      const allPermissions = await tx.permission.findMany();
      for (const perm of allPermissions) {
        await tx.rolePermission.upsert({
          where: {
            roleId_permissionId: {
              roleId: adminRole.id,
              permissionId: perm.id,
            },
          },
          create: {
            roleId: adminRole.id,
            permissionId: perm.id,
          },
          update: {},
        });
      }

      return { organization, user, branch };
    });

    // Generate tokens
    const tokens = await this.generateTokens(result.user.id, result.user.organizationId);

    return {
      user: {
        id: result.user.id,
        email: result.user.email,
        firstName: result.user.firstName,
        lastName: result.user.lastName,
        organizationId: result.organization.id,
        organizationName: result.organization.name,
      },
      ...tokens,
    };
  }

  async login(loginDto: LoginDto) {
    const { email, password } = loginDto;

    // Find user
    const user = await this.prisma.user.findUnique({
      where: { email },
      include: {
        organization: true,
        branch: true,
        userRoles: {
          include: {
            role: {
              include: {
                rolePermissions: {
                  include: {
                    permission: true,
                  },
                },
              },
            },
          },
        },
      },
    });

    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }

    if (user.status !== 'ACTIVE') {
      throw new UnauthorizedException('Account is not active');
    }

    // Verify password
    const isPasswordValid = await bcrypt.compare(password, user.passwordHash);

    if (!isPasswordValid) {
      throw new UnauthorizedException('Invalid credentials');
    }

    // Update last login
    await this.prisma.user.update({
      where: { id: user.id },
      data: { lastLoginAt: new Date() },
    });

    // Extract permissions
    const permissions = user.userRoles.flatMap(ur =>
      ur.role.rolePermissions.map(rp => rp.permission.name),
    );

    // Generate tokens
    const tokens = await this.generateTokens(user.id, user.organizationId);

    return {
      user: {
        id: user.id,
        email: user.email,
        firstName: user.firstName,
        lastName: user.lastName,
        organizationId: user.organizationId,
        organizationName: user.organization.name,
        branchId: user.branchId,
        permissions,
      },
      ...tokens,
    };
  }

  async refreshToken(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException('Invalid user');
    }

    return this.generateTokens(user.id, user.organizationId);
  }

  private async generateTokens(userId: string, organizationId: string) {
    const payload = { sub: userId, organizationId };
    const accessToken = await this.jwtService.signAsync(payload, {
      expiresIn: '15m',
    });

    const refreshToken = uuidv4();
    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000); // 7 days

    await this.prisma.refreshToken.create({
      data: {
        userId,
        token: refreshToken,
        expiresAt,
      },
    });

    return {
      accessToken,
      refreshToken,
      expiresIn: 900, // 15 minutes in seconds
    };
  }
}
