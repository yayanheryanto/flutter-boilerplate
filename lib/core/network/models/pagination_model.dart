/// Metadata pagination standar untuk semua endpoint daftar
/// (`?page=&per_page=`), dikirim di `response.pagination`:
///
/// ```json
/// "pagination": { "page": 1, "per_page": 10, "total": 25, "has_more": true }
/// ```
class PaginationModel {
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;

  const PaginationModel({
    required this.page,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  /// [itemCount] dipakai sebagai cadangan bila `pagination` tidak dikirim.
  factory PaginationModel.fromJson(Object? json, {required int itemCount}) {
    final map = json is Map ? json : const <String, dynamic>{};
    final page = (map['page'] as num?)?.toInt() ?? 1;
    final perPage = (map['per_page'] as num?)?.toInt() ?? itemCount;
    final total = (map['total'] as num?)?.toInt() ?? itemCount;
    return PaginationModel(
      page: page,
      perPage: perPage,
      total: total,
      hasMore: map['has_more'] as bool? ?? page * perPage < total,
    );
  }

  /// Bentuk JSON untuk mock: halaman [page] dari [total] item.
  static Map<String, dynamic> toJsonFor({required int page, required int perPage, required int total}) => {
        'page': page,
        'per_page': perPage,
        'total': total,
        'has_more': page * perPage < total,
      };
}
