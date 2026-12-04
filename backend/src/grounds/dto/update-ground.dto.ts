import { PartialType } from '@nestjs/swagger';
import { CreateGroundDto } from './create-ground.dto';

export class UpdateGroundDto extends PartialType(CreateGroundDto) {}
