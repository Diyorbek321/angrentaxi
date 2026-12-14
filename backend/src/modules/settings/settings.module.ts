import { Module } from '@nestjs/common';
import { APP_INTERCEPTOR } from '@nestjs/core';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SettingsController } from './settings.controller';
import { SettingsService } from './settings.service';
import { FinancePolicyService } from './finance-policy.service';
import { IntercityBetaInterceptor } from './intercity-beta.interceptor';
import { PlatformSettings } from '../../database/entities/platform-settings.entity';

@Module({
  imports: [TypeOrmModule.forFeature([PlatformSettings])],
  controllers: [SettingsController],
  providers: [
    SettingsService,
    FinancePolicyService,
    // Shaharlararo yopiq sinovi (`intercity-beta.ts`) — global, lekin faqat
    // shaharlararo yo'llarida ishlaydi.
    { provide: APP_INTERCEPTOR, useClass: IntercityBetaInterceptor },
  ],
  exports: [SettingsService, FinancePolicyService],
})
export class SettingsModule {}
