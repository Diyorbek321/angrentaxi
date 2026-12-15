import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Place } from '../../database/entities/place.entity';
import { OsrmService } from './osrm.service';
import { RoutingController } from './routing.controller';
import { PlacesService } from './places/places.service';

/**
 * Routing lives in its own module so both dispatch (ETA-ranked matching) and
 * trip completion (snap-to-road distance) share one OSRM client and one
 * configured endpoint.
 */
@Module({
  imports: [TypeOrmModule.forFeature([Place])],
  controllers: [RoutingController],
  providers: [OsrmService, PlacesService],
  exports: [OsrmService],
})
export class RoutingModule {}
