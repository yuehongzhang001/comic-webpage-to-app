enum ChapterParseStatus {
  notParsed,
  parsing,
  parsed,
  failed,
  expired;

  static ChapterParseStatus fromName(String name) => values.firstWhere(
        (v) => v.name == name,
        orElse: () => ChapterParseStatus.notParsed,
      );
}
