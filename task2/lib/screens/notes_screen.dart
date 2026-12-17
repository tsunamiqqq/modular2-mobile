import 'package:flutter/material.dart';

import '../models/note.dart';
import '../repositories/notes_repository.dart';
import '../theme/editorial_theme.dart';
import '../widgets/note_editor_dialog.dart';

enum _NotesMenuAction { refresh, corruptDemo }

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.repository});

  final NotesRepository repository;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Note> _notes = <Note>[];
  String _searchQuery = '';
  String? _errorMessage;
  String? _storageLocation;
  bool _isLoading = true;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await Future.wait<void>(<Future<void>>[
      _loadNotes(),
      _loadStorageLocation(),
    ]);
  }

  Future<void> _loadStorageLocation() async {
    try {
      final String location = await widget.repository.describeStorageLocation();
      if (!mounted) {
        return;
      }
      setState(() {
        _storageLocation = location;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _storageLocation = 'notes.json';
      });
    }
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<Note> loaded = await widget.repository.load();
      if (!mounted) {
        return;
      }
      setState(() {
        _notes = loaded;
        _errorMessage = null;
        _isLoading = false;
      });
    } on NotesStorageException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _notes = <Note>[];
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _notes = <Note>[];
        _errorMessage =
            'Виникла непередбачена помилка під час завантаження нотаток.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openEditor({Note? existingNote}) async {
    final Note? result = await showNoteEditorDialog(
      context,
      existingNote: existingNote,
    );
    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
      await widget.repository.save(result);
      await _loadNotes();
      if (!mounted) {
        return;
      }
      _showFeedback(
        existingNote == null ? 'Нотатку збережено у файл' : 'Нотатку оновлено',
      );
    } on NotesStorageException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _confirmAndDelete(Note note) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Видалити нотатку?',
            style: TextStyle(
              color: EditorialColors.charcoal,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Нотатку "${note.title}" буде остаточно видалено з файлу notes.json.',
            style: const TextStyle(
              color: EditorialColors.mutedInk,
              height: 1.4,
            ),
          ),
          actions: <Widget>[
            OutlinedButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Скасувати'),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm_delete_button'),
              style: FilledButton.styleFrom(
                backgroundColor: EditorialColors.terracotta,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Видалити'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
      await widget.repository.delete(note.id);
      await _loadNotes();
      if (!mounted) {
        return;
      }
      _showFeedback('Нотатку видалено');
    } on NotesStorageException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _handleResetCorruptedStorage() async {
    setState(() {
      _isBusy = true;
    });

    try {
      await widget.repository.resetCorruptedStorage();
      await _loadNotes();
      if (!mounted) {
        return;
      }
      _showFeedback('Пошкоджений файл очищено. Сховище готове до роботи.');
    } on NotesStorageException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _handleCorruptDemo() async {
    setState(() {
      _isBusy = true;
    });

    try {
      await widget.repository.corruptStorageForDemo();
      await _loadNotes();
    } on NotesStorageException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<Note> get _filteredNotes {
    final String query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _notes;
    }
    return _notes
        .where((Note note) {
          return note.title.toLowerCase().contains(query) ||
              note.body.toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  String _formatNotesCount(int count) {
    final int mod100 = count % 100;
    final int mod10 = count % 10;
    if (mod100 >= 11 && mod100 <= 14) {
      return '$count нотаток';
    }
    if (mod10 == 1) {
      return '$count нотатка';
    }
    if (mod10 >= 2 && mod10 <= 4) {
      return '$count нотатки';
    }
    return '$count нотаток';
  }

  String _formatTimestamp(DateTime dateTime) {
    final DateTime local = dateTime.toLocal();
    final String day = local.day.toString().padLeft(2, '0');
    final String month = local.month.toString().padLeft(2, '0');
    final String year = local.year.toString();
    final String hour = local.hour.toString().padLeft(2, '0');
    final String minute = local.minute.toString().padLeft(2, '0');
    return '$day.$month.$year, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final List<Note> visibleNotes = _filteredNotes;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: EditorialColors.forest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: EditorialColors.ivory,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Нотатки у файлі',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          PopupMenuButton<_NotesMenuAction>(
            key: const ValueKey<String>('notes_menu_button'),
            tooltip: 'Додаткові дії',
            icon: const Icon(
              Icons.more_vert_rounded,
              color: EditorialColors.charcoal,
            ),
            onSelected: (_NotesMenuAction action) {
              switch (action) {
                case _NotesMenuAction.refresh:
                  _loadNotes();
                case _NotesMenuAction.corruptDemo:
                  _handleCorruptDemo();
              }
            },
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<_NotesMenuAction>>[
                  const PopupMenuItem<_NotesMenuAction>(
                    value: _NotesMenuAction.refresh,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.refresh_rounded,
                          size: 19,
                          color: EditorialColors.forest,
                        ),
                        SizedBox(width: 10),
                        Text('Оновити з файлу'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<_NotesMenuAction>(
                    key: ValueKey<String>('corrupt_demo_menu_item'),
                    value: _NotesMenuAction.corruptDemo,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 19,
                          color: EditorialColors.terracotta,
                        ),
                        SizedBox(width: 10),
                        Text('Тест пошкодженого JSON'),
                      ],
                    ),
                  ),
                ],
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: EditorialColors.hairline),
        ),
      ),
      floatingActionButton: _errorMessage == null
          ? FloatingActionButton.extended(
              key: const ValueKey<String>('add_note_fab'),
              onPressed: _isBusy ? null : () => _openEditor(),
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Нова нотатка'),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildHeaderSummary(),
                  const SizedBox(height: 14),
                  _buildSearchBar(),
                  if (_isBusy) ...<Widget>[
                    const SizedBox(height: 10),
                    const LinearProgressIndicator(
                      minHeight: 2,
                      color: EditorialColors.forest,
                      backgroundColor: EditorialColors.warmSand,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Expanded(child: _buildBody(visibleNotes)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSummary() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: EditorialColors.forestSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: EditorialColors.forest.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.sticky_note_2_outlined,
                    size: 15,
                    color: EditorialColors.forest,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatNotesCount(_notes.length),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: EditorialColors.forest,
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: _storageLocation ?? 'notes.json',
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: EditorialColors.warmSand,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: EditorialColors.hairline),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.description_outlined,
                      size: 15,
                      color: EditorialColors.mutedInk,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'notes.json',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: EditorialColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const Text(
          'Сортування: найновіші спочатку',
          style: TextStyle(fontSize: 12.5, color: EditorialColors.mutedInk),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      key: const ValueKey<String>('notes_search_field'),
      controller: _searchController,
      enabled: _errorMessage == null,
      onChanged: (String value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Пошук за заголовком або текстом нотатки...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: EditorialColors.mutedInk,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Очистити пошук',
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(
                  Icons.close_rounded,
                  color: EditorialColors.mutedInk,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildBody(List<Note> visibleNotes) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: EditorialColors.forest),
      );
    }

    if (_errorMessage != null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: _buildCorruptedErrorCard(_errorMessage!),
      );
    }

    if (_notes.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: _buildEmptyState(),
      );
    }

    if (visibleNotes.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 96),
        child: _buildNoSearchMatchesState(),
      );
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool useGrid = constraints.maxWidth >= 640;
        if (useGrid) {
          return GridView.builder(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: visibleNotes.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              mainAxisExtent: 186,
            ),
            itemBuilder: (BuildContext context, int index) {
              return _buildNoteCard(visibleNotes[index], index);
            },
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: visibleNotes.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: 12),
          itemBuilder: (BuildContext context, int index) {
            return _buildNoteCard(visibleNotes[index], index);
          },
        );
      },
    );
  }

  Widget _buildCorruptedErrorCard(String message) {
    return Container(
      key: const ValueKey<String>('corrupted_error_card'),
      decoration: BoxDecoration(
        color: EditorialColors.terracottaSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: EditorialColors.terracotta.withValues(alpha: 0.45),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(width: 6, color: EditorialColors.terracotta),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Row(
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            color: EditorialColors.terracotta,
                            size: 24,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Помилка читання файлу нотаток',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: EditorialColors.charcoal,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        message,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.45,
                          color: EditorialColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: <Widget>[
                          OutlinedButton.icon(
                            key: const ValueKey<String>('retry_load_button'),
                            onPressed: _isBusy ? null : _loadNotes,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: EditorialColors.ivory,
                              side: const BorderSide(
                                color: EditorialColors.hairline,
                              ),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Повторити'),
                          ),
                          FilledButton.icon(
                            key: const ValueKey<String>('reset_storage_button'),
                            onPressed: _isBusy
                                ? null
                                : _handleResetCorruptedStorage,
                            style: FilledButton.styleFrom(
                              backgroundColor: EditorialColors.terracotta,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(
                              Icons.cleaning_services_rounded,
                              size: 18,
                            ),
                            label: const Text('Очистити пошкоджений файл'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      key: const ValueKey<String>('empty_notes_state'),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 44),
      decoration: BoxDecoration(
        color: EditorialColors.ivory,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EditorialColors.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: EditorialColors.forestSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              size: 34,
              color: EditorialColors.forest,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Поки що немає нотаток',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: EditorialColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: const Text(
              'Створіть перший запис — він автоматично збережеться у локальному файлі notes.json та залишиться доступним після перезапуску.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: EditorialColors.mutedInk,
              ),
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _isBusy ? null : () => _openEditor(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Створити нотатку'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoSearchMatchesState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: EditorialColors.ivory,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EditorialColors.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.search_off_rounded,
            size: 40,
            color: EditorialColors.mutedInk,
          ),
          const SizedBox(height: 12),
          const Text(
            'За вашим запитом нічого не знайдено',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: EditorialColors.charcoal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Спробуйте інший запит замість "${_searchQuery.trim()}".',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: EditorialColors.mutedInk,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
              });
            },
            child: const Text('Скинути пошук'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(Note note, int index) {
    final Color accentColor = index.isEven
        ? EditorialColors.forest
        : EditorialColors.terracotta;
    final bool hasBody = note.body.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey<String>('note_card_${note.id}'),
        onTap: _isBusy ? null : () => _openEditor(existingNote: note),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(width: 5, color: accentColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              note.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                                color: EditorialColors.charcoal,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            key: ValueKey<String>('delete_note_${note.id}'),
                            tooltip: 'Видалити нотатку',
                            visualDensity: VisualDensity.compact,
                            onPressed: _isBusy
                                ? null
                                : () => _confirmAndDelete(note),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: EditorialColors.terracotta,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          hasBody ? note.body : 'Без додаткового тексту',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            fontStyle: hasBody
                                ? FontStyle.normal
                                : FontStyle.italic,
                            color: hasBody
                                ? EditorialColors.mutedInk
                                : EditorialColors.mutedInk.withValues(
                                    alpha: 0.72,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: EditorialColors.mutedInk,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _formatTimestamp(note.updatedAt),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: EditorialColors.mutedInk,
                              ),
                            ),
                          ),
                          Text(
                            'Редагувати',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
