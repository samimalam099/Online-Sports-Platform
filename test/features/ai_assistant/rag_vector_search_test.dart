import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/data/repositories/mock_vector_search_repository.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/sports_knowledge_document.dart';

void main() {
  group('MockVectorSearchRepository RAG Tests', () {
    late MockVectorSearchRepository vectorRepo;

    setUp(() {
      vectorRepo = MockVectorSearchRepository();
    });

    test('search returns matching knowledge documents for cricket', () async {
      final docs = await vectorRepo.search(query: 'cricket');
      expect(docs.isNotEmpty, isTrue);
      expect(docs.first.sport, equals('cricket'));
    });

    test('search returns badminton rules document', () async {
      final docs = await vectorRepo.search(query: 'badminton court');
      expect(docs.isNotEmpty, isTrue);
      expect(docs.any((d) => d.sport == 'badminton' || d.sport == 'tennis'),
          isTrue);
    });

    test('upsert adds a new knowledge document', () async {
      final doc = SportsKnowledgeDocument(
        id: 'doc_kabaddi_101',
        title: 'Kabaddi Raid Rules',
        sport: 'kabaddi',
        content:
            'A raider must continuously chant kabaddi during a 30 second raid.',
        source: 'Pro Kabaddi League Guide',
        updatedAt: DateTime.now(),
      );

      await vectorRepo.upsert(doc);
      final results = await vectorRepo.search(query: 'raider');
      expect(results.any((d) => d.id == 'doc_kabaddi_101'), isTrue);
    });
  });
}
