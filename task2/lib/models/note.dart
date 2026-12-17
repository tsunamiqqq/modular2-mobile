class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'body': body,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    final Object? rawId = json['id'];
    if (rawId is! String || rawId.trim().isEmpty) {
      throw const FormatException('Поле id відсутнє або має некоректний тип.');
    }

    final Object? rawTitle = json['title'];
    if (rawTitle is! String) {
      throw const FormatException(
        'Поле title відсутнє або має некоректний тип.',
      );
    }

    final Object? rawBody = json['body'];
    if (rawBody is! String) {
      throw const FormatException(
        'Поле body відсутнє або має некоректний тип.',
      );
    }

    final Object? rawUpdatedAt = json['updatedAt'];
    if (rawUpdatedAt is! String || rawUpdatedAt.trim().isEmpty) {
      throw const FormatException(
        'Поле updatedAt відсутнє або має некоректний тип.',
      );
    }

    final DateTime? parsedDate = DateTime.tryParse(rawUpdatedAt);
    if (parsedDate == null) {
      throw const FormatException(
        'Поле updatedAt містить некоректний формат дати ISO-8601.',
      );
    }

    return Note(
      id: rawId,
      title: rawTitle,
      body: rawBody,
      updatedAt: parsedDate,
    );
  }

  Note copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Note &&
        other.id == id &&
        other.title == title &&
        other.body == body &&
        other.updatedAt.isAtSameMomentAs(updatedAt);
  }

  @override
  int get hashCode =>
      Object.hash(id, title, body, updatedAt.toUtc().microsecondsSinceEpoch);

  @override
  String toString() {
    return 'Note(id: $id, title: $title, updatedAt: ${updatedAt.toIso8601String()})';
  }
}
