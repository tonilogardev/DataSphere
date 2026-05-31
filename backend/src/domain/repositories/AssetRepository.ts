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

  async findById(id: string) {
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

  async create(data: { latitude: number; longitude: number; category_id: number; base_value: number }) {
    return prisma.asset.create({
      data,
    });
  }

  async update(id: string, data: Partial<{ latitude: number; longitude: number; category_id: number; base_value: number }>) {
    return prisma.asset.update({
      where: { id },
      data,
    });
  }

  async delete(id: string) {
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
