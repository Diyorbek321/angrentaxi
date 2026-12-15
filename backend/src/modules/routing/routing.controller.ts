import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  NotFoundException,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiOperation,
  ApiParam,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { ParseUUIDPipe } from '../../common/pipes/parse-uuid.pipe';
import { UserRole } from '../../database/entities/user.entity';
import { Place } from '../../database/entities/place.entity';
import { Coordinate, DrivingRoute, OsrmService } from './osrm.service';
import { RouteQueryDto } from './dto/route-query.dto';
import { PlacesQueryDto } from './dto/places-query.dto';
import { CreatePlaceDto, ManagePlacesQueryDto, UpdatePlaceDto } from './dto/place.dto';
import { ManagedPlacePage, PlacesService } from './places/places.service';
import { PlaceSuggestion } from './places/places.types';

/** Parses `lng,lat;lng,lat` and rejects out-of-range pairs. */
export function parseRouteCoords(raw: string): Coordinate[] {
  return raw.split(';').map((pair) => {
    const [lng, lat] = pair.split(',').map(Number);
    if (lng < -180 || lng > 180 || lat < -90 || lat > 90) {
      throw new BadRequestException(`Coordinate out of range: ${pair}`);
    }
    return [lng, lat] as const;
  });
}

/**
 * Road routes for the apps (route line on the tariff screen, in-app driver
 * navigation). Any signed-in user may ask: a passenger needs it before an
 * order exists, so it cannot be tied to one.
 */
@ApiTags('Routing')
@ApiBearerAuth('JWT-auth')
@UseGuards(JwtAuthGuard)
@Controller('routing')
export class RoutingController {
  constructor(
    private readonly osrmService: OsrmService,
    private readonly placesService: PlacesService,
  ) {}

  // Navigation re-routes on deviation and the tariff screen re-routes when a
  // stop changes, so 30/min per user is generous for a person and still caps
  // a scripted client well below what would hurt the OSRM box.
  @Get('route')
  @Throttle({ long: { limit: 30, ttl: 60000 } })
  @ApiOperation({ summary: 'Driving route with geometry and turn-by-turn steps' })
  @ApiOkResponse({ description: 'OSRM-shaped route: distance, duration, geometry, legs' })
  async route(@Query() query: RouteQueryDto): Promise<DrivingRoute> {
    const route = await this.osrmService.route(parseRouteCoords(query.coords));
    if (!route) {
      // 404, not 502: to the app both mean "draw a straight line", and a
      // point off the road network is the common case, not an outage.
      throw new NotFoundException('No route found');
    }
    return route;
  }

  // Har harf terilganda (debounce bilan) chaqiriladi — 60/min yetarli.
  @Get('places')
  @Throttle({ long: { limit: 60, ttl: 60000 } })
  @ApiOperation({ summary: 'Angren ichidagi joy va ko\'chalar bo\'yicha manzil qidiruvi' })
  @ApiOkResponse({ description: 'Mos joylar: nom, izoh, koordinata' })
  places(@Query() query: PlacesQueryDto): Promise<PlaceSuggestion[]> {
    return this.placesService.search(query.q, {
      lat: query.lat,
      lng: query.lng,
      lang: query.lang,
      limit: query.limit,
    });
  }

  // ─── Admin qo'shadigan joylar (OSM'da yo'qlari) ─────────────────────
  // ⚠️ `places/manage` literal yo'li `places/:id` lardan OLDIN turadi.

  @Get('places/manage')
  @UseGuards(RolesGuard)
  @Roles(UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({ summary: "Admin qo'shgan joylar, yashirilganlari bilan (manager/admin)" })
  @ApiOkResponse({ description: '{ items, total, page, limit }' })
  listManagedPlaces(@Query() query: ManagePlacesQueryDto): Promise<ManagedPlacePage> {
    return this.placesService.findAll(query);
  }

  @Post('places')
  @UseGuards(RolesGuard)
  @Roles(UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({ summary: "Joy qo'shish — manzil qidiruvida chiqadi (manager/admin)" })
  @ApiResponse({ status: 201, description: 'Joy yaratildi' })
  createPlace(@Body() dto: CreatePlaceDto): Promise<Place> {
    return this.placesService.create(dto);
  }

  @Patch('places/:id')
  @UseGuards(RolesGuard)
  @Roles(UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({ summary: "Joyni tahrirlash yoki yashirish (isActive) (manager/admin)" })
  @ApiParam({ name: 'id', description: 'Joy UUID' })
  @ApiResponse({ status: 404, description: 'Joy topilmadi' })
  updatePlace(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdatePlaceDto): Promise<Place> {
    return this.placesService.update(id, dto);
  }

  @Delete('places/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @UseGuards(RolesGuard)
  @Roles(UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({ summary: "Joyni butunlay o'chirish (manager/admin). Yashirish uchun PATCH isActive=false" })
  @ApiParam({ name: 'id', description: 'Joy UUID' })
  @ApiResponse({ status: 404, description: 'Joy topilmadi' })
  async deletePlace(@Param('id', ParseUUIDPipe) id: string): Promise<void> {
    await this.placesService.remove(id);
  }
}
