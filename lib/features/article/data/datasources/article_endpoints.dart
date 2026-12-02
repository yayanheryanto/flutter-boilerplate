/// Satu-satunya tempat path endpoint artikel — dipakai Retrofit dan mock.
abstract final class ArticleEndpoints {
  static const String list = '/articles';
  static const String detail = '/articles/{id}';
}
