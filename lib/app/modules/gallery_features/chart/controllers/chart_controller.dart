import 'dart:math' show sin, pi;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

class ChartController extends BaseController {
  final RxString activeChart = 'line'.obs;

  void setChart(String type) => activeChart.value = type;

  List<FlSpot> get lineData => List.generate(
        12,
        (i) => FlSpot(i.toDouble(), (sin(i * pi / 6) * 4 + 5)),
      );

  List<BarChartGroupData> get barData {
    const values = [8.0, 14.0, 11.0, 18.0, 22.0, 16.0, 9.0];
    return List.generate(
      7,
      (i) => BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: values[i],
            color: AppColors.primary,
            width: 16,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> get pieData => [
        PieChartSectionData(
          value: 35,
          color: AppColors.primary,
          title: '35%',
          radius: 80,
          titleStyle: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        PieChartSectionData(
          value: 25,
          color: AppColors.secondary,
          title: '25%',
          radius: 80,
          titleStyle: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        PieChartSectionData(
          value: 20,
          color: AppColors.accent,
          title: '20%',
          radius: 80,
          titleStyle: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        PieChartSectionData(
          value: 20,
          color: AppColors.warning,
          title: '20%',
          radius: 80,
          titleStyle: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ];

  static const List<String> pieLabels = [
    'Category A',
    'Category B',
    'Category C',
    'Category D',
  ];

  static const List<Color> pieColors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.accent,
    AppColors.warning,
  ];

  static const List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
}
