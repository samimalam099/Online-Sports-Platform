import '../../domain/entities/sports_knowledge_item.dart';

class SportsKnowledgeRepository {
  final List<SportsKnowledgeItem> _knowledgeItems = [
    const SportsKnowledgeItem(
      id: 'k_badminton_1',
      title: 'Badminton Scoring Rules (BWF 21-point system)',
      sport: 'badminton',
      category: 'rules',
      summary: 'Matches consist of best of 3 games of 21 points.',
      content:
          'Every rally scores a point. At 20-all, the side which gains a 2-point lead first wins that game. At 29-all, the side scoring the 30th point wins that game.',
    ),
    const SportsKnowledgeItem(
      id: 'k_tennis_1',
      title: 'Tennis Serve Foot Fault Rule',
      sport: 'tennis',
      category: 'rules',
      summary:
          'Rules governing foot positioning during tennis serve execution.',
      content:
          'The server shall not touch with either foot any area other than the area behind the baseline between the imaginary extensions of the center mark and sideline.',
    ),
    const SportsKnowledgeItem(
      id: 'k_cricket_1',
      title: 'T20 Cricket Powerplay Regulations',
      sport: 'cricket',
      category: 'formats',
      summary: 'First 6 overs restriction of fielding placements.',
      content:
          'In the first 6 overs of a T20 innings, a maximum of 2 fielders are allowed outside the 30-yard fielding circle.',
    ),
  ];

  Future<List<SportsKnowledgeItem>> searchKnowledge({
    required String query,
    String? sport,
  }) async {
    final lowerQuery = query.toLowerCase();
    return _knowledgeItems.where((k) {
      final matchesSport =
          sport == null || k.sport.toLowerCase() == sport.toLowerCase();
      final matchesQuery = k.title.toLowerCase().contains(lowerQuery) ||
          k.summary.toLowerCase().contains(lowerQuery) ||
          k.content.toLowerCase().contains(lowerQuery);
      return matchesSport && matchesQuery;
    }).toList();
  }
}
