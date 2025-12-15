import { Injectable, OnModuleInit } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';

@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit {
  async onModuleInit() {
    await this.$connect();

    // Set up middleware for audit logging
    this.$use(async (params, next) => {
      const result = await next(params);

      // Log all mutations
      if (['create', 'update', 'delete'].includes(params.action)) {
        const model = params.model;
        const entityId = result?.id;

        if (entityId) {
          await this.auditLog.create({
            data: {
              organizationId: result.organizationId || 'unknown',
              action: params.action.toUpperCase(),
              entity: model,
              entityId: entityId,
              oldValues: params.action === 'update' ? params.args.data : undefined,
              newValues: result,
            },
          });
        }
      }

      return result;
    });
  }

  async onModuleDestroy() {
    await this.$disconnect();
  }
}
