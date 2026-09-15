import { Injectable, OnModuleInit, Logger } from '@nestjs/common';
import * as fs from 'fs';
import * as path from 'path';

export interface StateLocation {
  name: string;
  type: string;
  districts: string[];
}

export interface IndiaLocationData {
  country: string;
  lastUpdated: string;
  source: string;
  states: StateLocation[];
}

@Injectable()
export class LocationValidationService implements OnModuleInit {
  private readonly logger = new Logger(LocationValidationService.name);
  private locationData: IndiaLocationData | null = null;
  private stateMap = new Map<string, Set<string>>();

  onModuleInit() {
    this.loadLocationData();
  }

  private loadLocationData() {
    try {
      const candidatePaths = [
        path.join(__dirname, '..', 'data', 'india_locations.json'),
        path.join(process.cwd(), 'src', 'common', 'data', 'india_locations.json'),
        path.join(process.cwd(), 'dist', 'common', 'data', 'india_locations.json'),
        path.join(process.cwd(), 'backend', 'src', 'common', 'data', 'india_locations.json'),
      ];

      let targetPath: string | null = null;
      for (const p of candidatePaths) {
        if (fs.existsSync(p)) {
          targetPath = p;
          break;
        }
      }

      if (targetPath) {
        const raw = fs.readFileSync(targetPath, 'utf8');
        this.locationData = JSON.parse(raw);
        this.buildMap();
        this.logger.log(
          `Loaded official India location dataset from ${targetPath}: ${this.locationData?.states.length} states/UTs`,
        );
      } else {
        this.logger.warn(`Location dataset file not found in any candidate path.`);
      }
    } catch (err) {
      this.logger.error(`Failed to load location dataset: ${err.message}`);
    }
  }

  private buildMap() {
    if (!this.locationData) return;
    this.stateMap.clear();

    for (const stateObj of this.locationData.states) {
      const stateKey = stateObj.name.trim().toLowerCase();
      const districtSet = new Set<string>();
      for (const dist of stateObj.districts) {
        districtSet.add(dist.trim().toLowerCase());
      }
      this.stateMap.set(stateKey, districtSet);
    }
  }

  isValidState(stateName: string): boolean {
    if (!stateName) return false;
    return this.stateMap.has(stateName.trim().toLowerCase());
  }

  isValidDistrict(stateName: string, districtName: string): boolean {
    if (!stateName || !districtName) return false;
    const districtSet = this.stateMap.get(stateName.trim().toLowerCase());
    if (!districtSet) return false;
    return districtSet.has(districtName.trim().toLowerCase());
  }

  getStates(): string[] {
    if (!this.locationData) return [];
    return this.locationData.states.map((s) => s.name);
  }

  getDistrictsForState(stateName: string): string[] {
    if (!this.locationData || !stateName) return [];
    const found = this.locationData.states.find(
      (s) => s.name.toLowerCase() === stateName.trim().toLowerCase(),
    );
    return found ? found.districts : [];
  }
}
