import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { FirebaseService } from './firebase.service';
import {
  driverArrivedText,
  newOrderOfferText,
  orderAcceptedText,
  orderCancelledText,
  tripCompletedText,
} from './order-notification-texts';
import {
  bonusAwardedText,
  lostItemAnsweredText,
  lostItemReportedText,
  supportReplyText,
  vendorOrderCancelledText,
  verificationDueText,
} from './misc-notification-texts';
import { LocalizedPush, PushText, userLanguage } from './push-text';
import { otpSmsText } from './sms-texts';
import type { AppLanguage } from '../../common/i18n/error-messages';
import { EskizService } from './eskiz.service';
import { User, UserRole } from '../../database/entities/user.entity';
import { accountRoleOf } from '../auth/session-role';
import { Order } from '../../database/entities/order.entity';
import { Driver } from '../../database/entities/driver.entity';
import { NotificationLog } from '../../database/entities/notification-log.entity';
import {
  BroadcastAudience,
  PushNotificationLog,
} from '../../database/entities/push-notification-log.entity';

/** Admin yozgan ommaviy xabar; ruscha maydonlar ixtiyoriy. */
export interface BroadcastText {
  title: string;
  body: string;
  titleRu?: string | null;
  bodyRu?: string | null;
}

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    private readonly firebaseService: FirebaseService,
    private readonly eskizService: EskizService,
    @InjectRepository(NotificationLog)
    private readonly notificationLogRepository: Repository<NotificationLog>,
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
    @InjectRepository(PushNotificationLog)
    private readonly pushNotificationLogRepository: Repository<PushNotificationLog>,
  ) {}

  // Super Admin > Marketing > Push Notifications. Best-effort per user — one
  // bad/expired token must never abort the whole broadcast. Persists a
  // PushNotificationLog row regardless of how many actually succeeded, so
  // the send-history list always reflects what was attempted. Each user gets
  // the text in their `users.language`; Russian falls back to Uzbek when the
  // admin left the Russian fields empty.
  async broadcast(
    text: BroadcastText,
    audience: BroadcastAudience,
    performedByUserId: string,
  ): Promise<PushNotificationLog> {
    const roleFilter =
      audience === BroadcastAudience.CUSTOMERS
        ? [UserRole.PASSENGER]
        : audience === BroadcastAudience.DRIVERS
          ? [UserRole.DRIVER]
          : [UserRole.PASSENGER, UserRole.DRIVER];

    const recipients = await this.userRepository
      .createQueryBuilder('u')
      .where('u.role IN (:...roles)', { roles: roleFilter })
      .andWhere('u.fcm_token IS NOT NULL')
      .getMany();

    // Ruscha faqat juft holda: yarmi ruscha, yarmi o'zbekcha push chiqmasin.
    const ruTitle = text.titleRu?.trim();
    const ruBody = text.bodyRu?.trim();
    const titleRu = ruTitle && ruBody ? ruTitle : null;
    const bodyRu = ruTitle && ruBody ? ruBody : null;
    const uz: PushText = { title: text.title, body: text.body };
    const byLanguage: Record<AppLanguage, PushText> = {
      uz,
      ru: titleRu && bodyRu ? { title: titleRu, body: bodyRu } : uz,
    };

    let sentCount = 0;
    for (const user of recipients) {
      const { title, body } = byLanguage[userLanguage(user)];
      try {
        await this.firebaseService.sendPush(user.fcmToken as string, title, body);
        sentCount += 1;
      } catch (error) {
        this.logger.warn(
          `Broadcast push failed for user ${user.id}: ${error instanceof Error ? error.message : error}`,
        );
      }
    }

    return this.pushNotificationLogRepository.save(
      this.pushNotificationLogRepository.create({
        title: text.title,
        body: text.body,
        titleRu,
        bodyRu,
        audience,
        sentCount,
        createdByUserId: performedByUserId,
      }),
    );
  }

  async getBroadcastHistory(page: number = 1, limit: number = 20): Promise<{
    broadcasts: PushNotificationLog[];
    total: number;
    page: number;
    limit: number;
  }> {
    const [broadcasts, total] = await this.pushNotificationLogRepository.findAndCount({
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });
    return { broadcasts, total, page, limit };
  }

  // Persists the in-app notification history row. Deliberately isolated in
  // its own try/catch so a logging bug (bad DB state, constraint violation,
  // etc.) can never take down the actual push-sending path above it — push
  // delivery is the more important side effect and must not depend on this
  // succeeding.
  private async logNotification(
    userId: string,
    title: string,
    body: string,
    event: string,
  ): Promise<void> {
    try {
      await this.notificationLogRepository.save(
        this.notificationLogRepository.create({ userId, title, body, event }),
      );
    } catch (error) {
      this.logger.warn(
        `Failed to persist notification log for user ${userId} (event=${event}): ${error instanceof Error ? error.message : error}`,
      );
    }
  }

  async notifyOrderAccepted(
    passenger: User,
    driver: Driver,
    order: Order,
  ): Promise<void> {
    const { title, body } = orderAcceptedText(driver.user, userLanguage(passenger));

    const token = passengerPushToken(passenger);
    if (token) {
      await this.firebaseService.sendPush(
        token,
        title,
        body,
        {
          orderId: order.id,
          event: 'order_accepted',
          driverId: driver.id,
        },
      );
    }

    await this.logNotification(passenger.id, title, body, 'order_accepted');

    this.logger.log(`Notified passenger ${passenger.id} of driver acceptance`);
  }

  async notifyDriverArrived(passenger: User, order: Order): Promise<void> {
    const { title, body } = driverArrivedText(userLanguage(passenger));

    const token = passengerPushToken(passenger);
    if (token) {
      await this.firebaseService.sendPush(
        token,
        title,
        body,
        {
          orderId: order.id,
          event: 'driver_arrived',
        },
      );
    }

    await this.logNotification(passenger.id, title, body, 'driver_arrived');
  }

  async notifyTripCompleted(passenger: User, finalPrice: number, order: Order): Promise<void> {
    const { title, body } = tripCompletedText(finalPrice, userLanguage(passenger));

    const token = passengerPushToken(passenger);
    if (token) {
      await this.firebaseService.sendPush(
        token,
        title,
        body,
        {
          orderId: order.id,
          event: 'trip_completed',
          finalPrice: finalPrice.toString(),
        },
      );
    }

    await this.logNotification(passenger.id, title, body, 'trip_completed');
  }

  /**
   * Data-only push (FirebaseService.sendDataPush): ilova o'ldirilgan bo'lsa
   * ham haydovchi ilovasi taklifni qo'ng'iroqdek jiringlatadi. [expiresAt] —
   * taklif tugash vaqti (ms); ilova eskirgan taklif uchun jiringlamaydi.
   */
  async notifyNewOrderOffer(driver: User, order: Order, expiresAt?: number): Promise<void> {
    const { title, body } = newOrderOfferText(order.pickupAddress, userLanguage(driver));

    if (driver.fcmToken) {
      await this.firebaseService.sendDataPush(
        driver.fcmToken,
        title,
        body,
        {
          orderId: order.id,
          event: 'new_order_offer',
          pickupAddress: order.pickupAddress || '',
          dropoffAddress: order.dropoffAddress || '',
          estimatedPrice: order.estimatedPrice.toString(),
          ...(expiresAt !== undefined && { expiresAt: String(expiresAt) }),
          // Server soatidagi yuborish vaqti: ilova qolgan muddatni
          // `expiresAt - sentAt` dan oladi, TELEFON soatidan emas — soati
          // 15 s oldinda turgan telefon har taklifni "eskirgan" deb
          // tashlardi, orqada turgani esa daqiqalab jiringlardi.
          ...(expiresAt !== undefined && { sentAt: String(Date.now()) }),
        },
        expiresAt,
      );
    }

    await this.logNotification(driver.id, title, body, 'new_order_offer');
  }

  async notifyOrderCancelled(
    targetUser: User,
    order: Order,
    reason?: string,
  ): Promise<void> {
    const { title, body } = orderCancelledText(reason, userLanguage(targetUser));

    // Buyurtmaning haydovchisi — driver ilovasi; aks holda u yo'lovchi tomoni.
    const token =
      order.driverId === targetUser.id ? targetUser.fcmToken : passengerPushToken(targetUser);
    if (token) {
      await this.firebaseService.sendPush(
        token,
        title,
        body,
        {
          orderId: order.id,
          event: 'order_cancelled',
          reason: reason || '',
        },
      );
    }

    await this.logNotification(targetUser.id, title, body, 'order_cancelled');
  }

  /**
   * Haydovchiga: yo'lovchi uning mashinasida buyum qoldirgan. Tavsif matnda
   * turadi — haydovchi bildirishnomaning o'zidan qidirishni boshlay olsin.
   * Yo'lovchi telefoni ATAYLAB yo'q: topshirishni dispetcher tashkil qiladi.
   */
  async notifyLostItemReported(driver: User, description: string): Promise<void> {
    const { title, body } = lostItemReportedText(description, userLanguage(driver));
    if (driver.fcmToken) {
      await this.firebaseService.sendPush(driver.fcmToken, title, body, { event: 'lost_item_reported' });
    }
    await this.logNotification(driver.id, title, body, 'lost_item_reported');
  }

  /** Yo'lovchiga: haydovchi buyumni topdimi-yo'qmi. */
  async notifyLostItemAnswered(passenger: User, found: boolean): Promise<void> {
    const { title, body } = lostItemAnsweredText(found, userLanguage(passenger));
    const token = passengerPushToken(passenger);
    if (token) {
      await this.firebaseService.sendPush(token, title, body, { event: 'lost_item_answered' });
    }
    await this.logNotification(passenger.id, title, body, 'lost_item_answered');
  }

  async notifySupportReply(recipient: User): Promise<void> {
    const { title, body } = supportReplyText(userLanguage(recipient));

    if (recipient.fcmToken) {
      await this.firebaseService.sendPush(
        recipient.fcmToken,
        title,
        body,
        {
          event: 'support_reply',
        },
      );
    }

    await this.logNotification(recipient.id, title, body, 'support_reply');
  }

  /**
   * Haydovchiga bonus yozilgani haqida xabar.
   *
   * NEGA aniq matn kerak: bonus haydovchining hamyoniga jimgina tushadi va
   * u faqat daromad ekranini ochsagina ko'radi. "Sizga bonus berildi" degan
   * umumiy matn esa savol tug'diradi — qaysi shart bajarildi, qancha pul
   * keldi? Shuning uchun qoida nomi ham, summa ham matnning o'zida turadi.
   *
   * Summa `uz-UZ` bilan formatlanadi (drivers.service.ts dagi balans matni
   * bilan bir xil): haydovchi "25 000 so'm" ni bir qarashda o'qiydi,
   * "25000" ni esa o'qishga to'xtaydi.
   */
  async notifyBonusAwarded(driver: User, bonusName: string, amount: number): Promise<void> {
    const { title, body } = bonusAwardedText(bonusName, amount, userLanguage(driver));

    if (driver.fcmToken) {
      await this.firebaseService.sendPush(driver.fcmToken, title, body, {
        event: 'bonus_awarded',
        bonusName,
        amount: amount.toString(),
      });
    }

    await this.logNotification(driver.id, title, body, 'bonus_awarded');
  }

  /**
   * Davriy tekshiruv muddati haqida haydovchiga eslatma.
   *
   * NEGA aniq ro'yxat matnda: "hujjatlaringizni yangilang" degan umumiy
   * xabar haydovchini ilovani ochib, qaysi biri ekanini qidirishga majbur
   * qiladi va ko'pchilik shunchaki e'tiborsiz qoldiradi. Nomi va qolgan
   * kunlari yozilgan xabar esa darhol harakatga chorlaydi.
   *
   * `overdue` va `due_soon` matni ATAYLAB har xil: birinchisi allaqachon
   * ishdan chetlatish xavfi, ikkinchisi shunchaki ogohlantirish.
   */
  async notifyVerificationDue(
    driver: User,
    labels: string[],
    hasOverdue: boolean,
  ): Promise<void> {
    const { title, body } = verificationDueText(labels, hasOverdue, userLanguage(driver));

    if (driver.fcmToken) {
      await this.firebaseService.sendPush(driver.fcmToken, title, body, {
        event: 'verification_due',
        codes: labels.join('|'),
      });
    }

    await this.logNotification(driver.id, title, body, 'verification_due');
  }

  /**
   * Hamyon harakati haqida xabar (to'ldirish, qo'lda tuzatish, qaytarim,
   * kuryerga hamyon eslatmasi). Matnni chaqiruvchi tuzadi — summa va sabab
   * matnning o'zida turishi kerak (`notifyBonusAwarded` dagi sabab bilan).
   */
  async notifyWalletEvent(
    recipient: User,
    text: LocalizedPush,
    event: string,
    data: Record<string, string> = {},
  ): Promise<void> {
    const { title, body } = text(userLanguage(recipient));
    if (recipient.fcmToken) {
      await this.firebaseService.sendPush(recipient.fcmToken, title, body, { event, ...data });
    }

    await this.logNotification(recipient.id, title, body, event);
  }

  /**
   * Bir nechta foydalanuvchiga id bo'yicha bir xil xabar (shaharlararo:
   * qatnovdagi barcha yo'lovchilar). Chaqiruvchida faqat id bor — `User`
   * qatorlarini shu yerda bitta so'rov bilan oladi.
   *
   * Har biri ALOHIDA himoyalangan: bitta eskirgan token qolgan yo'lovchilarni
   * xabarsiz qoldirmasligi kerak (`broadcast` dagi bilan bir xil qoida), va
   * push hech qachon chaqiruvchining so'rovini yiqitmaydi.
   */
  async notifyUserIds(
    userIds: readonly string[],
    text: LocalizedPush,
    event: string,
    data: Record<string, string> = {},
  ): Promise<void> {
    const unique = [...new Set(userIds)];
    if (unique.length === 0) return;

    const users = await this.userRepository.find({ where: { id: In(unique) } });
    for (const user of users) {
      const { title, body } = text(userLanguage(user));
      if (user.fcmToken) {
        try {
          await this.firebaseService.sendPush(user.fcmToken, title, body, { event, ...data });
        } catch (error) {
          this.logger.warn(
            `Push failed for user ${user.id} (event=${event}): ${error instanceof Error ? error.message : error}`,
          );
        }
      }
      await this.logNotification(user.id, title, body, event);
    }
  }

  /**
   * Safar xavfsizligi so'rovi ("Hammasi joyidami?") — yo'lovchiga YUQORI
   * ustuvorlikdagi data-push: ilova fonda ham javob oynasini ochadi, iOS'da
   * esa APNs alert ko'rinadi. Push hech qachon chaqiruvchini yiqitmaydi.
   */
  async notifyPassengerSafetyCheck(
    passengerId: string,
    text: LocalizedPush,
    data: Record<string, string>,
    expiresAt?: number,
  ): Promise<void> {
    const passenger = await this.userRepository.findOne({ where: { id: passengerId } });
    if (!passenger) return;
    const { title, body } = text(userLanguage(passenger));
    const token = passengerPushToken(passenger);
    if (token) {
      try {
        await this.firebaseService.sendDataPush(token, title, body, data, expiresAt);
      } catch (error) {
        this.logger.warn(
          `Safety check push failed for user ${passengerId}: ${error instanceof Error ? error.message : error}`,
        );
      }
    }
    await this.logNotification(passengerId, title, body, 'safety_check');
  }

  /**
   * Sotuvchiga: mijoz qabul qilinmagan ovqat/market buyurtmasini bekor qildi
   * (docs/specs/food-market-ux-v5.md §1).
   */
  async notifyVendorOrderCancelled(
    owner: User,
    kind: 'food' | 'market',
    orderId: string,
    reason: string | null,
  ): Promise<void> {
    const { title, body } = vendorOrderCancelledText(reason, userLanguage(owner));
    const event = `${kind}_order_cancelled`;
    if (owner.fcmToken) {
      await this.firebaseService.sendPush(owner.fcmToken, title, body, {
        event,
        orderId,
        cancelledBy: 'customer',
        reason: reason ?? '',
      });
    }
    await this.logNotification(owner.id, title, body, event);
  }

  async sendOtpSms(phone: string, code: string, language: AppLanguage = 'uz'): Promise<void> {
    await this.eskizService.sendSms(phone, otpSmsText(code, language));
  }

  // Caller's own notification history, newest first. Flat-capped list (no
  // cursor/offset pagination yet) — plenty for the mobile in-app list.
  async listForUser(userId: string, limit = 50): Promise<NotificationLog[]> {
    return this.notificationLogRepository.find({
      where: { userId },
      order: { createdAt: 'DESC' },
      take: limit,
    });
  }

  // Marks a single notification read. Scoped to userId in the query itself
  // (not a separate ownership check after fetch) so another user's
  // notification is indistinguishable from a nonexistent one — both 404.
  async markRead(id: string, userId: string): Promise<NotificationLog> {
    const log = await this.notificationLogRepository.findOne({ where: { id, userId } });

    if (!log) {
      throw new NotFoundException(`Notification ${id} not found`);
    }

    log.read = true;

    return this.notificationLogRepository.save(log);
  }

  // Marks every unread notification belonging to the caller as read in one
  // query; returns how many rows were affected.
  async markAllRead(userId: string): Promise<{ updated: number }> {
    const result = await this.notificationLogRepository.update(
      { userId, read: false },
      { read: true },
    );

    return { updated: result.affected ?? 0 };
  }
}

/**
 * Yo'lovchi tomoniga push tokeni. Haydovchi akkaunti o'zi taksi chaqirganda
 * xabar uning YO'LOVCHI ilovasiga borishi kerak (`passengerAppFcmToken`,
 * migratsiya 057) — `fcmToken` uning driver ilovasiniki. Haydovchi bo'lmagan
 * akkauntlarda bitta token.
 */
export function passengerPushToken(
  user: Pick<User, 'role' | 'accountRole' | 'fcmToken' | 'passengerAppFcmToken'>,
): string | null {
  return accountRoleOf(user) === UserRole.DRIVER ? (user.passengerAppFcmToken ?? null) : user.fcmToken;
}
