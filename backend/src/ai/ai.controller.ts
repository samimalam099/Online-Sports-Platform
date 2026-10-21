import { Controller, Post, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { AiService } from './ai.service';
import { OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('AI Assistant')
@Controller('ai')
export class AiController {
  constructor(private readonly aiService: AiService) {}

  @UseGuards(OptionalJwtAuthGuard)
  @Post('chat')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Send conversational query to Playxera AI Assistant' })
  async chat(
    @CurrentUser('id') userId: string,
    @Body() dto: { message: string; conversationId?: string; location?: string },
  ) {
    const response = await this.aiService.processChat(
      userId || 'guest',
      dto.message,
      dto.conversationId,
      dto.location,
    );
    return { data: response };
  }
}
