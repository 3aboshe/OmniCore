import { Module } from '@nestjs/common';
import { OrganizationsController } from './organizations.controller';

@Module({
  controllers: [OrganizationsController],
  exports: [],
})
export class OrganizationsModule {}
