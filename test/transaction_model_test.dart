import 'package:flutter_test/flutter_test.dart';
import 'package:finance_tracker/models/transaction.dart';

void main() {
  group('TransactionModel', () {
    test('creates with auto-generated id', () {
      final tx = TransactionModel(
        description: 'Test',
        amount: 100.0,
        category: 'Food',
        isIncome: false,
        date: DateTime.now().toString(),
      );
      expect(tx.id, isNotEmpty);
    });

    test('serializes and deserializes correctly', () {
      final tx = TransactionModel(
        id: 'custom-id-123',
        description: 'Groceries',
        amount: 50.75,
        category: 'Food',
        isIncome: false,
        date: '2024-01-15 10:30:00.000',
      );
      final json = tx.toJson();
      final restored = TransactionModel.fromJson(json);
      expect(restored.id, 'custom-id-123');
      expect(restored.description, 'Groceries');
      expect(restored.amount, 50.75);
      expect(restored.category, 'Food');
      expect(restored.isIncome, false);
    });

    test('migrates old data without id', () {
      final oldJson = {
        'description': 'Old transaction',
        'amount': 200.0,
        'category': 'Transport',
        'isIncome': false,
        'date': '2024-01-01 12:00:00.000',
      };
      final migrated = TransactionModel.fromJson(oldJson);
      expect(migrated.id, isNotEmpty);
      expect(migrated.description, 'Old transaction');
      expect(migrated.amount, 200.0);
    });

    test('copyWith preserves unchanged fields', () {
      final tx = TransactionModel(
        id: 'test-id',
        description: 'Test',
        amount: 100.0,
        category: 'Food',
        isIncome: false,
        date: '2024-01-01',
      );
      final copy = tx.copyWith(amount: 200.0);
      expect(copy.id, 'test-id');
      expect(copy.description, 'Test');
      expect(copy.amount, 200.0);
      expect(copy.category, 'Food');
    });

    test('equality uses id', () {
      final tx1 = TransactionModel(
        id: 'same-id',
        description: 'First',
        amount: 100.0,
        category: 'Food',
        isIncome: false,
        date: '2024-01-01',
      );
      final tx2 = TransactionModel(
        id: 'same-id',
        description: 'Second',
        amount: 200.0,
        category: 'Transport',
        isIncome: false,
        date: '2024-01-02',
      );
      expect(tx1 == tx2, true);
      expect(tx1.hashCode == tx2.hashCode, true);
    });
  });
}
