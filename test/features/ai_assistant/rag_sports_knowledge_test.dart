import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/data/repositories/sports_knowledge_repository.dart';

void main() {
  group('RAG Sports Knowledge Repository Tests', () {
    late SportsKnowledgeRepository knowledgeRepo;

    setUp(() {
      knowledgeRepo = SportsKnowledgeRepository();
    });

    test('searchKnowledge retrieves curated sports rules and regulations',
        () async {
      final results = await knowledgeRepo.searchKnowledge(
        query: 'Scoring Rules',
        sport: 'badminton',
      );

      expect(results.isNotEmpty, isTrue);
      expect(results.first.title, contains('BWF 21-point system'));
    });
  });
}
