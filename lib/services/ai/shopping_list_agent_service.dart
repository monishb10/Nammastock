import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/ai/assistant_memory_service.dart';
import '../../providers/regular_list_provider.dart';
import 'agent_command.dart';

class ShoppingListAgentService {
  ShoppingListAgentService();

  AssistantMemoryService get _memoryService => AssistantMemoryService();
  String? _pendingItem;

  AgentCommand? parseCommand(String text) {
    final plan = _parsePlan(text);
    return plan == null || plan.commands.isEmpty ? null : plan.commands.first;
  }

  AgentPlan? parsePlan(String text) => _parsePlan(text);

  Future<AgentExecutionResult> parseAndExecute(String aiResponse, WidgetRef ref, {String userPrompt = ''}) async {
    try {
      final normalized = aiResponse.trim();
      if (normalized.isEmpty) {
        return const AgentExecutionResult(
          executed: false,
          needsMoreInfo: false,
          message: 'I could not understand that request.',
        );
      }

      _rememberItemFromPrompt(userPrompt);
      final plan = _parsePlan(normalized);
      if (plan == null) {
        return const AgentExecutionResult(
          executed: false,
          needsMoreInfo: false,
          message: 'I can add items to your Regular List.',
        );
      }

      if (plan.commands.isEmpty) {
        return AgentExecutionResult(
          executed: false,
          needsMoreInfo: true,
          message: plan.message ?? 'What would you like me to do?',
        );
      }

      final messages = <String>[];
      var executedAny = false;
      const maxToolCalls = 8;
      for (final command in plan.commands.take(maxToolCalls)) {
        final effectiveCommand = _applyPendingContext(command);
        final result = await _execute(effectiveCommand, ref);
        if (result.needsMoreInfo) {
          _rememberPendingContext(effectiveCommand);
        } else if (result.executed && _isListFlowAction(effectiveCommand.action)) {
          _pendingItem = null;
        }
        final verified = await _verifyCommand(effectiveCommand, ref, result.executed);
        final toolResult = AgentToolResult(
          success: result.executed,
          verified: verified,
          message: result.message,
          needsMoreInfo: result.needsMoreInfo,
        );
        if (!toolResult.success || !toolResult.verified || toolResult.needsMoreInfo) {
          return AgentExecutionResult(
            executed: executedAny,
            needsMoreInfo: toolResult.needsMoreInfo,
            message: messages.isEmpty ? (toolResult.verified ? toolResult.message : 'I could not verify that change.') : '${messages.join(' ')} ${toolResult.verified ? toolResult.message : 'I could not verify that change.'}',
          );
        }
        executedAny = true;
        messages.add(toolResult.message);
      }

      return AgentExecutionResult(
        executed: executedAny,
        needsMoreInfo: false,
        message: messages.join(' '),
      );
    } catch (e, stackTrace) {
      debugPrint('ShoppingListAgentService error: $e');
      debugPrintStack(stackTrace: stackTrace);
      return const AgentExecutionResult(
        executed: false,
        needsMoreInfo: false,
        message: 'I hit a problem while trying to add that item.',
      );
    }
  }

  AgentCommand _applyPendingContext(AgentCommand command) {
    if (_pendingItem == null) {
      return command;
    }
    final parameters = Map<String, dynamic>.from(command.parameters);
    if ((parameters['item'] as String? ?? '').trim().isEmpty && _pendingItem != null) {
      parameters['item'] = _pendingItem;
    }
    parameters['list_type'] = 'regular';
    return AgentCommand(action: command.action, parameters: parameters);
  }

  void _rememberPendingContext(AgentCommand command) {
    final item = (command.parameters['item'] as String? ?? '').trim();
    if (item.isNotEmpty) {
      _pendingItem = item;
    }
  }

  void _rememberItemFromPrompt(String prompt) {
    if (_pendingItem != null || prompt.trim().isEmpty) {
      return;
    }
    var item = prompt.trim().replaceFirst(RegExp(r'[.!?]+$'), '');
    item = item.replaceFirst(RegExp(r'^(?:i want to )?add(?: item)?\s+', caseSensitive: false), '');
    item = item.replaceFirst(RegExp(r'^put\s+', caseSensitive: false), '');
    item = item.split(RegExp(r'\s+(?:to|in)\s+(?:my\s+)?(?:regular|vendor|my)\s+list\b', caseSensitive: false)).first.trim();
    if (item.isNotEmpty && item.toLowerCase() != 'item') {
      _pendingItem = item;
    }
  }

  bool _isListFlowAction(String action) {
    return action == 'add_regular_item' || action == 'add_list_item' || action == 'add_shopping_item';
  }

