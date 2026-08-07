/// Base type for all comic parsing failures. Site adapters and repositories
/// throw these instead of raw Dio/format exceptions so the UI can show a
/// stable set of user-facing messages (see [userMessage]).
sealed class ComicParseException implements Exception {
  const ComicParseException(this.message);

  final String message;

  /// Text safe to show directly to the user.
  String get userMessage;

  @override
  String toString() => '$runtimeType: $message';
}

class UnsupportedSourceException extends ComicParseException {
  const UnsupportedSourceException([super.message = 'no source matches url']);

  @override
  String get userMessage => '当前网站暂不支持';
}

class InvalidComicUrlException extends ComicParseException {
  const InvalidComicUrlException([super.message = 'invalid comic url']);

  @override
  String get userMessage => '漫画地址无效';
}

class ComicPageRequestException extends ComicParseException {
  const ComicPageRequestException([super.message = 'request failed']);

  @override
  String get userMessage => '无法访问漫画页面';
}

class ComicInfoNotFoundException extends ComicParseException {
  const ComicInfoNotFoundException([super.message = 'comic info not found']);

  @override
  String get userMessage => '没有找到漫画信息';
}

class ChapterListNotFoundException extends ComicParseException {
  const ChapterListNotFoundException([super.message = 'chapter list not found']);

  @override
  String get userMessage => '没有找到章节目录';
}

class ChapterImagesNotFoundException extends ComicParseException {
  const ChapterImagesNotFoundException([super.message = 'chapter images not found']);

  @override
  String get userMessage => '没有找到漫画图片';
}

class DynamicPageTimeoutException extends ComicParseException {
  const DynamicPageTimeoutException([super.message = 'dynamic page parse timeout']);

  @override
  String get userMessage => '动态页面解析超时';
}
