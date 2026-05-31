import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import { UserRepository } from '../../domain/repositories/UserRepository';

const JWT_SECRET = process.env.JWT_SECRET || 'fallback_secret';

export class AuthService {
  private userRepository = new UserRepository();

  async register(email: string, passwordPlain: string) {
    const existingUser = await this.userRepository.findByEmail(email);
    if (existingUser) {
      throw new Error('El correo electrónico ya está registrado');
    }

    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(passwordPlain, salt);

    const newUser = await this.userRepository.create(email, passwordHash);

    return {
      id: newUser.id,
      email: newUser.email,
      roles: newUser.UserRoles.map((ur) => ur.Role.name),
    };
  }

  async login(email: string, passwordPlain: string) {
    const user = await this.userRepository.findByEmail(email);
    if (!user) {
      throw new Error('Credenciales inválidas');
    }

    const isMatch = await bcrypt.compare(passwordPlain, user.password_hash);
    if (!isMatch) {
      throw new Error('Credenciales inválidas');
    }

    const roles = user.UserRoles.map((ur) => ur.Role.name);

    const token = jwt.sign(
      { userId: user.id, roles },
      JWT_SECRET,
      { expiresIn: '8h' }
    );

    return {
      token,
      user: {
        id: user.id,
        email: user.email,
        roles,
      },
    };
  }
}
