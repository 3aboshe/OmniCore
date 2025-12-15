import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNumber, IsOptional, IsBoolean, Min } from 'class-validator';

export class CreateProductDto {
  @ApiProperty({
    description: 'Product SKU',
    example: 'PRD-001',
  })
  @IsString()
  sku: string;

  @ApiProperty({
    description: 'Product name',
    example: 'Iraqi Dates - Premium',
  })
  @IsString()
  name: string;

  @ApiProperty({
    description: 'Product description',
    example: 'High-quality Iraqi dates from Najaf',
    required: false,
  })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiProperty({
    description: 'Category ID',
    example: 'cat-123',
    required: false,
  })
  @IsOptional()
  @IsString()
  categoryId?: string;

  @ApiProperty({
    description: 'Unit of measurement',
    example: 'kg',
  })
  @IsString()
  unit: string;

  @ApiProperty({
    description: 'Purchase price',
    example: 5000,
  })
  @IsNumber()
  @Min(0)
  purchasePrice: number;

  @ApiProperty({
    description: 'Selling price',
    example: 7500,
  })
  @IsNumber()
  @Min(0)
  sellingPrice: number;

  @ApiProperty({
    description: 'Minimum stock level',
    example: 10,
    required: false,
  })
  @IsOptional()
  @IsNumber()
  @Min(0)
  minStockLevel?: number;

  @ApiProperty({
    description: 'Track inventory',
    example: true,
    required: false,
  })
  @IsOptional()
  @IsBoolean()
  trackInventory?: boolean;
}
