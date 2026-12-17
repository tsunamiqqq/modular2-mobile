import 'package:flutter_test/flutter_test.dart';
import 'package:task4_tests_suite/models/cart.dart';

void main() {
  group('Cart unit tests', () {
    test('initial cart has count equal to 0 and empty items map', () {
      final cart = Cart();

      expect(cart.count, 0);
      expect(cart.items, isEmpty);
    });

    test('add(id) defaults qty to 1 and increments count', () {
      final cart = Cart();

      cart.add('coffee-01');

      expect(cart.count, 1);
      expect(cart.items['coffee-01'], 1);
    });

    test('add(id, qty) accumulates quantities for same id and sums across items', () {
      final cart = Cart();

      cart.add('coffee-01', 2);
      cart.add('coffee-01', 3);
      cart.add('cup-02', 4);

      expect(cart.items['coffee-01'], 5);
      expect(cart.items['cup-02'], 4);
      expect(cart.count, 9);
    });

    test('remove(id) removes item, updates count, and ignores unknown id', () {
      final cart = Cart();
      cart.add('coffee-01', 3);
      cart.add('cup-02', 2);

      cart.remove('coffee-01');
      expect(cart.count, 2);
      expect(cart.items.containsKey('coffee-01'), isFalse);

      cart.remove('unknown-item');
      expect(cart.count, 2);
      expect(cart.items['cup-02'], 2);
    });

    test('add(id, 0) throws ArgumentError', () {
      final cart = Cart();

      expect(
        () => cart.add('coffee-01', 0),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'name', 'qty')
              .having((e) => e.invalidValue, 'invalidValue', 0),
        ),
      );
    });

    test('add(id, -3) throws ArgumentError without modifying cart state', () {
      final cart = Cart();
      cart.add('coffee-01', 2);

      expect(
        () => cart.add('coffee-01', -3),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'name', 'qty')
              .having((e) => e.invalidValue, 'invalidValue', -3),
        ),
      );

      expect(cart.count, 2);
      expect(cart.items['coffee-01'], 2);
    });
  });
}
