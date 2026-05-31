import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  const readOnlyRole = await prisma.role.findUnique({ where: { name: 'READ_ONLY' } });
  const readWriteRole = await prisma.role.findUnique({ where: { name: 'READ_WRITE' } });

  if (!readOnlyRole || !readWriteRole) {
    throw new Error('Los roles no existen en la base de datos. Asegúrate de ejecutar init.sql');
  }

  const salt = await bcrypt.genSalt(10);
  
  // Usuario Escritura (Admin)
  const adminPassword = await bcrypt.hash('admin123', salt);
  const admin = await prisma.user.upsert({
    where: { email: 'admin@datasphere.com' },
    update: {},
    create: {
      email: 'admin@datasphere.com',
      password_hash: adminPassword,
      UserRoles: {
        create: {
          role_id: readWriteRole.id,
        },
      },
    },
  });

  // Usuario Lectura (Normal)
  const userPassword = await bcrypt.hash('user123', salt);
  const user = await prisma.user.upsert({
    where: { email: 'user@datasphere.com' },
    update: {},
    create: {
      email: 'user@datasphere.com',
      password_hash: userPassword,
      UserRoles: {
        create: {
          role_id: readOnlyRole.id,
        },
      },
    },
  });

  console.log('Usuarios creados con éxito:');
  console.log('1. admin@datasphere.com / admin123 (READ_WRITE)');
  console.log('2. user@datasphere.com / user123 (READ_ONLY)');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
