import '../entities/ai_enums.dart';
import '../entities/ai_intent.dart';
import '../entities/conversation_context.dart';

class IntentDetectorService {
  AiIntent detectIntent({
    required String query,
    ConversationContext? context,
  }) {
    final lower = query.toLowerCase();
    final entities = <String, dynamic>{};

    // 1. Extract Sport
    final sports = [
      'cricket',
      'football',
      'badminton',
      'tennis',
      'basketball',
      'volleyball',
      'table tennis',
      'kabaddi',
      'hockey',
      'athletics',
    ];
    for (final sport in sports) {
      if (lower.contains(sport)) {
        entities['sport'] = sport;
        break;
      }
    }
    // Fallback to conversation context sport if user relies on pronoun e.g. "which one is cheapest?"
    if (entities['sport'] == null && context?.recentSport != null) {
      entities['sport'] = context!.recentSport;
    }

    // 2. Extract Location
    final locations = [
      'jaipur',
      'mumbai',
      'delhi',
      'bangalore',
      'chennai',
      'pune'
    ];
    for (final loc in locations) {
      if (lower.contains(loc)) {
        entities['location'] = loc;
        break;
      }
    }

    // 3. Extract Price Filter (e.g., "under 500", "under ₹1000", "< 400")
    final priceMatch =
        RegExp(r'(under|below|less than|<=|cheaper than)\s*₹?\s*(\d+)')
            .firstMatch(lower);
    if (priceMatch != null) {
      entities['maxPrice'] = double.tryParse(priceMatch.group(2) ?? '');
    }

    // 4. Extract Experience (e.g. "5+ years", "more than 3 years")
    final expMatch = RegExp(r'(\d+)\+?\s*years?').firstMatch(lower);
    if (expMatch != null) {
      entities['minExperienceYears'] = int.tryParse(expMatch.group(1) ?? '');
    }

    // 5. Extract Indoor/Outdoor
    if (lower.contains('indoor')) {
      entities['isIndoor'] = true;
    } else if (lower.contains('outdoor')) {
      entities['isIndoor'] = false;
    }

    // 6. Detect Intent Type
    AiIntentType intentType = AiIntentType.unknownIntent;

    if (lower.contains('rule') ||
        lower.contains('how to play') ||
        lower.contains('difference between') ||
        lower.contains('explain') ||
        lower.contains('scoring') ||
        lower.contains('what is') ||
        lower.contains('what are')) {
      intentType = AiIntentType.sportsResearch;
    } else if (lower.contains('academy') || lower.contains('academies')) {
      intentType = AiIntentType.academySearch;
    } else if (lower.contains('court') ||
        lower.contains('ground') ||
        lower.contains('venue') ||
        lower.contains('field')) {
      intentType = AiIntentType.venueSearch;
    } else if (lower.contains('coach') ||
        lower.contains('trainer') ||
        lower.contains('coaching')) {
      intentType = AiIntentType.coachSearch;
    } else if (lower.contains('match') ||
        lower.contains('fixture') ||
        lower.contains('game')) {
      intentType = AiIntentType.matchSearch;
    } else if (lower.contains('tournament') ||
        lower.contains('cup') ||
        lower.contains('league') ||
        lower.contains('championship')) {
      intentType = AiIntentType.tournamentSearch;
    } else if (lower.contains('book')) {
      intentType = AiIntentType.bookingIntent;
    } else if (lower.contains('register') || lower.contains('join')) {
      intentType = AiIntentType.registrationIntent;
    } else {
      // Contextual follow-up checks e.g. "which one is cheapest?", "show timings"
      if (context?.recentVenueId != null ||
          lower.contains('cheapest') ||
          lower.contains('nearest')) {
        if (context?.recentAcademyId != null) {
          intentType = AiIntentType.academySearch;
        } else if (context?.recentCoachId != null) {
          intentType = AiIntentType.coachSearch;
        } else {
          intentType = AiIntentType.venueSearch;
        }
      } else {
        intentType = AiIntentType.generalSportsQuestion;
      }
    }

    return AiIntent(
      type: intentType,
      confidence: 0.95,
      extractedEntities: entities,
    );
  }
}
