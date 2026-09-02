import { PartialType } from '@nestjs/swagger';
import { CreateAcademySessionDto } from './academy-session.dto';

export class UpdateAcademySessionDto extends PartialType(CreateAcademySessionDto) {}
