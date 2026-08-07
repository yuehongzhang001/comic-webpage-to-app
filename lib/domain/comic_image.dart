class ComicImage {
  const ComicImage({
    required this.id,
    required this.chapterId,
    required this.imageOrder,
    required this.url,
    this.referer,
    this.headers = const {},
  });

  final String id;
  final String chapterId;
  final int imageOrder;
  final String url;
  final String? referer;
  final Map<String, String> headers;
}
