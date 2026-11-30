/// Gauges and charts. Charts stay left-to-right in Urdu so axes read naturally.
library;

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../core/units.dart';
import '../models/models.dart';
import 'common.dart';

/// Half-circle gauge; the faint arc shows the ± one standard deviation range.
class Gauge extends StatelessWidget {
  const Gauge({
    super.key,
    required this.value,
    required this.std,
    required this.min,
    required this.max,
    required this.label,
    required this.unit,
    required this.color,
    this.digits = 1,
  });

  final double value, std, min, max;
  final String label, unit;
  final Color color;
  final int digits;

  @override
  Widget build(BuildContext context) {
    final shown = '${value.toStringAsFixed(digits)}$unit';
    return Semantics(
      label: '$label $shown, ${context.l10n.uncertainty(std.toStringAsFixed(digits + 1))}',
      excludeSemantics: true,
      child: Column(
        children: [
          Text(label, style: context.text.titleSmall),
          SizedBox(
            width: 180,
            height: 100,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _GaugePainter(
                      fraction: _fraction(value),
                      low: _fraction(value - std),
                      high: _fraction(value + std),
                      color: color,
                      track: context.colors.surfaceContainerHighest,
                    ),
                  ),
                ),
                Text(shown, textDirection: TextDirection.ltr, style: context.text.headlineSmall),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(context.l10n.uncertainty(std.toStringAsFixed(digits + 1)), style: context.text.bodySmall),
        ],
      ),
    );
  }

  double _fraction(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0);
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.fraction,
    required this.low,
    required this.high,
    required this.color,
    required this.track,
  });

  final double fraction, low, high;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width / 2, size.height) - 10;
    final rect = Rect.fromCircle(center: Offset(size.width / 2, size.height - 6), radius: radius);
    Paint stroke(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    canvas.drawArc(rect, math.pi, math.pi, false, stroke(track, 14));
    canvas.drawArc(
      rect,
      math.pi + math.pi * low,
      math.pi * (high - low),
      false,
      stroke(color.withValues(alpha: 0.35), 22),
    );
    canvas.drawArc(rect, math.pi, math.pi * fraction, false, stroke(color, 12));
    final angle = math.pi + math.pi * fraction;
    final tip = rect.center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas.drawCircle(tip, 7, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fraction != fraction || old.low != low || old.high != high || old.color != color;
}

/// Horizontal bar from 0 to [max] with a marker at [at].
class SuitabilityBar extends StatelessWidget {
  const SuitabilityBar({super.key, required this.index, required this.color});

  final double index;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // The index usually lies between 0.7 and 1.3; stretch that range over the bar.
    final fraction = ((index - 0.7) / 0.6).clamp(0.02, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: fraction,
        minHeight: 12,
        color: color,
        backgroundColor: context.colors.surfaceContainerHighest,
      ),
    );
  }
}

/// Low-to-high bar per crop with the expected value marked.
class YieldRangeChart extends StatelessWidget {
  const YieldRangeChart({super.key, required this.bands, required this.labels, required this.colors});

