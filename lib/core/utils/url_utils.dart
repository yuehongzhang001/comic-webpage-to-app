/// Resolves a possibly-relative [value] against [baseUrl] into an absolute
/// URL string. Handles protocol-relative URLs (`//cdn.example.com/x.jpg`).
String resolveUrl({required String baseUrl, required String value}) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return trimmed;

  if (trimmed.startsWith('//')) {
    final base = Uri.parse(baseUrl);
    return '${base.scheme}:$trimmed';
  }

  final base = Uri.parse(baseUrl);
  final resolved = base.resolve(trimmed);
  return resolved.toString();
}

/// Normalizes a URL for use as a stable identity key (e.g. `comic_id +
/// source_url` uniqueness). Strips the fragment, collapses duplicate slashes
/// in the path, and drops a trailing slash — but leaves query parameters
/// untouched since some sites embed signed tokens there.
String normalizeUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return url.trim();

  final collapsedPath = uri.path.replaceAll(RegExp(r'/{2,}'), '/');
  final path = collapsedPath.length > 1 && collapsedPath.endsWith('/')
      ? collapsedPath.substring(0, collapsedPath.length - 1)
      : collapsedPath;

  final normalized = uri.replace(path: path, fragment: '');
  return normalized.toString();
}
