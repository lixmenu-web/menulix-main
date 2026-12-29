/// Analytics response model matching `GET /api/admin/statistics`.
class AdminStatisticsModel {
  const AdminStatisticsModel({
    required this.linkOpens,
    required this.menuOpens,
    required this.feedbackOpens,
    required this.dailyOpens,
    required this.feedbackCount,
    required this.sectionsCount,
    required this.categoriesCount,
    required this.itemsCount,
    required this.activeItemsCount,
    this.avgStaffRating,
    this.avgServiceRating,
    this.avgHygieneRating,
  });

  final int linkOpens;
  final int menuOpens;
  final int feedbackOpens;
  final List<DailyOpenPoint> dailyOpens;
  final int feedbackCount;
  final double? avgStaffRating;
  final double? avgServiceRating;
  final double? avgHygieneRating;
  final int sectionsCount;
  final int categoriesCount;
  final int itemsCount;
  final int activeItemsCount;

  double? get averageOverallRating {
    final ratings = <double>[
      ?avgStaffRating,
      ?avgServiceRating,
      ?avgHygieneRating,
    ];
    if (ratings.isEmpty) return null;
    final sum = ratings.reduce((a, b) => a + b);
    return sum / ratings.length;
  }

  factory AdminStatisticsModel.empty() => const AdminStatisticsModel(
        linkOpens: 0,
        menuOpens: 0,
        feedbackOpens: 0,
        dailyOpens: [],
        feedbackCount: 0,
        sectionsCount: 0,
        categoriesCount: 0,
        itemsCount: 0,
        activeItemsCount: 0,
      );

  factory AdminStatisticsModel.fromJson(Map<String, dynamic> json) {
    final rawDaily = json['dailyOpens'];
    final daily = <DailyOpenPoint>[];
    if (rawDaily is List) {
      for (final entry in rawDaily) {
        if (entry is Map<String, dynamic>) {
          daily.add(DailyOpenPoint.fromJson(entry));
        }
      }
    }

    final feedback = json['feedbackAverages'] as Map<String, dynamic>?;
    final counts = json['menuCounts'] as Map<String, dynamic>?;

    return AdminStatisticsModel(
      linkOpens: _asInt(json['linkOpens']),
      menuOpens: _asInt(json['menuOpens']),
      feedbackOpens: _asInt(json['feedbackOpens']),
      dailyOpens: daily,
      feedbackCount: _asInt(feedback?['count']),
      avgStaffRating: _asNullableDouble(feedback?['staffRating']),
      avgServiceRating: _asNullableDouble(feedback?['serviceRating']),
      avgHygieneRating: _asNullableDouble(feedback?['hygieneRating']),
      sectionsCount: _asInt(counts?['sections']),
      categoriesCount: _asInt(counts?['categories']),
      itemsCount: _asInt(counts?['items']),
      activeItemsCount: _asInt(counts?['activeItems']),
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }

  static double? _asNullableDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return null;
  }
}

/// Daily open entry returned inside `dailyOpens`.
class DailyOpenPoint {
  const DailyOpenPoint({
    required this.day,
    required this.count,
  });

  final String day;
  final int count;

  factory DailyOpenPoint.fromJson(Map<String, dynamic> json) {
    return DailyOpenPoint(
      day: json['day'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}
