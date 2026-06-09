import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_chip.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/chart/controllers/chart_controller.dart';

class ChartView extends GetView<ChartController> {
  const ChartView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Charts',
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  AppChip(
                    label: 'Line',
                    selected: controller.activeChart.value == 'line',
                    onTap: () => controller.setChart('line'),
                  ),
                  const Gap(AppSizes.sm),
                  AppChip(
                    label: 'Bar',
                    selected: controller.activeChart.value == 'bar',
                    onTap: () => controller.setChart('bar'),
                  ),
                  const Gap(AppSizes.sm),
                  AppChip(
                    label: 'Pie',
                    selected: controller.activeChart.value == 'pie',
                    onTap: () => controller.setChart('pie'),
                  ),
                ],
              ),
            ),
          ),
          const Gap(AppSizes.xxl),
          Obx(() {
            switch (controller.activeChart.value) {
              case 'bar':
                return _BarChartWidget(controller: controller);
              case 'pie':
                return _PieChartWidget(controller: controller);
              default:
                return _LineChartWidget(controller: controller);
            }
          }),
          const Gap(AppSizes.xxl),
        ],
      ),
    );
  }
}

class _LineChartWidget extends StatelessWidget {
  final ChartController controller;
  const _LineChartWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 280,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 10,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 2,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.border,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (v, _) => Text(
                  v.toInt().toString(),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) => Text(
                  'M${v.toInt() + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: controller.lineData,
              isCurved: true,
              color: primary,
              barWidth: 3,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: primary.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChartWidget extends StatelessWidget {
  final ChartController controller;
  const _BarChartWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: BarChart(
        BarChartData(
          maxY: 28,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 7,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.border,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) => Padding(
                  padding: const EdgeInsets.only(top: AppSizes.xs),
                  child: Text(
                    ChartController.weekDays[v.toInt()],
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (v, _) => Text(
                  v.toInt().toString(),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          barGroups: controller.barData,
        ),
      ),
    );
  }
}

class _PieChartWidget extends StatelessWidget {
  final ChartController controller;
  const _PieChartWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 280,
          child: PieChart(
            PieChartData(
              sections: controller.pieData,
              centerSpaceRadius: 40,
              sectionsSpace: 3,
            ),
          ),
        ),
        const Gap(AppSizes.xl),
        Wrap(
          spacing: AppSizes.lg,
          runSpacing: AppSizes.sm,
          children: List.generate(
            ChartController.pieLabels.length,
            (i) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: ChartController.pieColors[i],
                    borderRadius: BorderRadius.circular(AppSizes.xs),
                  ),
                ),
                const Gap(AppSizes.xs),
                Text(
                  ChartController.pieLabels[i],
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
