class Comic {
  const Comic({
    required this.id,
    required this.title,
    required this.sourceUrl,
    required this.sourceId,
    required this.createdAt,
    required this.updatedAt,
    this.coverUrl,
    this.lastReadChapterId,
    this.isArchived = false,
  });

  final String id;
  final String title;
  final String sourceUrl;
  final String sourceId;
  final String? coverUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? lastReadChapterId;
  final bool isArchived;

  Comic copyWith({
    String? title,
    String? coverUrl,
    DateTime? updatedAt,
    String? lastReadChapterId,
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
      lastReadChapterId: lastReadChapterId ?? this.lastReadChapterId,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
