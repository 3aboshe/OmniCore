import { Controller, Get, UseGuards, Req } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { PrismaService } from '../prisma/prisma.service';

@ApiTags('organizations')
@ApiBearerAuth()
@Controller('organizations')
@UseGuards()
export class OrganizationsController {
  constructor(private prisma: PrismaService) {}

  @Get('profile')
  async getProfile(@Req() req) {
    const { organizationId } = req.user;

    const organization = await this.prisma.organization.findUnique({
      where: { id: organizationId },
      select: {
        id: true,
        name: true,
        businessType: true,
        currency: true,
        timezone: true,
        subscriptionPlan: true,
        createdAt: true,
      },
    });

    return organization;
  }
}
