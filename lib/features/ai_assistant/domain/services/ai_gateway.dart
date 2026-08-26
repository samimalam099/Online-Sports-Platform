import '../entities/ai_conversation.dart';
import '../entities/ai_message.dart';

abstract class AiGateway {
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

  Future<AiMessage> processVoiceQuery({
    required String conversationId,
    required String transcribedText,
  });

  Future<List<AiConversation>> getConversations();

  Future<AiConversation?> getConversationById(String conversationId);

  Future<void> clearConversation(String conversationId);
}
