import { Injectable } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';

/**
 * Token bo'lsa — foydalanuvchini yuklaydi, bo'lmasa (yoki yaroqsiz bo'lsa)
 * so'rovni anonim o'tkazadi. Ochiq, lekin foydalanuvchiga qarab javobi
 * farqlanishi mumkin bo'lgan yo'llar uchun (shaharlararo yopiq sinovi).
 */
@Injectable()
export class OptionalJwtAuthGuard extends AuthGuard('jwt') {
  handleRequest<TUser>(_err: Error | null, user: TUser | false): TUser | undefined {
    return user || undefined;
  }
}
