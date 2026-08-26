import '../entities/ai_tool.dart';

class AiToolRegistry {
  final Map<String, AiTool> _tools = {};
  static const int maxToolIterations = 3;

  AiToolRegistry() {
    _registerDefaultTools();
  }

  void _registerDefaultTools() {
    final defaultTools = [
      'searchAcademies',
      'searchCoaches',
      'searchVenues',
      'checkVenueAvailability',
      'searchMatches',
      'searchTournaments',
      'searchProducts',
      'getOrders',
      'getBookings',
      'getVideoAnalyses',
      'searchSportsNews',
    ];

    for (final name in defaultTools) {
      registerTool(
        AiTool(
          name: name,
          description: 'Platform tool for $name',
          inputSchema: const {'type': 'object'},
          handler: (args) async => AiToolResult(
            toolCallId: 'tc_${name}_1',
            status: 'success',
            data: {'result': 'Mock data for $name'},
            createdAt: DateTime.now(),
          ),
        ),
      );
    }
  }

  void registerTool(AiTool tool) {
    _tools[tool.name] = tool;
  }

  AiTool? getTool(String name) => _tools[name];

  List<AiTool> getAllTools() => _tools.values.toList();

  Future<AiToolResult> executeToolCall({
    required AiToolCall toolCall,
    required List<String> userPermissions,
    int currentIteration = 1,
  }) async {
    // Tool Loop Protection
    if (currentIteration > maxToolIterations) {
      return AiToolResult(
        toolCallId: toolCall.id,
        status: 'error',
        error: 'Tool call iteration limit ($maxToolIterations) exceeded.',
        createdAt: DateTime.now(),
      );
    }

    final tool = _tools[toolCall.toolName];
    if (tool == null) {
      return AiToolResult(
        toolCallId: toolCall.id,
        status: 'error',
        error: 'Tool "${toolCall.toolName}" is not registered.',
        createdAt: DateTime.now(),
      );
    }

    // Permission Checking
    if (tool.permission != null && !userPermissions.contains(tool.permission)) {
      return AiToolResult(
        toolCallId: toolCall.id,
        status: 'permission_denied',
        error: 'User lacks required permission: "${tool.permission}".',
        createdAt: DateTime.now(),
      );
    }

    try {
      return await tool.handler(toolCall.arguments);
    } catch (e) {
      return AiToolResult(
        toolCallId: toolCall.id,
        status: 'error',
        error: 'Execution failure: ${e.toString()}',
        createdAt: DateTime.now(),
      );
    }
  }
}
