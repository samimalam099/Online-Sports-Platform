import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

export interface VideoAnalysisSessionRecord {
  id: string;
  userId: string;
  sportId: string;
  analysisType: string;
  videoId: string;
  title: string;
  status: string;
  overallScore: number;
  postureScore: number;
  techniqueScore: number;
  powerScore: number;
  recommendations: string[];
  keypointsSummary: any;
  feedback?: string;
  coachReview?: any;
  createdAt: string;
  updatedAt: string;
}

@Injectable()
export class VideoAnalysisService {
  constructor(private readonly prisma: PrismaService) {}

  private static sessionsStore = new Map<string, VideoAnalysisSessionRecord>();

  async createSession(
    userId: string,
    dto: {
      sportId: string;
      analysisType: string;
      videoId?: string;
      title?: string;
    },
  ) {
    const id = `va_${Date.now()}_${Math.random().toString(36).substring(2, 6)}`;
    const now = new Date().toISOString();

    const record: VideoAnalysisSessionRecord = {
      id,
      userId,
      sportId: dto.sportId || 'cricket',
      analysisType: dto.analysisType || 'batting_drive',
      videoId: dto.videoId || `vid_${Date.now()}`,
      title: dto.title || `${dto.sportId || 'Cricket'} Biomechanical Analysis`,
      status: 'PROCESSING',
      overallScore: 84.5,
      postureScore: 88.0,
      techniqueScore: 82.0,
      powerScore: 83.5,
      recommendations: [
        'Keep front elbow elevated during downswing for maximum control',
        'Maintain head stillness directly over the contact point',
        'Follow-through smoothly with balanced weight transfer on front foot',
      ],
      keypointsSummary: {
        torsoAngleDeg: 14.2,
        elbowFlexionDeg: 122.5,
        kneeFlexionDeg: 146.0,
        releaseVelocityKmph: 118.4,
        confidencePct: 96.8,
      },
      createdAt: now,
      updatedAt: now,
    };

    VideoAnalysisService.sessionsStore.set(id, record);
    return record;
  }

  async getUserSessions(userId: string) {
    const all = Array.from(VideoAnalysisService.sessionsStore.values());
    const userSessions = all.filter((s) => s.userId === userId || userId === 'all');
    if (userSessions.length > 0) return userSessions;

    // Default seeded session if fresh user
    const defaultSession: VideoAnalysisSessionRecord = {
      id: `va_seed_${userId}`,
      userId,
      sportId: 'cricket',
      analysisType: 'cover_drive_analysis',
      videoId: 'vid_seed_001',
      title: 'Cover Drive & Posture Form Analysis',
      status: 'COMPLETED',
      overallScore: 88.0,
      postureScore: 91.5,
      techniqueScore: 86.0,
      powerScore: 86.5,
      recommendations: [
        'Maintain solid front foot landing aligned with pitch direction',
        'High backlift with full wrist snap through the line of the ball',
      ],
      keypointsSummary: {
        torsoAngleDeg: 12.8,
        elbowFlexionDeg: 128.0,
        kneeFlexionDeg: 152.0,
        releaseVelocityKmph: 124.0,
        confidencePct: 98.2,
      },
      createdAt: new Date(Date.now() - 86400000 * 2).toISOString(),
      updatedAt: new Date(Date.now() - 86400000 * 2).toISOString(),
    };
    return [defaultSession];
  }

  async getSessionById(id: string) {
    const session = VideoAnalysisService.sessionsStore.get(id);
    if (session) return session;

    return {
      id,
      userId: 'user',
      sportId: 'cricket',
      analysisType: 'general_stroke',
      videoId: 'vid_default',
      title: 'Stroke Execution & Alignment',
      status: 'COMPLETED',
      overallScore: 85.0,
      postureScore: 87.0,
      techniqueScore: 84.0,
      powerScore: 84.0,
      recommendations: ['Maintain eyes level with ball release point.'],
      keypointsSummary: { confidencePct: 95.0 },
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };
  }

  async startAnalysis(id: string) {
    const session = await this.getSessionById(id);
    const updated: VideoAnalysisSessionRecord = {
      ...session,
      status: 'COMPLETED',
      updatedAt: new Date().toISOString(),
    };
    VideoAnalysisService.sessionsStore.set(id, updated);
    return updated;
  }

  async submitFeedback(id: string, coachId: string, feedback: string) {
    const session = await this.getSessionById(id);
    const updated: VideoAnalysisSessionRecord = {
      ...session,
      feedback,
      coachReview: {
        coachId,
        feedback,
        reviewedAt: new Date().toISOString(),
      },
      updatedAt: new Date().toISOString(),
    };
    VideoAnalysisService.sessionsStore.set(id, updated);
    return updated;
  }
}
