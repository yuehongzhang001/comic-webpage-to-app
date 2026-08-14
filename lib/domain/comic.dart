class Comic {
  const Comic({
    required this.id,
    required this.title,
    required this.sourceUrl,
    required this.sourceId,
    required this.createdAt,
    required this.updatedAt,
    this.coverUrl,
    this.isArchived = false,
  });

  final String id;
  final String title;
  final String sourceUrl;
  final String sourceId;
  final String? coverUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isArchived;

  Comic copyWith({
    String? title,
    String? coverUrl,
    DateTime? updatedAt,
    bool? isArchived,
  }) {
    return Comic(
      id: id,
      title: title ?? this.title,
      sourceUrl: sourceUrl,
      sourceId: sourceId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      coverUrl: coverUrl ?? this.coverUrl,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
