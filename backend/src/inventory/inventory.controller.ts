import { Controller, Get, Post, Put, Delete, Body, Param, Query, UseGuards, Req } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { InventoryService } from './inventory.service';
import { CreateProductDto } from './dto/create-product.dto';

@ApiTags('inventory')
@ApiBearerAuth()
@Controller('inventory')
@UseGuards()
export class InventoryController {
  constructor(private inventoryService: InventoryService) {}

  @Post('products')
  @ApiOperation({ summary: 'Create new product' })
  async createProduct(@Req() req, @Body() createProductDto: CreateProductDto) {
    return this.inventoryService.createProduct(req.user, createProductDto);
  }

  @Get('products')
  @ApiOperation({ summary: 'Get all products' })
  async getProducts(
    @Req() req,
    @Query('categoryId') categoryId?: string,
    @Query('search') search?: string,
  ) {
    return this.inventoryService.getProducts(req.user, { categoryId, search });
  }

  @Get('products/low-stock')
  @ApiOperation({ summary: 'Get products with low stock' })
  async getLowStockProducts(@Req() req) {
    return this.inventoryService.getLowStockProducts(req.user);
  }

  @Get('products/:id')
  @ApiOperation({ summary: 'Get product by ID' })
  async getProduct(@Req() req, @Param('id') id: string) {
    return this.inventoryService.getProduct(req.user, id);
  }

  @Put('products/:id')
  @ApiOperation({ summary: 'Update product' })
  async updateProduct(
    @Req() req,
    @Param('id') id: string,
    @Body() updateData: Partial<CreateProductDto>,
  ) {
    return this.inventoryService.updateProduct(req.user, id, updateData);
  }

  @Delete('products/:id')
  @ApiOperation({ summary: 'Delete product' })
  async deleteProduct(@Req() req, @Param('id') id: string) {
    return this.inventoryService.deleteProduct(req.user, id);
  }

  @Post('products/:id/adjust-stock')
  @ApiOperation({ summary: 'Adjust product stock' })
  async adjustStock(
    @Req() req,
    @Param('id') id: string,
    @Body() data: { quantity: number; type: string; notes?: string },
  ) {
    return this.inventoryService.adjustStock(req.user, id, data.quantity, data.type, data.notes);
  }
}
