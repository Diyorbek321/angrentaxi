import { ApiProperty, ApiPropertyOptional, PartialType } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsBoolean,
  IsIn,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  MinLength,
  ValidateIf,
} from 'class-validator';
import { PaginationDto } from '../../orders/dto/pagination.dto';
import { ANGREN_BOUNDS, PLACE_KINDS, PlaceKind } from '../places/places.types';

const trim = ({ value }: { value: unknown }) => (typeof value === 'string' ? value.trim() : value);

/** Bo'sh qatorlar tashlanadi, takrorlar bitta qoladi. */
const cleanNames = ({ value }: { value: unknown }) =>
  Array.isArray(value)
    ? [...new Set(value.map((v) => (typeof v === 'string' ? v.trim() : v)).filter((v) => v !== ''))]
    : value;

/** Bo'sh ko'cha — "ko'cha yo'q" (null), bo'sh satr emas. */
const emptyToNull = ({ value }: { value: unknown }) => {
  if (typeof value !== 'string') return value;
  const trimmed = value.trim();
  return trimmed === '' ? null : trimmed;
};

const LAT_MESSAGE = `Kenglik Angren hududida bo'lishi kerak (${ANGREN_BOUNDS.minLat}–${ANGREN_BOUNDS.maxLat}). Kenglik va uzunlik almashib ketmaganini tekshiring`;
const LNG_MESSAGE = `Uzunlik Angren hududida bo'lishi kerak (${ANGREN_BOUNDS.minLng}–${ANGREN_BOUNDS.maxLng}). Kenglik va uzunlik almashib ketmaganini tekshiring`;

export class CreatePlaceDto {
  @ApiProperty({ example: 'Dehqon bozori' })
  @Transform(trim)
  @IsString({ message: 'Nom kiritilishi kerak' })
  @MinLength(2, { message: "Nom kamida 2 ta belgidan iborat bo'lsin" })
  @MaxLength(160, { message: 'Nom 160 belgidan oshmasin' })
  name: string;

  @ApiPropertyOptional({
    example: ['Дехканский рынок', 'Eski bozor'],
    description: "Boshqa nomlar: ruscha, xalq tilidagi, eski nom — qidiruv ularni ham topadi",
  })
  @IsOptional()
  @Transform(cleanNames)
  @IsArray()
  @ArrayMaxSize(20, { message: "Boshqa nomlar 20 tadan oshmasin" })
  @IsString({ each: true })
  @MaxLength(160, { each: true, message: 'Har bir nom 160 belgidan oshmasin' })
  altNames?: string[];

  @ApiProperty({ enum: PLACE_KINDS, example: 'market' })
  @IsIn(PLACE_KINDS, { message: `Joy turi noto'g'ri. Mumkin: ${PLACE_KINDS.join(', ')}` })
  kind: PlaceKind;

  @ApiPropertyOptional({ example: "Navoiy ko'chasi 12", nullable: true })
  @IsOptional()
  @Transform(emptyToNull)
  @ValidateIf((_o, value) => value !== null)
  @IsString()
  @MaxLength(200, { message: "Ko'cha 200 belgidan oshmasin" })
  street?: string | null;

  @ApiProperty({ example: 41.0105, description: 'Kenglik (Angren hududi)' })
  @IsNumber({}, { message: LAT_MESSAGE })
  @Min(ANGREN_BOUNDS.minLat, { message: LAT_MESSAGE })
  @Max(ANGREN_BOUNDS.maxLat, { message: LAT_MESSAGE })
  lat: number;

  @ApiProperty({ example: 70.0795, description: 'Uzunlik (Angren hududi)' })
  @IsNumber({}, { message: LNG_MESSAGE })
  @Min(ANGREN_BOUNDS.minLng, { message: LNG_MESSAGE })
  @Max(ANGREN_BOUNDS.maxLng, { message: LNG_MESSAGE })
  lng: number;

  @ApiPropertyOptional({ default: true, description: "false — qidiruvda ko'rinmaydi" })
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}

// Barcha maydonlar ixtiyoriy — menejer faqat koordinatani yoki holatni o'zgartira oladi.
export class UpdatePlaceDto extends PartialType(CreatePlaceDto) {}

export class ManagePlacesQueryDto extends PaginationDto {
  @ApiPropertyOptional({ description: "Nom, boshqa nom yoki ko'cha bo'yicha qidiruv" })
  @IsOptional()
  @Transform(trim)
  @IsString()
  @MaxLength(80)
  q?: string;

  // Satr, boolean emas: `enableImplicitConversion` "false" ni `true` ga aylantirardi.
  @ApiPropertyOptional({ enum: ['active', 'hidden'], description: "Bo'sh — hammasi" })
  @IsOptional()
  @IsIn(['active', 'hidden'])
  status?: 'active' | 'hidden';
}
