import { Injectable, ServiceUnavailableException } from '@nestjs/common';

@Injectable()
export class VideoAnalysisService {
  private unavailable(): never {
    throw new ServiceUnavailableException(
      'Video analysis is not configured yet. No analysis result has been generated.',
    );
  }

  async createSession(
    userId: string,
    dto: {
      sportId: string;
      analysisType: string;
      videoId?: string;
      title?: string;
    },
  ) {
    return this.unavailable();
  }

  async getUserSessions(userId: string) {
    return this.unavailable();
  }

  async getSessionById(id: string) {
    return this.unavailable();
  }

  async startAnalysis(id: string) {
    return this.unavailable();
  }

  async submitFeedback(id: string, coachId: string, feedback: string) {
    return this.unavailable();
  }
}
