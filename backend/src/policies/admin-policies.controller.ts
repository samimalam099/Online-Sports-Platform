import {
  Controller,
  Get,
  Post,
  Put,
  Param,
  Body,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { PoliciesService } from './policies.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';
import { CreatePolicyVersionDto } from './dto/create-policy-version.dto';
import { PublishPolicyDto } from './dto/publish-policy.dto';

@ApiTags('Admin Policies')
@Controller('admin/policies')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
@ApiBearerAuth()
export class AdminPoliciesController {
  constructor(private readonly policiesService: PoliciesService) {}

  @Get()
  @ApiOperation({ summary: 'Admin list all policy documents and drafts' })
  async getAllPolicies() {
    return this.policiesService.adminGetAllPolicies();
  }

  @Post()
  @ApiOperation({ summary: 'Admin create or draft a new policy version' })
  async createPolicyVersion(@Req() req: any, @Body() dto: CreatePolicyVersionDto) {
    const adminId = req.user.id || req.user.sub;
    return this.policiesService.adminCreateOrUpdatePolicyVersion(dto, adminId);
  }

  @Put(':id')
  @ApiOperation({ summary: 'Admin update policy version' })
  async updatePolicyVersion(
    @Req() req: any,
    @Param('id') id: string,
    @Body() dto: CreatePolicyVersionDto,
  ) {
    const adminId = req.user.id || req.user.sub;
    return this.policiesService.adminCreateOrUpdatePolicyVersion(dto, adminId);
  }

  @Post(':id/publish')
  @ApiOperation({ summary: 'Admin publish a policy version' })
  async publishPolicy(
    @Req() req: any,
    @Param('id') versionId: string,
    @Body() dto: PublishPolicyDto,
  ) {
    const adminId = req.user.id || req.user.sub;
    return this.policiesService.adminPublishPolicyVersion(
      versionId,
      adminId,
      dto.notes,
    );
  }
}
