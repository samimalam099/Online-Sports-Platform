import '../entities/ai_conversation.dart';
import '../entities/ai_message.dart';

abstract class AiAssistantRepository {
  Future<AiMessage> sendMessage({
    required String conversationId,
    required String userText,
    String? userLocation,
  });

  Stream<AiMessage> streamMessage({
    required String conversationId,
    required String userText,
    String? userLocation,
  });

  Future<List<AiConversation>> getConversations();

  Future<AiConversation?> getConversationById(String conversationId);

  Future<void> deleteConversation(String conversationId);

  Future<void> clearConversation(String conversationId);
}
