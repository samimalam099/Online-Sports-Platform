import { Module } from '@nestjs/common';
import { AcademiesService } from './academies.service';
import { AcademyMembershipService } from './academy-membership.service';
import { AcademySessionService } from './academy-session.service';
import { AcademiesController } from './academies.controller';

@Module({
  controllers: [AcademiesController],
  providers: [
    AcademiesService,
    AcademyMembershipService,
    AcademySessionService,
  ],
  exports: [
    AcademiesService,
    AcademyMembershipService,
    AcademySessionService,
  ],
})
export class AcademiesModule {}
