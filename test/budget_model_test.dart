import 'package:flutter_test/flutter_test.dart';
import 'package:finance_tracker/models/budget.dart';

void main() {
  test('Budget creates with auto-generated id', () {
    final budget = Budget(category: 'Food', monthlyLimit: 5000);
    expect(budget.id, isNotEmpty);
  });

  test('Budget serializes and deserializes', () {
    final budget = Budget(
      id: 'test-id',
      category: 'Transport',
      monthlyLimit: 3000,
    );
    final json = budget.toJson();
    final restored = Budget.fromJson(json);
    expect(restored.id, 'test-id');
    expect(restored.category, 'Transport');
    expect(restored.monthlyLimit, 3000);
  });

  test('Budget copyWith preserves unchanged fields', () {
    final budget = Budget(category: 'Food', monthlyLimit: 5000);
    final copy = budget.copyWith(monthlyLimit: 6000);
    expect(copy.category, 'Food');
    expect(copy.monthlyLimit, 6000);
  });

  test('Budget equality uses id', () {
    final b1 = Budget(
      id: 'same-id',
      category: 'Food',
      monthlyLimit: 5000,
    );
    final b2 = Budget(
      id: 'same-id',
      category: 'Transport',
      monthlyLimit: 3000,
    );
    expect(b1 == b2, true);
  });
}
