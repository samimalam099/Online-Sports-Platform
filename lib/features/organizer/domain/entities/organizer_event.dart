import 'sport_config.dart';

class OrganizerEvent {
  final String id;
  final String organizerId;
  final String name;
  final String description;
  final String bannerUrl;
  final String organizationName;
  final String contactInfo;
  final String sportId;
  final String formatId;
  final String tournamentType;
  final String venue;
  final String city;
  final String state;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime registrationStart;
  final DateTime registrationEnd;
  final double registrationFee;
  final bool isPaid;
  final bool isApprovalRequired;
  final int maxTeams;
  final int minTeams;
  final int playersPerTeam;
  final int maxSquadSize;
  final int substitutes;
  final int maxPlayers;
  final String status;
  final List<String> rules;
  final CustomGameConfig? customGameConfig;
  final DateTime createdAt;

  const OrganizerEvent({
    required this.id,
    required this.organizerId,
    required this.name,
    required this.description,
    required this.bannerUrl,
    required this.organizationName,
    required this.contactInfo,
    required this.sportId,
    required this.formatId,
    required this.tournamentType,
    required this.venue,
    required this.city,
    this.state = '',
    this.country = 'India',
    required this.startDate,
    required this.endDate,
    required this.registrationStart,
    required this.registrationEnd,
    required this.registrationFee,
    required this.isPaid,
    required this.isApprovalRequired,
    required this.maxTeams,
    required this.minTeams,
    required this.playersPerTeam,
    required this.maxSquadSize,
    required this.substitutes,
    required this.maxPlayers,
    required this.status,
    required this.rules,
    this.customGameConfig,
    required this.createdAt,
  });

  OrganizerEvent copyWith({
    String? id,
    String? organizerId,
    String? name,
    String? description,
    String? bannerUrl,
    String? organizationName,
    String? contactInfo,
    String? sportId,
    String? formatId,
    String? tournamentType,
    String? venue,
    String? city,
    String? state,
    String? country,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? registrationStart,
    DateTime? registrationEnd,
    double? registrationFee,
    bool? isPaid,
    bool? isApprovalRequired,
    int? maxTeams,
    int? minTeams,
    int? playersPerTeam,
    int? maxSquadSize,
    int? substitutes,
    int? maxPlayers,
    String? status,
    List<String>? rules,
    CustomGameConfig? customGameConfig,
    DateTime? createdAt,
  }) {
    return OrganizerEvent(
      id: id ?? this.id,
      organizerId: organizerId ?? this.organizerId,
      name: name ?? this.name,
      description: description ?? this.description,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      organizationName: organizationName ?? this.organizationName,
      contactInfo: contactInfo ?? this.contactInfo,
      sportId: sportId ?? this.sportId,
      formatId: formatId ?? this.formatId,
      tournamentType: tournamentType ?? this.tournamentType,
      venue: venue ?? this.venue,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      registrationStart: registrationStart ?? this.registrationStart,
      registrationEnd: registrationEnd ?? this.registrationEnd,
      registrationFee: registrationFee ?? this.registrationFee,
      isPaid: isPaid ?? this.isPaid,
      isApprovalRequired: isApprovalRequired ?? this.isApprovalRequired,
      maxTeams: maxTeams ?? this.maxTeams,
      minTeams: minTeams ?? this.minTeams,
      playersPerTeam: playersPerTeam ?? this.playersPerTeam,
      maxSquadSize: maxSquadSize ?? this.maxSquadSize,
      substitutes: substitutes ?? this.substitutes,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      status: status ?? this.status,
      rules: rules ?? this.rules,
      customGameConfig: customGameConfig ?? this.customGameConfig,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'organizerId': organizerId,
        'name': name,
        'description': description,
        'bannerUrl': bannerUrl,
        'organizationName': organizationName,
        'contactInfo': contactInfo,
        'sportId': sportId,
        'formatId': formatId,
        'tournamentType': tournamentType,
        'venue': venue,
        'city': city,
        'state': state,
        'country': country,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'registrationStart': registrationStart.toIso8601String(),
        'registrationEnd': registrationEnd.toIso8601String(),
        'registrationFee': registrationFee,
        'isPaid': isPaid,
        'isApprovalRequired': isApprovalRequired,
        'maxTeams': maxTeams,
        'minTeams': minTeams,
        'playersPerTeam': playersPerTeam,
        'maxSquadSize': maxSquadSize,
        'substitutes': substitutes,
        'maxPlayers': maxPlayers,
        'status': status,
        'rules': rules,
        'customGameConfig': customGameConfig?.toJson(),
        'createdAt': createdAt.toIso8601String(),
      };
}
