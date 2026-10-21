import { Controller, Get, Post, Param, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { VideoAnalysisService } from './video-analysis.service';
import { OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('Video Biomechanical Analysis')
@Controller('video-analysis')
export class VideoAnalysisController {
  constructor(private readonly videoAnalysisService: VideoAnalysisService) {}

  @UseGuards(OptionalJwtAuthGuard)
  @Get('sessions')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get all video analysis sessions for current user' })
  async getUserSessions(@CurrentUser('id') userId: string) {
    const sessions = await this.videoAnalysisService.getUserSessions(userId || 'current_user');
    return { data: sessions };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Post('sessions')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create new video biomechanical analysis session' })
  async createSession(
    @CurrentUser('id') userId: string,
    @Body()
    dto: {
      sportId: string;
      analysisType: string;
      videoId?: string;
      title?: string;
    },
  ) {
    const session = await this.videoAnalysisService.createSession(
      userId || 'current_user',
      dto,
    );
    return { message: 'Video analysis session created', data: session };
  }

  @Get('sessions/:id')
  @ApiOperation({ summary: 'Get details and metrics report for video analysis session' })
  async getSessionById(@Param('id') id: string) {
    const session = await this.videoAnalysisService.getSessionById(id);
    return { data: session };
  }

  @Post('sessions/:id/analyze')
  @ApiOperation({ summary: 'Trigger AI pose processing and metric generation' })
  async triggerAnalysis(@Param('id') id: string) {
    const session = await this.videoAnalysisService.startAnalysis(id);
    return { message: 'Analysis completed successfully', data: session };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Post('sessions/:id/feedback')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Submit coach assessment and feedback for video analysis' })
  async submitFeedback(
    @Param('id') id: string,
    @CurrentUser('id') coachId: string,
    @Body('feedback') feedback: string,
  ) {
    const session = await this.videoAnalysisService.submitFeedback(
      id,
      coachId || 'coach_reviewer',
      feedback,
    );
    return { message: 'Coach feedback saved successfully', data: session };
  }
}
