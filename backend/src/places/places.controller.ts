import { Controller, Get, Query } from '@nestjs/common';
import { PlacesService } from './places.service';

@Controller('places')
export class PlacesController {
  constructor(private readonly placesService: PlacesService) {}

  @Get('nearby')
  async getNearbyPlaces(
    @Query('latitude') latitude: string,
    @Query('longitude') longitude: string,
    @Query('radius') radius?: string,
    @Query('sport') sport?: string,
    @Query('keyword') keyword?: string,
  ) {
    const lat = parseFloat(latitude) || 26.892;
    const lng = parseFloat(longitude) || 75.805;
    const rad = radius ? parseFloat(radius) : 5;

    const data = await this.placesService.findNearby({
      latitude: lat,
      longitude: lng,
      radius: rad,
      sport,
      keyword,
    });

    return {
      success: true,
      statusCode: 200,
      data,
      meta: {
        total: data.length,
        latitude: lat,
        longitude: lng,
        radiusKm: rad,
      },
    };
  }

  @Get('search')
  async searchPlaces(
    @Query('latitude') latitude: string,
    @Query('longitude') longitude: string,
    @Query('radius') radius?: string,
    @Query('sport') sport?: string,
    @Query('keyword') keyword?: string,
  ) {
    return this.getNearbyPlaces(latitude, longitude, radius, sport, keyword);
  }
}
