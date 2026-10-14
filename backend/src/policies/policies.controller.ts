import {
  Controller,
  Get,
  Post,
  Param,
  Body,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { PoliciesService } from './policies.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RecordAcceptanceDto } from './dto/record-acceptance.dto';

@ApiTags('Policies')
@Controller()
export class PoliciesController {
  constructor(private readonly policiesService: PoliciesService) {}

  @Get('policies')
  @ApiOperation({ summary: 'Get all active published policies' })
  async getAllPolicies() {
    return this.policiesService.getAllPublishedPolicies();
  }

  @Get('policies/:type')
  @ApiOperation({ summary: 'Get published content for a specific policy type' })
  async getPolicyByType(@Param('type') type: string) {
    return this.policiesService.getPolicyByType(type);
  }

  @Get('policies/:type/versions')
  @ApiOperation({ summary: 'Get version history for a policy' })
  async getPolicyVersions(@Param('type') type: string) {
    return this.policiesService.getPolicyVersions(type);
  }

  @Post('policies/acceptance')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Record user acceptance of a policy version' })
  async recordAcceptance(@Req() req: any, @Body() dto: RecordAcceptanceDto) {
    const userId = req.user.id || req.user.sub;
    const ip = req.ip || req.headers['x-forwarded-for'];
    const ua = req.headers['user-agent'];
    return this.policiesService.recordUserAcceptance(
      userId,
      dto.policyVersionId,
      dto.ipAddress || ip,
      dto.userAgent || ua,
    );
  }

  @Get('users/me/policy-acceptances')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get all policy acceptances for currently logged in user' })
  async getMyAcceptances(@Req() req: any) {
    const userId = req.user.id || req.user.sub;
    return this.policiesService.getUserAcceptances(userId);
  }
}
