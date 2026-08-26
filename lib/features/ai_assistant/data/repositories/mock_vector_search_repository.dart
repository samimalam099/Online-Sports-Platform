import '../../domain/entities/sports_knowledge_document.dart';
import '../../domain/repositories/vector_search_repository.dart';

class MockVectorSearchRepository implements VectorSearchRepository {
  final List<SportsKnowledgeDocument> _documents = [
    SportsKnowledgeDocument(
      id: 'doc_cricket_rules',
      title: 'Cricket Match Rules & Overview',
      sport: 'cricket',
      content:
          'Cricket is played between two teams of 11 players. The batting side tries to score runs, while the bowling and fielding side tries to restrict runs and take 10 wickets. Standard formats include T20 (20 overs per side), One Day Internationals (50 overs per side), and Test matches.',
      source: 'Official Sports Rules Knowledge Base',
      updatedAt: DateTime.now(),
    ),
    SportsKnowledgeDocument(
      id: 'doc_badminton_rules',
      title: 'Badminton Court & Scoring Rules',
      sport: 'badminton',
      content:
          'Badminton is a racquet sport played on a court measuring 13.4m x 6.1m for doubles and 13.4m x 5.18m for singles. Matches are best of 3 games to 21 points. A rally is won when the shuttlecock touches the opponent court floor or goes out of bounds.',
      source: 'Badminton World Federation (BWF) Rules',
      updatedAt: DateTime.now(),
    ),
    SportsKnowledgeDocument(
      id: 'doc_tennis_rules',
      title: 'Tennis Court vs Badminton Court Rules',
      sport: 'tennis',
      content:
          'Tennis courts measure 23.77m x 10.97m (doubles) with a felt tennis ball and net height of 0.914m at center. In contrast, badminton courts are smaller (13.4m long) with a lightweight shuttlecock and a higher net (1.55m at edges). Tennis scoring uses 15, 30, 40, Game, with sets played to 6 games.',
      source: 'International Tennis Federation (ITF) Guide',
      updatedAt: DateTime.now(),
    ),
    SportsKnowledgeDocument(
      id: 'doc_football_rules',
      title: 'Football Laws of the Game',
      sport: 'football',
      content:
          'Football is played between two teams of 11 players on a rectangular pitch. A match consists of two 45-minute halves. Players (except goalies inside penalty box) cannot handle the ball with hands or arms.',
      source: 'FIFA Laws of the Game',
      updatedAt: DateTime.now(),
    ),
    SportsKnowledgeDocument(
      id: 'doc_beginners_sports',
      title: 'Suitable Sports for Beginners',
      sport: 'general',
      content:
          'Badminton, Table Tennis, and Swimming are excellent low-impact sports for beginners to build cardiovascular endurance, hand-eye coordination, and basic agility without heavy contact risks.',
      source: 'Sports Performance & Wellness Guide',
      updatedAt: DateTime.now(),
    ),
  ];

  @override
  Future<List<SportsKnowledgeDocument>> search({
    required String query,
    String? sport,
    int limit = 5,
  }) async {
    final lower = query.toLowerCase();
    final results = _documents.where((doc) {
      if (sport != null &&
          sport != 'general' &&
          doc.sport != sport &&
          doc.sport != 'general') {
        return false;
      }
      return doc.content.toLowerCase().contains(lower) ||
          doc.title.toLowerCase().contains(lower) ||
          doc.sport.toLowerCase().contains(lower);
    }).toList();

    if (results.isEmpty) {
      // Fallback return generic knowledge documents if no exact substring match
      return _documents.take(limit).toList();
    }
    return results.take(limit).toList();
  }

  @override
  Future<void> upsert(SportsKnowledgeDocument document) async {
    final idx = _documents.indexWhere((d) => d.id == document.id);
    if (idx >= 0) {
      _documents[idx] = document;
    } else {
      _documents.add(document);
    }
  }

  @override
  Future<void> delete(String documentId) async {
    _documents.removeWhere((d) => d.id == documentId);
  }
}
