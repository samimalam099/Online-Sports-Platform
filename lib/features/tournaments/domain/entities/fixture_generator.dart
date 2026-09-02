import 'fixture.dart';

class FixtureGenerator {
  static List<Fixture> generateRoundRobin({
    required String competitionId,
    required List<String> participantIds,
    required List<String> participantNames,
    required String venueId,
    required String venueName,
    required DateTime startDate,
  }) {
    final fixtures = <Fixture>[];
    final count = participantIds.length;
    var currentTime = startDate;

    for (var i = 0; i < count; i++) {
      for (var j = i + 1; j < count; j++) {
        fixtures.add(Fixture(
          id: 'fix_${competitionId}_${i}_$j',
          competitionId: competitionId,
          round: 'Round Robin',
          homeParticipantId: participantIds[i],
          homeParticipantName: participantNames[i],
          awayParticipantId: participantIds[j],
          awayParticipantName: participantNames[j],
          scheduledAt: currentTime,
          venueId: venueId,
          venueName: venueName,
          status: FixtureStatus.scheduled,
        ));
        currentTime = currentTime.add(const Duration(hours: 2));
      }
    }
    return fixtures;
  }

  static List<Fixture> generateKnockout({
    required String competitionId,
    required List<String> participantIds,
    required List<String> participantNames,
    required String venueId,
    required String venueName,
    required DateTime startDate,
  }) {
    final fixtures = <Fixture>[];
    final count = participantIds.length;
    var currentTime = startDate;

    for (var i = 0; i < count; i += 2) {
      if (i + 1 < count) {
        fixtures.add(Fixture(
          id: 'fix_ko_${competitionId}_$i',
          competitionId: competitionId,
          round: count <= 4 ? 'Semi Final' : 'Quarter Final',
          homeParticipantId: participantIds[i],
          homeParticipantName: participantNames[i],
          awayParticipantId: participantIds[i + 1],
          awayParticipantName: participantNames[i + 1],
          scheduledAt: currentTime,
          venueId: venueId,
          venueName: venueName,
          status: FixtureStatus.scheduled,
        ));
        currentTime = currentTime.add(const Duration(hours: 3));
      }
    }
    return fixtures;
  }

  static List<Fixture> generateGroupAndKnockout({
    required String competitionId,
    required List<String> participantIds,
    required List<String> participantNames,
    required String venueId,
    required String venueName,
    required DateTime startDate,
  }) {
    final groupFixtures = generateRoundRobin(
      competitionId: competitionId,
      participantIds: participantIds,
      participantNames: participantNames,
      venueId: venueId,
      venueName: venueName,
      startDate: startDate,
    );

    final finalMatch = Fixture(
      id: 'fix_final_$competitionId',
      competitionId: competitionId,
      round: 'Final',
      homeParticipantId: participantIds.first,
      homeParticipantName: '${participantNames.first} (Group A Winner)',
      awayParticipantId: participantIds.last,
      awayParticipantName: '${participantNames.last} (Group B Winner)',
      scheduledAt: startDate.add(const Duration(days: 3)),
      venueId: venueId,
      venueName: venueName,
      status: FixtureStatus.scheduled,
    );

    return [...groupFixtures, finalMatch];
  }
}
