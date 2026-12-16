import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsLatitude, IsLongitude, IsOptional } from 'class-validator';

export const SAFETY_CHECK_RESPONSES = ['ok', 'help'] as const;
export type SafetyCheckResponse = (typeof SAFETY_CHECK_RESPONSES)[number];

/** Yo'lovchining "Hammasi joyidami?" so'roviga javobi. */
export class RespondSafetyCheckDto {
  @ApiProperty({ enum: SAFETY_CHECK_RESPONSES, description: "'ok' — hammasi joyida; 'help' — SOS" })
  @IsIn(SAFETY_CHECK_RESPONSES)
  response: SafetyCheckResponse;

  @ApiPropertyOptional({ description: "Yo'lovchi joyi (bo'lmasa — sezilgan paytdagi haydovchi joyi)", example: 41.0167 })
  @IsOptional()
  @IsLatitude()
  lat?: number;

  @ApiPropertyOptional({ example: 70.1436 })
  @IsOptional()
  @IsLongitude()
  lng?: number;
}
