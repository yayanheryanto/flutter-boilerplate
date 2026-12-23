/// Satu-satunya tempat path endpoint artikel (relatif ke `AppConfig.baseUrl`)
/// — backend asli, tanpa mock.
abstract final class ArticleEndpoints {
  static const String list = '/articles';

  /// Hanya dipanggil bila isi artikel (`content`) tidak ikut di [list].
  static const String detail = '/articles/{id}';
}
