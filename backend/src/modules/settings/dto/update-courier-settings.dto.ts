import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsInt, IsNumber, IsOptional, Max, Min } from 'class-validator';

/** Mashinasiz kuryerlar (migr 059): transport bo'yicha masofa va yosh. */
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
}
