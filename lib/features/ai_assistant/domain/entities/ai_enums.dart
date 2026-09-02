export '../services/voice_assistant_service.dart';

enum AiRole {
  user,
  assistant,
  system,
  tool,
}

enum AiIntentType {
  generalSportsQuestion,
  academySearch,
  venueSearch,
  coachSearch,
  matchSearch,
  tournamentSearch,
  availabilitySearch,
  sportsResearch,
  bookingIntent,
  bookingHelp,
  paymentHelp,
  playerPerformance,
  videoAnalysis,
  productSearch,
  registrationIntent,
  unknownIntent,
}

enum AiSearchResultType {
  academy,
  venue,
  coach,
  match,
  tournament,
  knowledge,
}

enum VoicePermissionState {
  granted,
  denied,
  permanentlyDenied,
  unavailable,
}