  final List<Band> bands; // already converted to the display unit
  final List<String> labels;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final top = bands.map((b) => b.high).reduce(math.max) * 1.15;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 220,
        child: BarChart(
          BarChartData(
            maxY: top,
            minY: 0,
            alignment: BarChartAlignment.spaceAround,
            gridData: const FlGridData(drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipColor: (_) => context.colors.inverseSurface,
                getTooltipItem: (group, _, rod, _) {
                  final b = bands[group.x];
                  return BarTooltipItem(
                    '${labels[group.x]}\n${formatNumber(b.low)} - ${formatNumber(b.median)} - ${formatNumber(b.high)}',
                    TextStyle(color: context.colors.onInverseSurface),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  getTitlesWidget: (v, meta) => v == meta.max
                      ? const SizedBox.shrink()
                      : SideTitleWidget(
                          meta: meta,
                          child: Text(formatNumber(v), style: context.text.labelSmall),
                        ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 34,
                  getTitlesWidget: (v, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(labels[v.toInt()], style: context.text.labelSmall),
                  ),
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < bands.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      fromY: bands[i].low,
                      toY: bands[i].high,
                      width: 26,
                      borderRadius: BorderRadius.circular(6),
                      color: colors[i].withValues(alpha: 0.45),
                      rodStackItems: [
                        // a dark band marks the expected value
                        BarChartRodStackItem(
                          math.max(bands[i].low, bands[i].median - top * 0.008),
                          math.min(bands[i].high, bands[i].median + top * 0.008),
                          context.colors.onSurface,
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// SHAP contributions as bars to the left (lowered) or right (raised) of zero.
class ContributionBars extends StatelessWidget {
  const ContributionBars({super.key, required this.sentences, required this.values});

  final List<String> sentences;
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final largest = values.fold<double>(1e-9, (m, v) => math.max(m, v.abs()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < values.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(sentences[i]),
                const SizedBox(height: 4),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    children: [
                      Expanded(child: _half(context, values[i] < 0 ? -values[i] / largest : 0, true)),
                      Container(width: 2, height: 18, color: context.colors.outline),
                      Expanded(child: _half(context, values[i] > 0 ? values[i] / largest : 0, false)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _half(BuildContext context, double fraction, bool left) => Align(
    alignment: left ? Alignment.centerRight : Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: fraction.clamp(0.0, 1.0),
      child: Container(height: 14, color: left ? const Color(0xFFD84315) : const Color(0xFF2E7D32)),
    ),
  );
}

class DonutSlice {
  const DonutSlice(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}

class Donut extends StatelessWidget {
  const Donut({super.key, required this.slices, required this.center});

  final List<DonutSlice> slices;
  final String center;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 62,
              startDegreeOffset: -90,
              sections: [
                for (final s in slices)
                  PieChartSectionData(value: s.value, color: s.color, radius: 36, showTitle: false),
              ],
            ),
          ),
          SizedBox(
            width: 110,
            child: Text(center, textAlign: TextAlign.center, style: context.text.titleMedium),
          ),
        ],
      ),
    );
  }
}

class PriceChart extends StatelessWidget {
  const PriceChart({super.key, required this.points});

  final List<PricePoint> points;

  @override
  Widget build(BuildContext context) {
    final origin = points.first.date;
    final spots = [for (final p in points) FlSpot(p.date.difference(origin).inDays.toDouble(), p.pricePkrPer40kg)];
    final prices = points.map((p) => p.pricePkrPer40kg);
    final low = prices.reduce(math.min), high = prices.reduce(math.max);
    final pad = math.max((high - low) * 0.15, high * 0.02);
    // Real price files can hold a single day, or only a few weeks, for a market.
    final oneDay = spots.last.x == 0;
    final span = math.max(spots.last.x, 1.0);
    final axisDate = DateFormat(
      oneDay
          ? 'd MMM y'
          : span < 90
          ? 'd MMM'
          : 'MMM yy',
      'en',
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 240,
        child: LineChart(
          LineChartData(
            minY: low - pad,
            maxY: high + pad,
            minX: oneDay ? -1 : 0, // a lone price sits in the middle
            maxX: span,
            gridData: const FlGridData(drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipColor: (_) => context.colors.inverseSurface,
                getTooltipItems: (spots) => [
                  for (final s in spots)
                    LineTooltipItem(
                      '${DateFormat('d MMM y', 'en').format(origin.add(Duration(days: s.x.round())))}\n'
                      '${formatMoney(s.y)}',
                      TextStyle(color: context.colors.onInverseSurface),
                    ),
                ],
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 52,
                  getTitlesWidget: (v, meta) => v == meta.max || v == meta.min
                      ? const SizedBox.shrink()
                      : SideTitleWidget(
                          meta: meta,
                          child: Text(formatNumber(v), style: context.text.labelSmall),
                        ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: oneDay ? 1 : math.max(span / 3, 1),
                  getTitlesWidget: (v, meta) => oneDay && v.abs() > 0.5
                      ? const SizedBox.shrink()
                      : SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          child: Text(
                            axisDate.format(origin.add(Duration(days: v.round()))),
                            style: context.text.labelSmall,
                          ),
                        ),
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                color: context.colors.primary,
                barWidth: 3,
                dotData: FlDotData(show: points.length < 15),
                belowBarData: BarAreaData(show: true, color: context.colors.primary.withValues(alpha: 0.12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
