import { ApiProperty } from '@nestjs/swagger';
import { IsUUID } from 'class-validator';

export class ActiveSafetyCheckQueryDto {
  @ApiProperty({ description: 'Order UUID' })
  @IsUUID()
  orderId: string;
}
