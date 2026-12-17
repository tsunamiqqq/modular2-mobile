import 'package:flutter/material.dart';

import '../models/user.dart';
import '../repositories/users_repository.dart';
import '../theme/app_theme.dart';

enum _ScreenStatus {
  loading,
  error,
  empty,
  data,
}

enum _DemoMenuAction {
  reloadNormal,
  previewError,
  previewEmpty,
  clearCache,
}

class UsersScreen extends StatefulWidget {
  const UsersScreen({
    super.key,
    this.repository,
  });

  final UsersRepository? repository;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  late final UsersRepository _repository;
  late final bool _ownsRepository;

  _ScreenStatus _status = _ScreenStatus.loading;
  List<User> _users = const [];
  bool _fromCache = false;
  DateTime? _cachedAt;
  String? _warningMessage;
  String? _errorMessage;
  bool _simulateOffline = false;
  bool _simulateEmpty = false;
  bool _simulateError = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _ownsRepository = widget.repository == null;
    _repository = widget.repository ?? UsersRepository();
    _loadUsers();
  }

  @override
  void dispose() {
    if (_ownsRepository) {
      _repository.dispose();
    }
    super.dispose();
  }

  Future<void> _loadUsers({bool showLoadingState = true}) async {
    if (showLoadingState) {
      setState(() {
        _status = _ScreenStatus.loading;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isRefreshing = true;
      });
    }

    try {
      final result = await _repository.fetchUsers(
        simulateOffline: _simulateOffline,
        simulateEmpty: _simulateEmpty,
        simulateError: _simulateError,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _users = result.users;
        _fromCache = result.fromCache;
        _cachedAt = result.cachedAt;
        _warningMessage = result.warningMessage;
        _errorMessage = null;
        _isRefreshing = false;
        _status =
            result.users.isEmpty ? _ScreenStatus.empty : _ScreenStatus.data;
      });
    } on UsersApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _users = const [];
        _fromCache = false;
        _warningMessage = null;
        _errorMessage = error.message;
        _isRefreshing = false;
        _status = _ScreenStatus.error;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _users = const [];
        _fromCache = false;
        _warningMessage = null;
        _errorMessage =
            'Сталася непередбачена помилка під час завантаження користувачів.';
        _isRefreshing = false;
        _status = _ScreenStatus.error;
      });
    }
  }

  void _toggleOfflineSimulation() {
    setState(() {
      _simulateOffline = !_simulateOffline;
      _simulateError = false;
      _simulateEmpty = false;
    });
    _loadUsers();
  }

  void _retryAfterError() {
    setState(() {
      _simulateError = false;
      _simulateEmpty = false;
    });
    _loadUsers();
  }

  void _reloadOnline() {
    setState(() {
      _simulateOffline = false;
      _simulateError = false;
      _simulateEmpty = false;
    });
    _loadUsers();
  }

  Future<void> _handleMenuAction(_DemoMenuAction action) async {
    switch (action) {
      case _DemoMenuAction.reloadNormal:
        _reloadOnline();
      case _DemoMenuAction.previewError:
        setState(() {
          _simulateError = true;
          _simulateEmpty = false;
        });
        await _loadUsers();
      case _DemoMenuAction.previewEmpty:
        setState(() {
          _simulateEmpty = true;
          _simulateError = false;
          _simulateOffline = false;
        });
        await _loadUsers();
      case _DemoMenuAction.clearCache:
        await _repository.clearCache();
        if (!mounted) {
          return;
        }
        setState(() {
          if (_fromCache) {
            _cachedAt = null;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Локальний кеш користувачів очищено.'),
          ),
        );
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day.$month.$year $hour:$minute';
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _showUserDetails(User user) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _UserDetailsSheet(user: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.indigo.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.indigo.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.people_alt_rounded,
                size: 18,
                color: AppColors.indigo,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'Користувачі',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: _ModeToggleChip(
              isOffline: _simulateOffline,
              onTap: _toggleOfflineSimulation,
            ),
          ),
          IconButton(
            tooltip: 'Оновити',
            onPressed: _status == _ScreenStatus.loading
                ? null
                : () => _loadUsers(showLoadingState: false),
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.indigo,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
          PopupMenuButton<_DemoMenuAction>(
            tooltip: 'Демонстрація станів',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: _handleMenuAction,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _DemoMenuAction.reloadNormal,
                child: _MenuItemRow(
                  icon: Icons.cloud_done_outlined,
                  color: AppColors.mint,
                  label: 'Завантажити з мережі',
                ),
              ),
              PopupMenuItem(
                value: _DemoMenuAction.previewError,
                child: _MenuItemRow(
                  icon: Icons.error_outline_rounded,
                  color: AppColors.coral,
                  label: 'Показати стан помилки',
                ),
              ),
              PopupMenuItem(
                value: _DemoMenuAction.previewEmpty,
                child: _MenuItemRow(
                  icon: Icons.inbox_outlined,
                  color: AppColors.indigo,
                  label: 'Показати порожній список',
                ),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: _DemoMenuAction.clearCache,
                child: _MenuItemRow(
                  icon: Icons.delete_outline_rounded,
                  color: AppColors.amber,
                  label: 'Очистити кеш',
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.border,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: _buildBody(),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_status) {
      case _ScreenStatus.loading:
        return const _LoadingStateView();
      case _ScreenStatus.error:
        return RefreshIndicator(
          color: AppColors.indigo,
          backgroundColor: AppColors.surfaceElevated,
          onRefresh: () => _loadUsers(showLoadingState: false),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 40).clamp(0, 10000),
                  ),
                  child: Center(
                    child: _ErrorStateCard(
                      message: _errorMessage ??
                          'Не вдалося завантажити список користувачів.',
                      isOfflineMode: _simulateOffline,
                      onRetry: _retryAfterError,
                      onSwitchOnline: _reloadOnline,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      case _ScreenStatus.empty:
        return RefreshIndicator(
          color: AppColors.indigo,
          backgroundColor: AppColors.surfaceElevated,
          onRefresh: () => _loadUsers(showLoadingState: false),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 40).clamp(0, 10000),
                  ),
                  child: Center(
                    child: _EmptyStateCard(
                      onRefresh: _reloadOnline,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      case _ScreenStatus.data:
        return RefreshIndicator(
          color: AppColors.indigo,
          backgroundColor: AppColors.surfaceElevated,
          onRefresh: () => _loadUsers(showLoadingState: false),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              if (_fromCache) ...[
                _OfflineCacheBanner(
                  message: _cachedAt != null
                      ? 'Офлайн-режим: показано кешовані дані від ${_formatDateTime(_cachedAt!)}'
                      : (_warningMessage ??
                          'Офлайн-режим: показано кешовані дані'),
                  onRefresh: _reloadOnline,
                ),
                const SizedBox(height: 14),
              ],
              _DirectorySummaryBar(
                count: _users.length,
                fromCache: _fromCache,
                updatedLabel:
                    _cachedAt != null ? _formatTime(_cachedAt!) : null,
              ),
              const SizedBox(height: 14),
              for (int i = 0; i < _users.length; i++) ...[
                _UserCard(
                  user: _users[i],
                  onTap: () => _showUserDetails(_users[i]),
                ),
                if (i < _users.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        );
    }
  }
}

class _ModeToggleChip extends StatelessWidget {
  const _ModeToggleChip({
    required this.isOffline,
    required this.onTap,
  });

  final bool isOffline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = isOffline ? AppColors.amber : AppColors.mint;
    return Material(
      color: accent.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: accent.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                isOffline ? 'Офлайн' : 'Онлайн',
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItemRow extends StatelessWidget {
  const _MenuItemRow({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
  }
}

class _LoadingStateView extends StatelessWidget {
  const _LoadingStateView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            children: [
              SizedBox(
                width: 34,
                height: 34,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.indigo,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Завантаження користувачів...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Підключення до JSONPlaceholder (ліміт очікування 5 с)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _SkeletonUserCard(),
        const SizedBox(height: 12),
        const _SkeletonUserCard(),
        const SizedBox(height: 12),
        const _SkeletonUserCard(),
      ],
    );
  }
}

class _SkeletonUserCard extends StatelessWidget {
  const _SkeletonUserCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 170,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 11,
                      width: 110,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 11,
            width: 220,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 30,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorStateCard extends StatelessWidget {
  const _ErrorStateCard({
    required this.message,
    required this.isOfflineMode,
    required this.onRetry,
    required this.onSwitchOnline,
  });

  final String message;
  final bool isOfflineMode;
  final VoidCallback onRetry;
  final VoidCallback onSwitchOnline;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.coral.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.coral.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.coral.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 30,
                color: AppColors.coral,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Не вдалося завантажити дані',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 19),
                  label: const Text('Повторити'),
                ),
                if (isOfflineMode)
                  OutlinedButton.icon(
                    onPressed: onSwitchOnline,
                    icon: const Icon(
                      Icons.cloud_done_outlined,
                      size: 18,
                      color: AppColors.mint,
                    ),
                    label: const Text('Увімкнути онлайн'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({
    required this.onRefresh,
  });

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.indigo.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.indigo.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.people_outline_rounded,
                size: 30,
                color: AppColors.indigo,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Список користувачів порожній',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Сервер не повернув жодного користувача. Спробуйте оновити список ще раз.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: const Text('Оновити'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineCacheBanner extends StatelessWidget {
  const _OfflineCacheBanner({
    required this.message,
    required this.onRefresh,
  });

  final String message;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.amber.withValues(alpha: 0.42),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.amber.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              size: 19,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onRefresh,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.amber,
              backgroundColor: AppColors.amber.withValues(alpha: 0.14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Оновити',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectorySummaryBar extends StatelessWidget {
  const _DirectorySummaryBar({
    required this.count,
    required this.fromCache,
    this.updatedLabel,
  });

  final int count;
  final bool fromCache;
  final String? updatedLabel;

  @override
  Widget build(BuildContext context) {
    final badgeColor = fromCache ? AppColors.amber : AppColors.mint;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.groups_rounded,
                size: 18,
                color: AppColors.indigo,
              ),
              const SizedBox(width: 8),
              Text(
                'Усього користувачів: $count',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: badgeColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  fromCache ? 'Із локального кешу' : 'Актуальні з API',
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (updatedLabel != null) ...[
                const SizedBox(width: 10),
                Text(
                  'Оновлено: $updatedLabel',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.onTap,
  });

  final User user;
  final VoidCallback onTap;

  Color _avatarAccent(int id) {
    const palette = [
      AppColors.indigo,
      AppColors.mint,
      Color(0xFF38BDF8),
      Color(0xFFA78BFA),
      AppColors.amber,
    ];
    return palette[id.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final accent = _avatarAccent(user.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.4),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user.initials,
                      style: TextStyle(
                        color: accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (user.username.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.indigo
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '@${user.username}',
                                  style: const TextStyle(
                                    color: AppColors.indigo,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            if (user.companyName.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.business_rounded,
                                    size: 13,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    user.companyName,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  if (user.email.isNotEmpty)
                    _InlineMetaItem(
                      icon: Icons.mail_outline_rounded,
                      text: user.email,
                    ),
                  if (user.phone.isNotEmpty)
                    _InlineMetaItem(
                      icon: Icons.phone_outlined,
                      text: user.phone,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.mint.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.mint,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        user.address.formattedAddress,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineMetaItem extends StatelessWidget {
  const _InlineMetaItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textMuted),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

class _UserDetailsSheet extends StatelessWidget {
  const _UserDetailsSheet({
    required this.user,
  });

  final User user;

  @override
  Widget build(BuildContext context) {
    final address = user.address;
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.indigo.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.indigo.withValues(alpha: 0.45),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        color: AppColors.indigo,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (user.username.isNotEmpty)
                              Text(
                                '@${user.username}',
                                style: const TextStyle(
                                  color: AppColors.indigo,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            if (user.username.isNotEmpty)
                              const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                'ID #${user.id}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _DetailSection(
                title: 'Контактна інформація',
                accent: AppColors.indigo,
                rows: [
                  _DetailRow(
                    icon: Icons.mail_outline_rounded,
                    label: 'Електронна пошта',
                    value: user.email.isNotEmpty ? user.email : 'Не вказано',
                  ),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Телефон',
                    value: user.phone.isNotEmpty ? user.phone : 'Не вказано',
                  ),
                  _DetailRow(
                    icon: Icons.language_rounded,
                    label: 'Вебсайт',
                    value:
                        user.website.isNotEmpty ? user.website : 'Не вказано',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _DetailSection(
                title: 'Компанія',
                accent: AppColors.amber,
                rows: [
                  _DetailRow(
                    icon: Icons.business_rounded,
                    label: 'Назва компанії',
                    value: user.companyName.isNotEmpty
                        ? user.companyName
                        : 'Не вказано',
                  ),
                  if (user.companyCatchPhrase.isNotEmpty)
                    _DetailRow(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Слоган',
                      value: user.companyCatchPhrase,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _DetailSection(
                title: 'Адреса',
                accent: AppColors.mint,
                rows: [
                  _DetailRow(
                    icon: Icons.location_city_rounded,
                    label: 'Місто',
                    value:
                        address.city.isNotEmpty ? address.city : 'Не вказано',
                  ),
                  _DetailRow(
                    icon: Icons.signpost_outlined,
                    label: 'Вулиця',
                    value: address.street.isNotEmpty
                        ? address.street
                        : 'Не вказано',
                  ),
                  _DetailRow(
                    icon: Icons.door_front_door_outlined,
                    label: 'Офіс / квартира',
                    value:
                        address.suite.isNotEmpty ? address.suite : 'Не вказано',
                  ),
                  _DetailRow(
                    icon: Icons.markunread_mailbox_outlined,
                    label: 'Поштовий індекс',
                    value: address.zipcode.isNotEmpty
                        ? address.zipcode
                        : 'Не вказано',
                  ),
                  if (address.geo != null && address.geo!.hasCoordinates)
                    _DetailRow(
                      icon: Icons.my_location_rounded,
                      label: 'Геокоординати',
                      value: address.geo!.formattedCoordinates,
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Закрити'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.accent,
    required this.rows,
  });

  final String title;
  final Color accent;
  final List<_DetailRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1) ...[
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
