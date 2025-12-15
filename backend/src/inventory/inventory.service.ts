import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateProductDto } from './dto/create-product.dto';

@Injectable()
export class InventoryService {
  constructor(private prisma: PrismaService) {}

  async createProduct(user: any, createProductDto: CreateProductDto) {
    const { organizationId, branchId } = user;

    // Check if SKU already exists
    const existingProduct = await this.prisma.product.findFirst({
      where: {
        organizationId,
        sku: createProductDto.sku,
      },
    });

    if (existingProduct) {
      throw new BadRequestException('Product with this SKU already exists');
    }

    // Create product
    const product = await this.prisma.product.create({
      data: {
        organizationId,
        ...createProductDto,
      },
      include: {
        category: true,
      },
    });

    return product;
  }

  async getProducts(user: any, filters?: { categoryId?: string; search?: string }) {
    const { organizationId } = user;

    const where: any = {
      organizationId,
      isActive: true,
    };

    if (filters?.categoryId) {
      where.categoryId = filters.categoryId;
    }

    if (filters?.search) {
      where.OR = [
        { name: { contains: filters.search, mode: 'insensitive' } },
        { sku: { contains: filters.search, mode: 'insensitive' } },
      ];
    }

    const products = await this.prisma.product.findMany({
      where,
      include: {
        category: true,
        stockMovements: {
          take: 10,
          orderBy: { createdAt: 'desc' },
        },
      },
      orderBy: { name: 'asc' },
    });

    // Calculate current stock for each product
    const productsWithStock = await Promise.all(
      products.map(async (product) => {
        const stockMovement = await this.prisma.stockMovement.aggregate({
          where: {
            productId: product.id,
            branchId: user.branchId,
          },
          _sum: {
            quantity: true,
          },
        });

        const currentStock = stockMovement._sum.quantity || 0;

        return {
          ...product,
          currentStock,
        };
      }),
    );

    return productsWithStock;
  }

  async getProduct(user: any, productId: string) {
    const { organizationId } = user;

    const product = await this.prisma.product.findFirst({
      where: {
        id: productId,
        organizationId,
      },
      include: {
        category: true,
        stockMovements: {
          orderBy: { createdAt: 'desc' },
          take: 50,
        },
      },
    });

    if (!product) {
      throw new NotFoundException('Product not found');
    }

    // Calculate current stock
    const stockMovement = await this.prisma.stockMovement.aggregate({
      where: {
        productId: product.id,
        branchId: user.branchId,
      },
      _sum: {
        quantity: true,
      },
    });

    return {
      ...product,
      currentStock: stockMovement._sum.quantity || 0,
    };
  }

  async updateProduct(user: any, productId: string, updateData: Partial<CreateProductDto>) {
    const { organizationId } = user;

    const product = await this.prisma.product.findFirst({
      where: {
        id: productId,
        organizationId,
      },
    });

    if (!product) {
      throw new NotFoundException('Product not found');
    }

    // Check SKU uniqueness if updating SKU
    if (updateData.sku && updateData.sku !== product.sku) {
      const existingProduct = await this.prisma.product.findFirst({
        where: {
          organizationId,
          sku: updateData.sku,
        },
      });

      if (existingProduct) {
        throw new BadRequestException('Product with this SKU already exists');
      }
    }

    const updatedProduct = await this.prisma.product.update({
      where: { id: productId },
      data: updateData,
      include: {
        category: true,
      },
    });

    return updatedProduct;
  }

  async deleteProduct(user: any, productId: string) {
    const { organizationId } = user;

    const product = await this.prisma.product.findFirst({
      where: {
        id: productId,
        organizationId,
      },
    });

    if (!product) {
      throw new NotFoundException('Product not found');
    }

    // Soft delete - just mark as inactive
    await this.prisma.product.update({
      where: { id: productId },
      data: { isActive: false },
    });

    return { message: 'Product deleted successfully' };
  }

  async adjustStock(user: any, productId: string, quantity: number, type: string, notes?: string) {
    const { organizationId, branchId } = user;

    const product = await this.prisma.product.findFirst({
      where: {
        id: productId,
        organizationId,
      },
    });

    if (!product) {
      throw new NotFoundException('Product not found');
    }

    const stockMovement = await this.prisma.stockMovement.create({
      data: {
        productId,
        branchId,
        type: type.toUpperCase() as any,
        quantity,
        unitCost: product.purchasePrice,
        notes,
      },
    });

    return stockMovement;
  }

  async getLowStockProducts(user: any) {
    const { organizationId, branchId } = user;

    const products = await this.prisma.product.findMany({
      where: {
        organizationId,
        isActive: true,
        trackInventory: true,
      },
      include: {
        category: true,
        stockMovements: {
          where: { branchId },
          orderBy: { createdAt: 'desc' },
          take: 1,
        },
      },
    });

    const lowStockProducts = [];

    for (const product of products) {
      const totalStock = await this.prisma.stockMovement.aggregate({
        where: {
          productId: product.id,
          branchId,
        },
        _sum: {
          quantity: true,
        },
      });

      const currentStock = totalStock._sum.quantity || 0;

      if (currentStock <= product.minStockLevel) {
        lowStockProducts.push({
          ...product,
          currentStock,
        });
      }
    }

    return lowStockProducts;
  }
}
