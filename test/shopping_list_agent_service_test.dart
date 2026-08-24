import 'package:flutter_test/flutter_test.dart';
import 'package:namma_stock/services/ai/shopping_list_agent_service.dart';

void main() {
  group('ShoppingListAgentService', () {
    test('parses English add-item requests', () {
      final service = ShoppingListAgentService();

      final command = service.parseCommand(
        '{"action":"add_list_item","parameters":{"list_type":"regular","item":"milk"}}',
      );

      expect(command, isNotNull);
      expect(command!.action, 'add_list_item');
      expect(command.parameters['list_type'], 'regular');
      expect(command.parameters['item'], 'milk');
    });

    test('parses the add_shopping_item alias request', () {
      final service = ShoppingListAgentService();

      final command = service.parseCommand(
        '{"action":"add_shopping_item","parameters":{"list_type":"regular","item":"milk"}}',
      );

      expect(command, isNotNull);
      expect(command!.action, 'add_shopping_item');
      expect(command.parameters['list_type'], 'regular');
      expect(command.parameters['item'], 'milk');
    });

    test('parses Tamil add-item requests', () {
      final service = ShoppingListAgentService();

      final command = service.parseCommand(
        '{"action":"add_list_item","parameters":{"list_type":"regular","item":"பால்","quantity":5,"unit":"கிலோ"}}',
      );

      expect(command, isNotNull);
      expect(command!.action, 'add_list_item');
      expect(command.parameters['list_type'], 'regular');
      expect(command.parameters['item'], 'பால்');
      expect(command.parameters['quantity'], 5);
      expect(command.parameters['unit'], 'கிலோ');
    });

    test('parses vendor add-item requests', () {
      final service = ShoppingListAgentService();

      final command = service.parseCommand(
        '```json\n{"action":"add_list_item","parameters":{"list_type":"vendor","vendor":"ABC","item":"rice","quantity":5,"unit":"kg"}}\n```',
      );

      expect(command, isNotNull);
      expect(command!.action, 'add_list_item');
      expect(command.parameters['list_type'], 'vendor');
      expect(command.parameters['vendor'], 'ABC');
      expect(command.parameters['quantity'], 5);
    });

    test('preserves an ambiguous list type for the action handler to clarify', () {
      final service = ShoppingListAgentService();

      final command = service.parseCommand(
        '{"action":"add_list_item","parameters":{"list_type":"","item":"rice"}}',
      );

      expect(command, isNotNull);
      expect(command!.parameters['list_type'], isEmpty);
      expect(command.parameters['item'], 'rice');
    });

    test('parses memory save and forget actions', () {
      final service = ShoppingListAgentService();

      final save = service.parseCommand(
        '{"action":"save_memory","parameters":{"key":"preferred_list","value":"regular"}}',
      );
      final forget = service.parseCommand(
        '{"action":"delete_memory","parameters":{"key":"preferred_list"}}',
      );

      expect(save?.action, 'save_memory');
      expect(forget?.action, 'delete_memory');
    });

    test('parses quantity update and category actions', () {
      final service = ShoppingListAgentService();

      final quantity = service.parseCommand(
        '{"action":"update_item_quantity","parameters":{"list_type":"regular","item":"rice","quantity":25,"unit":"kg"}}',
      );
      final category = service.parseCommand(
        '{"action":"create_category","parameters":{"name":"Groceries"}}',
      );

      expect(quantity?.action, 'update_item_quantity');
      expect(quantity?.parameters['quantity'], 25);
      expect(category?.action, 'create_category');
    });

    test('parses chained tool plans', () {
      final service = ShoppingListAgentService();

      final plan = service.parsePlan(
        '{"steps":[{"action":"search_product","parameters":{"item":"rice"}},{"action":"add_list_item","parameters":{"list_type":"regular","item":"rice","quantity":20,"unit":"bags"}}]}',
      );

      expect(plan, isNotNull);
      expect(plan!.commands, hasLength(2));
      expect(plan.commands[0].action, 'search_product');
      expect(plan.commands[1].action, 'add_list_item');
    });
  });
}
