import { Controller, Get, Query, BadRequestException } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiQuery } from '@nestjs/swagger';
import { LocationsService } from './locations.service';

@ApiTags('Locations')
@Controller('locations')
export class LocationsController {
  constructor(private readonly locationsService: LocationsService) {}

  @Get('search')
  @ApiOperation({ summary: 'Search locations by name, city, or query' })
  @ApiQuery({ name: 'q', required: false })
  @ApiQuery({ name: 'latitude', required: false })
  @ApiQuery({ name: 'longitude', required: false })
  async search(
    @Query('q') query?: string,
    @Query('latitude') latitude?: string,
    @Query('longitude') longitude?: string,
  ) {
    const lat = latitude ? parseFloat(latitude) : undefined;
    const lng = longitude ? parseFloat(longitude) : undefined;
    const data = await this.locationsService.searchLocation(
      query || '',
      isNaN(lat!) ? undefined : lat,
      isNaN(lng!) ? undefined : lng,
    );
    return { data, attribution: '© OpenStreetMap contributors' };
  }

  @Get('reverse-geocode')
  @ApiOperation({ summary: 'Reverse geocode latitude and longitude' })
  @ApiQuery({ name: 'latitude', required: true })
  @ApiQuery({ name: 'longitude', required: true })
  async reverseGeocode(
    @Query('latitude') latitude: string,
    @Query('longitude') longitude: string,
  ) {
    const lat = parseFloat(latitude);
    const lng = parseFloat(longitude);
    if (isNaN(lat) || isNaN(lng)) {
      throw new BadRequestException('Valid latitude and longitude required');
    }
    const data = await this.locationsService.reverseGeocode(lat, lng);
    return { data };
  }

  @Get('states')
  @ApiOperation({ summary: 'Get list of all Indian states & union territories' })
  async getStates() {
    const data = await this.locationsService.getStates();
    return { data };
  }

  @Get('districts')
  @ApiOperation({ summary: 'Get districts for a given state' })
  @ApiQuery({ name: 'state', required: true })
  async getDistricts(@Query('state') state: string) {
    if (!state) {
      throw new BadRequestException('State query param is required');
    }
    const data = await this.locationsService.getDistricts(state);
    return { data };
  }

  @Get('route')
  @ApiOperation({ summary: 'Calculate route distance, duration, and polyline between coordinates' })
  @ApiQuery({ name: 'originLat', required: true })
  @ApiQuery({ name: 'originLng', required: true })
  @ApiQuery({ name: 'destLat', required: true })
  @ApiQuery({ name: 'destLng', required: true })
  @ApiQuery({ name: 'mode', required: false, enum: ['driving', 'two_wheeler', 'walking'] })
  getRoute(
    @Query('originLat') originLat: string,
    @Query('originLng') originLng: string,
    @Query('destLat') destLat: string,
    @Query('destLng') destLng: string,
    @Query('mode') mode?: 'driving' | 'two_wheeler' | 'walking',
  ) {
    const oLat = parseFloat(originLat);
    const oLng = parseFloat(originLng);
    const dLat = parseFloat(destLat);
    const dLng = parseFloat(destLng);

    if (isNaN(oLat) || isNaN(oLng) || isNaN(dLat) || isNaN(dLng)) {
      throw new BadRequestException('Valid origin and destination coordinates are required');
    }

    const data = this.locationsService.calculateRoute(oLat, oLng, dLat, dLng, mode || 'driving');
    return { data };
  }
}
