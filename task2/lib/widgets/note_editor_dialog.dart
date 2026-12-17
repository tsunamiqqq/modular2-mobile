import 'package:flutter/material.dart';

import '../models/note.dart';
import '../theme/editorial_theme.dart';

Future<Note?> showNoteEditorDialog(
  BuildContext context, {
  Note? existingNote,
}) {
  return showDialog<Note>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return _NoteEditorDialog(existingNote: existingNote);
    },
  );
}

class _NoteEditorDialog extends StatefulWidget {
  const _NoteEditorDialog({this.existingNote});

  final Note? existingNote;

  @override
  State<_NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<_NoteEditorDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  bool get _isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingNote?.title ?? '',
    );
    _bodyController = TextEditingController(
      text: widget.existingNote?.body ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final DateTime now = DateTime.now();
    final String noteId =
        widget.existingNote?.id ?? 'note_${now.microsecondsSinceEpoch}';

    final Note note = Note(
      id: noteId,
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      updatedAt: now,
    );

    Navigator.of(context).pop(note);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.fromLTRB(22, 18, 12, 16),
                decoration: const BoxDecoration(
                  color: EditorialColors.warmSand,
                  border: Border(
                    bottom: BorderSide(color: EditorialColors.hairline),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: EditorialColors.forestSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: EditorialColors.forest.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(
                        _isEditing
                            ? Icons.edit_outlined
                            : Icons.post_add_rounded,
                        color: EditorialColors.forest,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _isEditing ? 'Редагувати нотатку' : 'Нова нотатка',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: EditorialColors.charcoal,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isEditing
                                ? 'Зміни оновлять наявний запис у файлі notes.json'
                                : 'Запис буде збережено у локальному файлі notes.json',
                            style: const TextStyle(
                              fontSize: 12,
                              color: EditorialColors.mutedInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Закрити',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: EditorialColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        TextFormField(
                          key: const ValueKey<String>('note_title_field'),
                          controller: _titleController,
                          autofocus: !_isEditing,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(
                            color: EditorialColors.charcoal,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Заголовок',
                            hintText: 'Наприклад: Лекція',
                          ),
                          validator: (String? value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Введіть заголовок нотатки';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const ValueKey<String>('note_body_field'),
                          controller: _bodyController,
                          minLines: 5,
                          maxLines: 10,
                          keyboardType: TextInputType.multiline,
                          style: const TextStyle(
                            color: EditorialColors.charcoal,
                            fontSize: 15,
                            height: 1.45,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Текст нотатки',
                            hintText: 'Запишіть текст нотатки',
                            alignLabelWithHint: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                decoration: const BoxDecoration(
                  color: EditorialColors.ivory,
                  border: Border(
                    top: BorderSide(color: EditorialColors.hairline),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Скасувати'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      key: const ValueKey<String>('note_save_button'),
                      onPressed: _handleSave,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Зберегти'),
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
