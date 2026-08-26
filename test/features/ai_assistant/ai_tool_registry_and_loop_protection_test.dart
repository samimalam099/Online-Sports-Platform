import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/domain/entities/ai_tool.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/ai_tool_registry.dart';

void main() {
  group('AiToolRegistry & Tool Loop Protection Tests', () {
    late AiToolRegistry registry;

    setUp(() {
      registry = AiToolRegistry();
      registry.registerTool(
        AiTool(
          name: 'searchVenues',
          description: 'Search sports venues',
          inputSchema: {'type': 'object'},
          permission: 'users.read',
          handler: (args) async => AiToolResult(
            toolCallId: 'tc_v1',
            status: 'success',
            data: [
              {'id': 'v_1', 'name': 'Demo Arena'}
            ],
            createdAt: DateTime.now(),
          ),
        ),
      );
    });

    test('executeToolCall enforces tool loop maximum iterations (max = 3)',
        () async {
      final toolCall = AiToolCall(
        id: 'tc_loop',
        toolName: 'searchVenues',
        arguments: const {},
        createdAt: DateTime.now(),
      );

      final result = await registry.executeToolCall(
        toolCall: toolCall,
        userPermissions: ['users.read'],
        currentIteration: 4, // Exceeds limit
      );

      expect(result.status, equals('error'));
      expect(result.error, contains('iteration limit'));
    });

    test('executeToolCall checks tool permissions', () async {
      final toolCall = AiToolCall(
        id: 'tc_perm',
        toolName: 'searchVenues',
        arguments: const {},
        createdAt: DateTime.now(),
      );

      final result = await registry.executeToolCall(
        toolCall: toolCall,
        userPermissions: [], // Missing 'users.read'
      );

      expect(result.status, equals('permission_denied'));
      expect(result.error, contains('lacks required permission'));
    });
  });
}
