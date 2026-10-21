import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class AiService {
  constructor(private readonly prisma: PrismaService) {}

  async processChat(
    userId: string,
    message: string,
    conversationId?: string,
    location?: string,
  ) {
    const convId = conversationId || `conv_${Date.now()}`;
    const lower = (message || '').toLowerCase();

    let responseText = '';
    const searchResults: any[] = [];
    const actions: any[] = [];

    if (
      lower.includes('academy') ||
      lower.includes('batch') ||
      lower.includes('training') ||
      lower.includes('admission')
    ) {
      const academies = await this.prisma.academy.findMany({
        where: { isActive: true },
        include: { academySports: { include: { sport: true } } },
        take: 3,
      });

      if (academies.length > 0) {
        responseText = `Here are verified sports academies registered on Playxera with active coaching batches:`;
        for (const acad of academies) {
          const sportName = acad.academySports[0]?.sport?.name || 'Multi-Sport';
          searchResults.push({
            type: 'academy',
            id: acad.id,
            title: acad.academyName,
            subtitle: `${acad.city || 'City Center'} | ${sportName} | ★ ${acad.ratingFloat || '4.8'}`,
            priceText: 'From ₹1,500/mo',
            ratingText: `${acad.ratingFloat || 4.8} ★`,
            rawEntity: { academyId: acad.id },
          });
          actions.push({
            type: 'viewAcademy',
            label: `View ${acad.academyName}`,
            payload: { academyId: acad.id },
          });
        }
      } else {
        responseText = `No sports academies found at this moment in your area. You can check back shortly as partners are constantly onboarded.`;
      }
    } else if (
      lower.includes('ground') ||
      lower.includes('turf') ||
      lower.includes('box cricket') ||
      lower.includes('court') ||
      lower.includes('slot') ||
      lower.includes('book')
    ) {
      const grounds = await this.prisma.ground.findMany({
        where: { isActive: true },
        take: 3,
      });

      if (grounds.length > 0) {
        responseText = `Found top verified sports grounds and turfs ready for online slot booking:`;
        for (const g of grounds) {
          searchResults.push({
            type: 'ground',
            id: g.id,
            title: g.name,
            subtitle: `${g.city || 'Jaipur'} | ₹${g.pricePerHour}/hr | ${g.groundType || 'Turf'}`,
            priceText: `₹${g.pricePerHour}/hr`,
            ratingText: `${g.ratingFloat || 4.9} ★`,
            rawEntity: { groundId: g.id },
          });
          actions.push({
            type: 'viewGround',
            label: `Book Slots at ${g.name}`,
            payload: { groundId: g.id },
          });
        }
      } else {
        responseText = `Looking for venues? Search available turfs near you directly from the Grounds tab.`;
      }
    } else if (
      lower.includes('coach') ||
      lower.includes('trainer') ||
      lower.includes('mentor')
    ) {
      const coaches = await this.prisma.coachProfile.findMany({
        where: { isAvailable: true },
        include: { user: { select: { id: true, name: true } }, sport: true },
        take: 3,
      });

      if (coaches.length > 0) {
        responseText = `Here are certified professional coaches available for 1-on-1 private training and assessments:`;
        for (const c of coaches) {
          searchResults.push({
            type: 'coach',
            id: c.id,
            title: c.user?.name || 'Certified Coach',
            subtitle: `${c.sport?.name || 'Athletics'} | ${c.specialization || 'Head Coach'} | ₹${c.hourlyRate || 500}/session`,
            priceText: `₹${c.hourlyRate || 500}/session`,
            ratingText: `${c.ratingAverage || 4.9} ★`,
            rawEntity: { coachId: c.id },
          });
          actions.push({
            type: 'viewCoach',
            label: `Schedule with ${c.user?.name || 'Coach'}`,
            payload: { coachId: c.id },
          });
        }
      } else {
        responseText = `We have verified NIS and BCCI/AIFF certified coaches across badminton, cricket, and football. Check the Coaches tab for listings.`;
      }
    } else if (
      lower.includes('tournament') ||
      lower.includes('cup') ||
      lower.includes('league') ||
      lower.includes('trophy')
    ) {
      const tournaments = await this.prisma.tournament.findMany({
        where: { status: { in: ['UPCOMING', 'REGISTRATION_OPEN', 'ONGOING'] as any } },
        include: { sport: true },
        take: 3,
        orderBy: { startDate: 'asc' },
      });

      if (tournaments.length > 0) {
        responseText = `Here are upcoming tournaments you can register your squad for right now:`;
        for (const t of tournaments) {
          searchResults.push({
            type: 'tournament',
            id: t.id,
            title: t.name,
            subtitle: `${t.city || 'State'} | Max Teams: ${t.maxTeams} | Entry: ₹${t.entryFee}`,
            priceText: `₹${t.entryFee} Entry`,
            ratingText: `${t.format} Format`,
            rawEntity: { tournamentId: t.id },
          });
          actions.push({
            type: 'viewTournament',
            label: `Register for ${t.name}`,
            payload: { tournamentId: t.id },
          });
        }
      } else {
        responseText = `Tournaments are organized regularly. You can create your own tournament from the Organizer Dashboard or view fixtures in the Tournaments section.`;
      }
    } else {
      responseText = `Hello! I am your Playxera AI Sports Assistant. I can help you find and book turf grounds, join academy training batches, hire certified coaches, or register for competitive tournaments. What sport would you like to explore today?`;
    }

    return {
      id: `msg_ai_${Date.now()}`,
      conversationId: convId,
      role: 'assistant',
      content: responseText,
      searchResults,
      actions,
      timestamp: new Date().toISOString(),
    };
  }
}
