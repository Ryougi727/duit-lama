// lib/features/dashboard/presentation/widgets/donut_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../../common/ui/glass/glass_card.dart';
import '../../../../common/utils/formatter.dart';

/// DonutChart: expects a Map&lt;String, int&gt; category -> value
/// and a map of categoryName -> CategoryModel (for color/icon)
class DonutChart extends StatelessWidget {
  final Map<String, int> data; // category -> signed value (income positive, expense negative)
  final Map<String, CategoryModel> categoriesMap;
  final double height;

  const DonutChart({
    super.key,
    required this.data,
    required this.categoriesMap,
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.where((e) => e.value != 0).toList();
    if (entries.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(child: Text('No categories', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70))),
      );
    }

    // Convert absolute values for pie size
    final totalAbs = entries.fold<double>(0, (p, e) => p + e.value.abs());
    final sections = <PieChartSectionData>[];

    for (var i = 0; i < entries.length; i++) {
      final e = entries[i];
      final catName = e.key;
      final val = e.value.toDouble();
      final portion = val.abs() / (totalAbs == 0 ? 1 : totalAbs);

      // find color from categoriesMap, fallback to theme
      final cat = categoriesMap[catName];
      final color = cat != null ? Color(cat.colorValue) : (val >= 0 ? Colors.greenAccent : Colors.redAccent);

      sections.add(PieChartSectionData(
        color: color,
        value: val.abs(),
        title: "${(portion * 100).toStringAsFixed(0)}%",
        radius: 48,
        titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
        badgeWidget: _buildBadge(cat, catName),
        badgePositionPercentageOffset: .98,
      ));
    }

    return GlassCard(
      borderColor: Colors.white.withOpacity(0.2),
      borderRadius: 14,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('By Category', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
          const SizedBox(height: 12),
          SizedBox(
            height: height,
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 40,
                      sectionsSpace: 6,
                      startDegreeOffset: -90,
                      borderData: FlBorderData(show: false),
                      pieTouchData: PieTouchData(enabled: true),
                    ),
                    swapAnimationDuration: const Duration(milliseconds: 350),
                    swapAnimationCurve: Curves.easeInOut,
                  ),
                ),

                const SizedBox(width: 12),

                // Legend
                Expanded(
                  flex: 4,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: entries.map((e) {
                        final catName = e.key;
                        final val = e.value;
                        final cat = categoriesMap[catName];
                        final color = cat != null ? Color(cat.colorValue) : (val >= 0 ? Colors.greenAccent : Colors.redAccent);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
                              const SizedBox(width: 8),
                              Expanded(child: Text(catName, style: const TextStyle(color: Colors.white))),
                              const SizedBox(width: 8),
                              Text(Formatter.currency(val.abs()), style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(CategoryModel? cat, String name) {
    if (cat == null) return const SizedBox.shrink();
    return CircleAvatar(
      radius: 10,
      backgroundColor: Color(cat.colorValue),
      child: Icon(IconData(cat.iconCodePoint, fontFamily: 'MaterialIcons'), size: 12, color: Colors.white),
    );
  }
}