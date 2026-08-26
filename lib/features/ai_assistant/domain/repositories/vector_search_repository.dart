import '../entities/sports_knowledge_document.dart';

abstract class VectorSearchRepository {
  Future<List<SportsKnowledgeDocument>> search({
    required String query,
    String? sport,
    int limit = 5,
  });

  Future<void> upsert(SportsKnowledgeDocument document);

  Future<void> delete(String documentId);
}
