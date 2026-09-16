import { Controller, Get, Query, BadRequestException } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiQuery } from '@nestjs/swagger';
import { LocationsService } from './locations.service';

@ApiTags('Locations')
@Controller('locations')
export class LocationsController {
  constructor(private readonly locationsService: LocationsService) {}

  @Get('search')
  @ApiOperation({ summary: 'Search locations by name, city, or query' })
  @ApiQuery({ name: 'q', required: true })
  async search(@Query('q') query: string) {
    if (!query) {
      throw new BadRequestException('Search query q is required');
    }
    const data = await this.locationsService.searchLocation(query);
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
}
