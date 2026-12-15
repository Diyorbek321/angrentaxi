import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsInt, IsNumber, IsOptional, Max, Min } from 'class-validator';

/** Mashinasiz kuryerlar (migr 059, 061): transport bo'yicha masofa, yosh va tezlik. */
export class UpdateCourierSettingsDto {
  @ApiPropertyOptional({ example: 2, description: 'Piyoda kuryer: eng uzoq masofa, km' })
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 1 })
  @Min(0.5)
  @Max(10)
  courierFootMaxKm?: number;

  @ApiPropertyOptional({ example: 5, description: 'Velosiped kuryer: eng uzoq masofa, km' })
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 1 })
  @Min(1)
  @Max(30)
  courierBicycleMaxKm?: number;

  @ApiPropertyOptional({ example: 12, description: 'Moped/moto kuryer: eng uzoq masofa, km' })
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 1 })
  @Min(1)
  @Max(100)
  courierMotoMaxKm?: number;

  @ApiPropertyOptional({ example: 18, description: 'Kuryer minimal yoshi' })
  @IsOptional()
  @IsInt()
  @Min(16)
  @Max(30)
  courierMinAge?: number;

  // Tezliklar (migr 061) — mashinasiz kuryer ETA'si: masofa ÷ tezlik
  // (`drivers/courier-eta.ts`). Prod OSRM'da faqat mashina profili bor.
  @ApiPropertyOptional({ example: 4.5, description: 'Piyoda kuryer: o\'rtacha tezlik, km/soat' })
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 1 })
  @Min(2)
  @Max(8)
  courierFootSpeedKmh?: number;

  @ApiPropertyOptional({ example: 14, description: 'Velosiped kuryer: o\'rtacha tezlik, km/soat' })
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 1 })
  @Min(5)
  @Max(30)
  courierBicycleSpeedKmh?: number;

  @ApiPropertyOptional({ example: 28, description: 'Moped/moto kuryer: o\'rtacha tezlik, km/soat' })
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 1 })
  @Min(10)
  @Max(60)
  courierMotoSpeedKmh?: number;
}
