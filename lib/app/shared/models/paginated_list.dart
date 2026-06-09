/// Generic wrapper for paginated list responses (dummyjson shape:
/// `{ "<itemsKey>": [...], "total", "skip", "limit" }`).
class PaginatedList<T> {
  final List<T> items;
  final int total;
  final int skip;
  final int limit;

  const PaginatedList({
    required this.items,
    required this.total,
    required this.skip,
    required this.limit,
  });

  const PaginatedList.empty()
    : items = const <Never>[],
      total = 0,
      skip = 0,
      limit = 0;

  bool get hasMore => skip + items.length < total;
  int get nextSkip => skip + (limit == 0 ? items.length : limit);
  bool get isEmpty => items.isEmpty;

  factory PaginatedList.fromJson(
    Map<String, dynamic> json, {
    required String itemsKey,
    required T Function(Map<String, dynamic> json) fromJson,
  }) {
    final raw = (json[itemsKey] as List?) ?? const [];
    final parsed = raw.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    return PaginatedList<T>(
      items: parsed,
      total: (json['total'] as num?)?.toInt() ?? parsed.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? parsed.length,
    );
  }

  /// Returns a new page whose items are this page's items followed by [next]'s.
  /// Used to accumulate pages during infinite scroll.
  PaginatedList<T> append(PaginatedList<T> next) {
    return PaginatedList<T>(
      items: [...items, ...next.items],
      total: next.total,
      skip: next.skip,
      limit: next.limit,
    );
  }
}
