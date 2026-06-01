import { PrismaClient, Asset } from '@prisma/client';

const prisma = new PrismaClient();

export class AssetRepository {
  async findAll() {
    return prisma.asset.findMany({
      include: {
        Category: true,
        AssetHazardExposure: {
          include: { Hazard: true },
        },
        AssetConditions: {
          include: { Condition: true },
        },
      },
    });
  }

  async findById(id: number) {
    return prisma.asset.findUnique({
      where: { id },
      include: {
        Category: true,
        AssetHazardExposure: {
          include: { Hazard: true },
        },
        AssetConditions: {
          include: { Condition: true },
        },
      },
    });
  }

  async create(
    data: { name: string; latitude: number; longitude: number; category_id: number; base_value: number },
    hazard?: { id: number; value: number },
    condition_id?: number
  ) {
    return prisma.asset.create({
      data: {
        ...data,
        AssetHazardExposure: hazard ? {
          create: [{ hazard_id: hazard.id, exposure_value: hazard.value }]
        } : undefined,
        AssetConditions: condition_id ? {
          create: [{ condition_id }]
        } : undefined
      },
    });
  }

  async update(id: number, data: Partial<{ name: string; latitude: number; longitude: number; category_id: number; base_value: number }>) {
    return prisma.asset.update({
      where: { id },
      data,
    });
  }

  async delete(id: number) {
    return prisma.asset.delete({
      where: { id },
    });
  }

  async getTotalExposure(): Promise<number> {
    const result = await prisma.assetHazardExposure.aggregate({
      _sum: {
        exposure_value: true,
      },
    });
    return result._sum.exposure_value || 0;
  }
}
