typedef AiToolHandler = Future<AiToolResult> Function(
    Map<String, dynamic> arguments);

class AiTool {
  final String name;
  final String description;
  final Map<String, dynamic> inputSchema;
  final String? permission;
  final AiToolHandler handler;

  const AiTool({
    required this.name,
    required this.description,
    required this.inputSchema,
    this.permission,
    required this.handler,
  });
}

class AiToolCall {
  final String id;
  final String toolName;
  final Map<String, dynamic> arguments;
  final DateTime createdAt;

  const AiToolCall({
    required this.id,
    required this.toolName,
    required this.arguments,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'toolName': toolName,
      'arguments': arguments,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AiToolCall.fromJson(Map<String, dynamic> json) {
    return AiToolCall(
      id: json['id'] as String? ?? '',
      toolName: json['toolName'] as String? ?? '',
      arguments: (json['arguments'] as Map<String, dynamic>?) ?? {},
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}

class AiToolResult {
  final String toolCallId;
  final String status; // success, error, permission_denied
  final dynamic data;
  final String? error;
  final DateTime createdAt;

  const AiToolResult({
    required this.toolCallId,
    required this.status,
    this.data,
    this.error,
    required this.createdAt,
  });

  bool get isSuccess => status == 'success';

  Map<String, dynamic> toJson() {
    return {
      'toolCallId': toolCallId,
      'status': status,
      'data': data,
      'error': error,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