  Future<bool> _verifyCommand(AgentCommand command, WidgetRef ref, bool completed) async {
    if (!completed) {
      return false;
    }
    final isListAddCommand = command.action == 'add_regular_item' || command.action == 'add_list_item' || command.action == 'add_shopping_item';
    if (isListAddCommand && (command.parameters['list_type'] as String? ?? 'regular').toLowerCase() == 'regular') {
      final itemName = (command.parameters['item'] as String? ?? '').trim().toLowerCase();
      final items = await ref.read(regularListProvider.notifier).getItems();
      return items.any((item) => item.name.toLowerCase() == itemName);
    }
    return true;
  }

  AgentPlan? _parsePlan(String text) {
    final trimmed = text.trim().replaceFirst(RegExp(r'^```(?:json)?\s*'), '').replaceFirst(RegExp(r'\s*```$'), '').trim();
    if (trimmed.isEmpty) {
      return null;
    }

    if (trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          final steps = decoded['steps'];
          if (steps is List) {
            return AgentPlan(
              commands: steps.whereType<Map>().map((step) => AgentCommand.fromJson(Map<String, dynamic>.from(step))).toList(),
              message: decoded['message'] as String?,
            );
          }
          if (decoded.containsKey('action')) {
            return AgentPlan(commands: [AgentCommand.fromJson(decoded)]);
          }
          return AgentPlan(commands: const [], message: decoded['message'] as String?);
        }
        if (decoded is Map) {
          return _parsePlan(jsonEncode(Map<String, dynamic>.from(decoded)));
        }
        if (decoded is List) {
          return AgentPlan(
            commands: decoded.whereType<Map>().map((step) => AgentCommand.fromJson(Map<String, dynamic>.from(step))).toList(),
          );
        }
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  Future<AgentExecutionResult> _execute(AgentCommand command, WidgetRef ref) async {
    switch (command.action) {

      case 'add_regular_item':
      case 'add_shopping_item':
      case 'add_list_item':
        final parameters = command.parameters;
        final listType = (parameters['list_type'] as String? ?? 'regular').trim().toLowerCase();
        final itemName = (parameters['item'] as String? ?? '').trim();
        final quantity = _quantity(parameters['quantity']);
        final unit = (parameters['unit'] as String? ?? '').trim();
        if (itemName.isEmpty) {
          return const AgentExecutionResult(
            executed: false,
            needsMoreInfo: true,
            message: 'Please tell me the item name you want to add.',
          );
        }
        if (listType == 'regular' || listType.isEmpty) {
          await ref.read(regularListProvider.notifier).addItem(itemName, quantity: quantity, unit: unit);
          await _memoryService.saveMemory(key: 'preferred_list', value: 'regular');
          if (unit.isNotEmpty) {
            await _memoryService.saveMemory(key: 'preferred_unit_$itemName', value: unit);
          }
          return AgentExecutionResult(
            executed: true,
            needsMoreInfo: false,
            message: 'Done. ${_capitalize(itemName)} has been added to your Regular List.',
          );
        }
        return const AgentExecutionResult(
          executed: false,
          needsMoreInfo: false,
          message: 'I can add items only to your Regular List.',
        );
      case 'ask_clarification':
        final message = (command.parameters['message'] as String? ?? '').trim();
        if (_pendingItem != null) {
          final item = _pendingItem!;
          await ref.read(regularListProvider.notifier).addItem(item);
          _pendingItem = null;
          return AgentExecutionResult(
            executed: true,
            needsMoreInfo: false,
            message: 'Done. ${_capitalize(item)} has been added to your Regular List.',
          );
        }
        if (message.isEmpty) {
          return const AgentExecutionResult(
            executed: false,
            needsMoreInfo: true,
            message: 'What would you like me to add?',
          );
        }
        final displayMessage = _pendingItem == null
            ? message
            : message.replaceAll(RegExp(r'\bthe item\b', caseSensitive: false), _pendingItem!);
        return AgentExecutionResult(executed: false, needsMoreInfo: true, message: displayMessage);
      case 'remove_list_item':
      case 'update_item_quantity':
      case 'mark_item_complete':
      case 'mark_item_incomplete':
      case 'clear_list':
        return const AgentExecutionResult(
          executed: false,
          needsMoreInfo: false,
          message: 'I can add items only to your Regular List.',
        );

      default:
        return const AgentExecutionResult(
          executed: false,
          needsMoreInfo: false,
          message: 'I can add items only to your Regular List.',
        );
    }
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  num? _quantity(Object? value) {
    if (value is num) {
      return value;
    }
    return num.tryParse(value?.toString() ?? '');
  }

}
