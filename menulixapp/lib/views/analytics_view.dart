import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../localizations/app_strings.dart';
import '../models/admin_statistics_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_constants.dart';
import '../view_models/dashboard_viewmodel.dart';
import '../widgets/menulix_card.dart';
import '../widgets/status_banner.dart';

/// Analytics & Statistics screen matching `6. Analytics & Settings.pdf`.
///
/// Displays real restaurant analytics returned by `GET /api/admin/statistics`.
class AnalyticsView extends GetView<DashboardViewModel> {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: Icon(
              Icons.chevron_left_rounded,
              size: 30,
              color: isDark ? AppColors.creamGold : AppColors.primary,
            ),
            onPressed: () => Get.back<void>(),
          ),
          title: Text(
            AppStrings.statsAppBarTitle,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkHeading : AppColors.heading,
            ),
          ),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.refreshStatistics,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppStrings.analyticsEyebrow,
                        style: textTheme.labelSmall?.copyWith(
                          color:
                              isDark ? AppColors.creamGold : AppColors.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.analyticsTitle,
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.darkHeading
                              : AppColors.heading,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.analyticsSubtitle,
                        style: textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppColors.darkMuted : AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Overview header + All-time chip
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.overviewTitle,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppColors.darkHeading
                                  : AppColors.heading,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceElevated
                                  : AppColors.lavenderSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              AppStrings.allTimeChip,
                              style: textTheme.labelMedium?.copyWith(
                                color: isDark
                                    ? AppColors.creamGold
                                    : AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Error banner if API failed
                      Obx(() {
                        final error = controller.errorMessage.value;
                        if (error != null && error.isNotEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: StatusBanner(
                              message: error,
                              isError: true,
                              actionLabel: 'Retry',
                              onAction: controller.refreshStatistics,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }),

                      // Main Link Opens area chart card
                      Obx(() {
                        final stats = controller.statistics.value;
                        return MenulixCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppStrings.linkOpensLabel,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: isDark
                                          ? AppColors.darkMuted
                                          : AppColors.muted,
                                    ),
                                  ),
                                  if (stats.feedbackCount > 0 &&
                                      stats.averageOverallRating != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.darkSuccessSoft
                                            : AppColors.successSoft,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        '${stats.averageOverallRating!.toStringAsFixed(1)} ★',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isDark
                                              ? AppColors.darkSuccess
                                              : AppColors.success,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${stats.linkOpens}',
                                style: textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColors.darkHeading
                                      : AppColors.heading,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 110,
                                width: double.infinity,
                                child: stats.dailyOpens.isEmpty
                                    ? Center(
                                        child: Text(
                                          AppStrings.noAnalyticsYet,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: isDark
                                                ? AppColors.darkMuted
                                                : AppColors.muted,
                                          ),
                                        ),
                                      )
                                    : CustomPaint(
                                        painter: _AreaLineChartPainter(
                                          points: stats.dailyOpens,
                                          lineColor: AppColors.primary,
                                          gridColor: isDark
                                              ? AppColors.darkBorder
                                              : AppColors.border,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 14),

                      // Two side-by-side metric cards
                      Obx(() {
                        final stats = controller.statistics.value;
                        final avg = stats.averageOverallRating;
                        return Row(
                          children: [
                            Expanded(
                              child: MenulixCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.menuViewsLabel,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: isDark
                                            ? AppColors.darkMuted
                                            : AppColors.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${stats.menuOpens}',
                                      style: textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? AppColors.darkHeading
                                            : AppColors.heading,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: MenulixCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      avg != null
                                          ? AppStrings.avgRatingLabel
                                          : AppStrings.feedbackOpensLabel,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: isDark
                                            ? AppColors.darkMuted
                                            : AppColors.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      avg != null
                                          ? '${avg.toStringAsFixed(1)} / 5'
                                          : '${stats.feedbackOpens}',
                                      style: textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? AppColors.darkHeading
                                            : AppColors.heading,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: 14),

                      // Menu Breakdown card (donut + bar chart from real menuCounts)
                      Obx(() {
                        final stats = controller.statistics.value;
                        return MenulixCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.menuBreakdownTitle,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColors.darkHeading
                                      : AppColors.heading,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 78,
                                    height: 78,
                                    child: CustomPaint(
                                      painter: _DonutChartPainter(
                                        activeCount: stats.activeItemsCount,
                                        totalCount: stats.itemsCount,
                                        primaryColor: AppColors.primary,
                                        accentColor: AppColors.accentOrange,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _LegendRow(
                                          color: AppColors.primary,
                                          label: AppStrings.activeItemsLabel,
                                          value: '${stats.activeItemsCount}',
                                        ),
                                        const SizedBox(height: 8),
                                        _LegendRow(
                                          color: AppColors.accentOrange,
                                          label: AppStrings.itemsLabel,
                                          value: '${stats.itemsCount}',
                                        ),
                                        const SizedBox(height: 8),
                                        _LegendRow(
                                          color: AppColors.deepPurple,
                                          label: AppStrings.categoriesLabel,
                                          value: '${stats.categoriesCount}',
                                        ),
                                        const SizedBox(height: 8),
                                        _LegendRow(
                                          color: AppColors.creamGold,
                                          label: AppStrings.sectionsLabel,
                                          value: '${stats.sectionsCount}',
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: _buildBars(stats),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBars(AdminStatisticsModel stats) {
    final values = [
      stats.sectionsCount,
      stats.categoriesCount,
      stats.activeItemsCount,
      stats.itemsCount,
    ];
    final maxValue = math.max(1, values.reduce(math.max));

    return List.generate(values.length, (i) {
      final ratio = (values[i] / maxValue).clamp(0.18, 1.0);
      final color = i == values.length - 1
          ? AppColors.primary
          : AppColors.primary.withValues(alpha: 0.45 + (i * 0.12));
      return Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Container(
          width: 14,
          height: 54 * ratio,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppConstants.spaceSm),
          ),
        ),
      );
    });
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.darkBody : AppColors.body,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.darkHeading : AppColors.heading,
          ),
        ),
      ],
    );
  }
}

class _AreaLineChartPainter extends CustomPainter {
  const _AreaLineChartPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
  });

  final List<DailyOpenPoint> points;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (points.isEmpty) return;

    final maxVal =
        math.max(1, points.map((p) => p.count).reduce(math.max)).toDouble();
    final stepX =
        points.length == 1 ? size.width : size.width / (points.length - 1);

    final path = Path();
    final fillPath = Path();

    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1 ? size.width / 2 : i * stepX;
      final normalized = (points[i].count / maxVal).clamp(0.0, 1.0);
      final y = size.height - (normalized * (size.height - 14)) - 6;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      if (i == points.length - 1) {
        fillPath.lineTo(x, size.height);
        fillPath.close();
        canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = lineColor);
      }
    }

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _AreaLineChartPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.lineColor != lineColor;
}

class _DonutChartPainter extends CustomPainter {
  const _DonutChartPainter({
    required this.activeCount,
    required this.totalCount,
    required this.primaryColor,
    required this.accentColor,
  });

  final int activeCount;
  final int totalCount;
  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 11.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    final basePaint = Paint()
      ..color = accentColor
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, basePaint);

    final ratio = totalCount <= 0
        ? 0.65
        : (activeCount / totalCount).clamp(0.0, 1.0);
    final activePaint = Paint()
      ..color = primaryColor
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * ratio, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.activeCount != activeCount ||
      oldDelegate.totalCount != totalCount;
}
