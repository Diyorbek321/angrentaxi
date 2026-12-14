import { CallHandler, ExecutionContext, Injectable, NestInterceptor } from '@nestjs/common';
import { Observable, from, switchMap } from 'rxjs';
import { SettingsService } from './settings.service';
import { runAsIntercityBeta } from './intercity-beta';

/**
 * Shaharlararo yopiq sinovi: ro'yxatdagi foydalanuvchining so'rovini
 * `intercity-beta.ts` kontekstida bajaradi.
 *
 * Faqat shaharlararo bayrog'iga qaraydigan yo'llarda ishlaydi — qolgan
 * so'rovlar ortiqcha baza so'rovini olmaydi. Interceptor guard'lardan KEYIN
 * ishlaydi, ya'ni `req.user` allaqachon bazadan yuklangan.
 */
const INTERCITY_PATHS = /\/(intercity)(\/|\?|$)|\/drivers\/me\/services(\/|\?|$)/;

@Injectable()
export class IntercityBetaInterceptor implements NestInterceptor {
  constructor(private readonly settings: SettingsService) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    if (context.getType() !== 'http') return next.handle();
    const req = context.switchToHttp().getRequest<{ originalUrl?: string; url?: string; user?: { phone?: string } }>();
    const url = req.originalUrl ?? req.url ?? '';
    if (!req.user?.phone || !INTERCITY_PATHS.test(url)) return next.handle();

    return from(this.settings.isIntercityBetaPhone(req.user.phone)).pipe(
      switchMap((beta) =>
        beta
          ? new Observable<unknown>((subscriber) =>
              runAsIntercityBeta(() => next.handle().subscribe(subscriber)),
            )
          : next.handle(),
      ),
    );
  }
}
