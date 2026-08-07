class ParsedImage {
  const ParsedImage({
    required this.url,
    required this.order,
    this.referer,
    this.headers = const {},
  });

  final String url;
  final int order;
  final String? referer;
  final Map<String, String> headers;
}
