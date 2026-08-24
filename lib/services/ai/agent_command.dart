class AgentCommand {
  const AgentCommand({required this.action, required this.parameters});

  final String action;
  final Map<String, dynamic> parameters;

  factory AgentCommand.fromJson(Map<String, dynamic> json) {
    return AgentCommand(
      action: (json['action'] as String? ?? '').trim(),
      parameters: Map<String, dynamic>.from(json['parameters'] as Map? ?? const {}),
    );
  }
}

class AgentPlan {
  const AgentPlan({required this.commands, this.message});

  final List<AgentCommand> commands;
  final String? message;
}

class AgentToolResult {
  const AgentToolResult({
    required this.success,
    required this.verified,
    required this.message,
    this.retryable = false,
    this.needsMoreInfo = false,
  });

  final bool success;
  final bool verified;
  final String message;
  final bool retryable;
  final bool needsMoreInfo;
}

class AgentExecutionResult {
  const AgentExecutionResult({
    required this.executed,
    required this.needsMoreInfo,
    required this.message,
  });

  final bool executed;
  final bool needsMoreInfo;
  final String message;
}
