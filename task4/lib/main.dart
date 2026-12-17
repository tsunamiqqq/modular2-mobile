import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'models/cart.dart';
import 'models/user.dart';
import 'repositories/users_repository.dart';
import 'screens/search_history_screen.dart';
import 'theme/studio_theme.dart';

void main() {
  runApp(const Task4TestsApp());
}

class Task4TestsApp extends StatelessWidget {
  const Task4TestsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Завдання 4 - Тести',
      debugShowCheckedModeBanner: false,
      theme: buildStudioTheme(),
      home: const TestSuiteStudioHome(),
    );
  }
}

class _CatalogProduct {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  const _CatalogProduct({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

const List<_CatalogProduct> _demoCatalog = [
  _CatalogProduct(
    id: 'espresso-beans',
    title: 'Еспресо-зерна',
    subtitle: 'id: espresso-beans',
    icon: Icons.coffee_rounded,
  ),
  _CatalogProduct(
    id: 'ceramic-cup',
    title: 'Керамічна чашка',
    subtitle: 'id: ceramic-cup',
    icon: Icons.local_cafe_rounded,
  ),
  _CatalogProduct(
    id: 'paper-filters',
    title: 'Фільтр-пакети',
    subtitle: 'id: paper-filters',
    icon: Icons.filter_alt_rounded,
  ),
  _CatalogProduct(
    id: 'milk-pitcher',
    title: 'Сталевий пітчер',
    subtitle: 'id: milk-pitcher',
    icon: Icons.kitchen_rounded,
  ),
];

class _TestChecklistGroup {
  final String filePath;
  final String title;
  final List<String> cases;

  const _TestChecklistGroup({
    required this.filePath,
    required this.title,
    required this.cases,
  });
}

const List<_TestChecklistGroup> _testSuiteChecklist = [
  _TestChecklistGroup(
    filePath: 'test/cart_test.dart',
    title: 'Unit-тести для Cart (6 тестів)',
    cases: [
      'Початковий кошик має count == 0',
      'add(id) додає 1 одиницю за замовчуванням',
      'add(id, qty) накопичує кількість і підсумовує позиції',
      'remove(id) видаляє товар і безпечно ігнорує невідомий id',
      'add(id, 0) кидає ArgumentError',
      'add(id, -3) кидає ArgumentError без зміни стану кошика',
    ],
  ),
  _TestChecklistGroup(
    filePath: 'test/search_history_widget_test.dart',
    title: 'Widget-тести для SearchHistoryScreen (4 тести)',
    cases: [
      'Введення запиту та сабміт додає його у список історії',
      'Порожній або пробільний запит ігнорується',
      'Повторний запит піднімається на першу позицію без дубліката',
      'Видалення елемента прибирає його зі списку',
    ],
  ),
  _TestChecklistGroup(
    filePath: 'test/users_repository_test.dart',
    title: 'Репозиторій + MockClient (3 тести)',
    cases: [
      'HTTP 200 парсить List<User> включно з вкладеним Address',
      'HTTP 500 кидає UsersHttpException(statusCode: 500)',
      'HTTP 404 кидає UsersHttpException(statusCode: 404)',
    ],
  ),
];

class TestSuiteStudioHome extends StatefulWidget {
  const TestSuiteStudioHome({super.key});

  @override
  State<TestSuiteStudioHome> createState() => _TestSuiteStudioHomeState();
}

class _TestSuiteStudioHomeState extends State<TestSuiteStudioHome> {
  int _selectedTab = 0;

  final Cart _cart = Cart();
  String _cartBannerTitle = 'Кошик готовий до перевірки';
  String _cartBannerDetail = 'Додайте товари або перевірте валідацію qty <= 0';
  bool _cartBannerIsError = false;

  bool _apiLoading = false;
  String? _apiSourceLabel;
  List<User> _users = const [];
  String? _apiError;

  void _addToCart(String id, [int qty = 1]) {
    try {
      _cart.add(id, qty);
      setState(() {
        _cartBannerTitle = 'Успішно викликано cart.add($id, $qty)';
        _cartBannerDetail = 'Загальна кількість у кошику: ${_cart.count}';
        _cartBannerIsError = false;
      });
    } on ArgumentError catch (error) {
      setState(() {
        _cartBannerTitle = 'Перехоплено ArgumentError для qty = $qty';
        _cartBannerDetail = '$error (count залишився ${_cart.count})';
        _cartBannerIsError = true;
      });
    }
  }

  void _removeFromCart(String id) {
    _cart.remove(id);
    setState(() {
      _cartBannerTitle = 'Викликано cart.remove($id)';
      _cartBannerDetail = 'Загальна кількість у кошику: ${_cart.count}';
      _cartBannerIsError = false;
    });
  }

  void _clearCart() {
    final ids = _cart.items.keys.toList();
    for (final id in ids) {
      _cart.remove(id);
    }
    setState(() {
      _cartBannerTitle = 'Кошик очищено';
      _cartBannerDetail = 'Усі позиції видалено, count == 0';
      _cartBannerIsError = false;
    });
  }

  Future<void> _runLiveUsersFetch() async {
    setState(() {
      _apiLoading = true;
      _apiError = null;
      _apiSourceLabel = 'Live API (jsonplaceholder.typicode.com)';
    });

    final repository = UsersRepository();
    try {
      final fetched = await repository.fetchUsers();
      if (!mounted) return;
      setState(() {
        _users = fetched;
        _apiLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _users = const [];
        _apiError = error.toString();
        _apiLoading = false;
      });
    } finally {
      repository.dispose();
    }
  }

  Future<void> _runMock200Fetch() async {
    setState(() {
      _apiLoading = true;
      _apiError = null;
      _apiSourceLabel = 'MockClient (HTTP 200)';
    });

    final mockClient = MockClient((request) async {
      final payload = jsonEncode([
        {
          'id': 1,
          'name': 'Олена Коваленко',
          'username': 'olena_dev',
          'email': 'olena@example.com',
          'phone': '+380-44-555-0101',
          'website': 'olena.dev',
          'address': {
            'street': 'Хрещатик 14',
            'suite': 'Офіс 302',
            'city': 'Київ',
            'zipcode': '01001',
          },
        },
        {
          'id': 2,
          'name': 'Тарас Мельник',
          'username': 'taras_qa',
          'email': 'taras@example.com',
          'phone': '+380-32-555-0199',
          'website': 'taras-qa.ua',
          'address': {
            'street': 'Площа Ринок 8',
            'suite': 'Кв. 12',
            'city': 'Львів',
            'zipcode': '79008',
          },
        },
      ]);
      return http.Response(
        payload,
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final repository = UsersRepository(client: mockClient);
    try {
      final fetched = await repository.fetchUsers();
      if (!mounted) return;
      setState(() {
        _users = fetched;
        _apiLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _users = const [];
        _apiError = error.toString();
        _apiLoading = false;
      });
    } finally {
      repository.dispose();
    }
  }

  Future<void> _runMock500Fetch() async {
    setState(() {
      _apiLoading = true;
      _apiError = null;
      _apiSourceLabel = 'MockClient (симуляція HTTP 500)';
    });

    final mockClient = MockClient((request) async {
      return http.Response('Internal Server Error', 500);
    });

    final repository = UsersRepository(client: mockClient);
    try {
      final fetched = await repository.fetchUsers();
      if (!mounted) return;
      setState(() {
        _users = fetched;
        _apiLoading = false;
      });
    } on UsersHttpException catch (error) {
      if (!mounted) return;
      setState(() {
        _users = const [];
        _apiError = error.toString();
        _apiLoading = false;
      });
    } finally {
      repository.dispose();
    }
  }

  Widget _buildCartTab() {
    final entries = _cart.items.entries.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2B1B17), Color(0xFF47251A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: StudioColors.primary.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Клас Cart. Unit-тести',
                        style: TextStyle(
                          color: Color(0xFFFFD8C2),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Усього одиниць: ${_cart.count}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Унікальних позицій: ${entries.length}',
                      style: const TextStyle(
                        color: Color(0xFFD6C4BA),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (entries.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: _clearCart,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF7A5648)),
                  ),
                  icon: const Icon(Icons.cleaning_services_rounded, size: 16),
                  label: const Text('Скинути'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _cartBannerIsError
                ? StudioColors.crimsonSoft
                : StudioColors.sageSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _cartBannerIsError
                  ? StudioColors.crimson.withValues(alpha: 0.35)
                  : StudioColors.sage.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _cartBannerIsError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: _cartBannerIsError
                    ? StudioColors.crimson
                    : StudioColors.sage,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _cartBannerTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: _cartBannerIsError
                            ? StudioColors.crimson
                            : StudioColors.sage,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _cartBannerDetail,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: StudioColors.espresso,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Перевірка винятку ArgumentError',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: StudioColors.espresso,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Викликає cart.add з некоректним qty <= 0 у блоці try/catch',
                  style: TextStyle(fontSize: 12.5, color: StudioColors.muted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('test_qty_zero_button'),
                      onPressed: () => _addToCart('espresso-beans', 0),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: StudioColors.crimson,
                        side: const BorderSide(color: StudioColors.crimson),
                      ),
                      icon: const Icon(Icons.bug_report_rounded, size: 18),
                      label: const Text('Тест qty <= 0 (qty = 0)'),
                    ),
                    OutlinedButton.icon(
                      key: const Key('test_qty_negative_button'),
                      onPressed: () => _addToCart('espresso-beans', -3),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: StudioColors.crimson,
                        side: const BorderSide(color: StudioColors.crimson),
                      ),
                      icon: const Icon(Icons.warning_amber_rounded, size: 18),
                      label: const Text('Тест qty = -3'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Демо-каталог товарів',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: StudioColors.espresso,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _demoCatalog.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              color: StudioColors.border,
            ),
            itemBuilder: (context, index) {
              final product = _demoCatalog[index];
              final inCartQty = _cart.items[product.id] ?? 0;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: StudioColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        product.icon,
                        color: StudioColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: StudioColors.espresso,
                            ),
                          ),
                          Text(
                            inCartQty > 0
                                ? '${product.subtitle} у кошику: $inCartQty'
                                : product.subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: StudioColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => _addToCart(product.id, 3),
                      child: const Text('+3'),
                    ),
                    const SizedBox(width: 6),
                    FilledButton(
                      onPressed: () => _addToCart(product.id),
                      child: const Text('+1'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Вміст кошика',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: StudioColors.espresso,
          ),
        ),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Кошик поки порожній. Додайте товар вище.',
                  style: TextStyle(color: StudioColors.muted),
                ),
              ),
            ),
          )
        else
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                color: StudioColors.border,
              ),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return ListTile(
                  title: Text(
                    entry.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: StudioColors.espresso,
                    ),
                  ),
                  subtitle: Text(
                    'Кількість: ${entry.value} шт.',
                    style: const TextStyle(color: StudioColors.muted),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Додати 1',
                        onPressed: () => _addToCart(entry.key),
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          color: StudioColors.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Видалити позицію',
                        onPressed: () => _removeFromCart(entry.key),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: StudioColors.crimson,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildApiAndTestsTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'UsersRepository та MockClient',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: StudioColors.espresso,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Перевірте реальний запит або змоделюйте відповіді HTTP 200 і HTTP 500 без мережі',
                  style: TextStyle(fontSize: 12.5, color: StudioColors.muted),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _apiLoading ? null : _runLiveUsersFetch,
                      icon: const Icon(Icons.cloud_download_rounded, size: 18),
                      label: const Text('Live API 200'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _apiLoading ? null : _runMock200Fetch,
                      icon: const Icon(
                        Icons.verified_outlined,
                        size: 18,
                        color: StudioColors.sage,
                      ),
                      label: const Text('MockClient 200'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _apiLoading ? null : _runMock500Fetch,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: StudioColors.crimson,
                        side: const BorderSide(color: StudioColors.crimson),
                      ),
                      icon: const Icon(Icons.gpp_bad_outlined, size: 18),
                      label: const Text('MockClient 500'),
                    ),
                  ],
                ),
                if (_apiSourceLabel != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Джерело: $_apiSourceLabel',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: StudioColors.muted,
                    ),
                  ),
                ],
                if (_apiLoading) ...[
                  const SizedBox(height: 16),
                  const Center(child: CircularProgressIndicator()),
                ] else if (_apiError != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: StudioColors.crimsonSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: StudioColors.crimson.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Перехоплено помилку запиту',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: StudioColors.crimson,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _apiError!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: StudioColors.espresso,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (_users.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: StudioColors.sageSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Отримано та розпарсено користувачів: ${_users.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        color: StudioColors.sage,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._users.take(5).map(
                        (user) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: StudioColors.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: StudioColors.border),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: StudioColors.primarySoft,
                                foregroundColor: StudioColors.primary,
                                child: Text(
                                  '${user.id}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${user.name} (@${user.username})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: StudioColors.espresso,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user.email,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: StudioColors.muted,
                                      ),
                                    ),
                                    Text(
                                      '${user.address.city}, ${user.address.street}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: StudioColors.espresso,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: StudioColors.sageSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.checklist_rtl_rounded,
                        color: StudioColors.sage,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Чек-лист автотестів',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: StudioColors.espresso,
                            ),
                          ),
                          Text(
                            '13 автоматичних перевірок у 3 файлах',
                            style: TextStyle(
                              fontSize: 12,
                              color: StudioColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: StudioColors.espresso,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const SelectableText(
                    'flutter test',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFFD8C2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ..._testSuiteChecklist.map(
                  (group) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: StudioColors.canvas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: StudioColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: StudioColors.espresso,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            group.filePath,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              color: StudioColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...group.cases.map(
                            (testCase) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(
                                      Icons.check_circle_rounded,
                                      size: 15,
                                      color: StudioColors.sage,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      testCase,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: StudioColors.espresso,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildCartTab(),
      const SearchHistoryScreen(embedded: true),
      _buildApiAndTestsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Завдання 4 - Тести'),
            Text(
              'Unit, Widget та MockClient демонстрація',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: StudioColors.muted,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: StudioColors.primarySoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: StudioColors.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 15,
                    color: StudioColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_cart.count}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: StudioColors.primary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            _selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.shopping_basket_outlined),
            selectedIcon: Icon(Icons.shopping_basket_rounded),
            label: 'Кошик',
          ),
          NavigationDestination(
            icon: Icon(Icons.manage_search_outlined),
            selectedIcon: Icon(Icons.manage_search_rounded),
            label: 'Пошук',
          ),
          NavigationDestination(
            icon: Icon(Icons.science_outlined),
            selectedIcon: Icon(Icons.science_rounded),
            label: 'API і Тести',
          ),
        ],
      ),
    );
  }
}
