import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:indrnn_mobile/app/data/models/prediction_history.dart';
import 'package:indrnn_mobile/app/data/models/stock.dart';

class PriceCandlestickChart extends StatelessWidget {
  final List<OHLCData> ohlcData;
  final List<PredictionHistoryModel>? historicalPredictions;

  const PriceCandlestickChart({
    super.key,
    required this.ohlcData,
    this.historicalPredictions,
  });

  /// ✅ FIXED: Generate prediction line by matching DATES, not indices
  /// This ensures predictions overlay exactly on the correct candlesticks
  List<FlSpot> _generatePredictionData() {
    if (historicalPredictions == null ||
        historicalPredictions!.isEmpty ||
        ohlcData.isEmpty) {
      return [];
    }

    final List<FlSpot> predictions = [];

    // ✅ NEW STRATEGY: Match predictions to OHLC data by DATE
    // Build a map of date -> OHLC index for fast lookup
    final Map<String, int> dateToIndex = {};
    for (int i = 0; i < ohlcData.length; i++) {
      // Normalize date to YYYY-MM-DD format
      final ohlcDate = ohlcData[i].date.substring(0, 10);
      dateToIndex[ohlcDate] = i;
    }

    // Match each historical prediction to its corresponding OHLC candlestick
    for (final pred in historicalPredictions!) {
      // Normalize prediction date to YYYY-MM-DD format
      final predDate = pred.predictionDate.substring(0, 10);

      // Find the matching OHLC index by date
      if (dateToIndex.containsKey(predDate)) {
        final ohlcIndex = dateToIndex[predDate]!;
        predictions.add(FlSpot(ohlcIndex.toDouble(), pred.predictedPrice));
      }
    }

    // Sort by x (index) to ensure line draws correctly
    predictions.sort((a, b) => a.x.compareTo(b.x));

    print('✓ Matched ${predictions.length} predictions to OHLC data by date');
    return predictions;
  }

  @override
  Widget build(BuildContext context) {
    final predictions = _generatePredictionData();

    // Collect all prices including predictions for scaling
    final allPrices = ohlcData.expand((e) => [e.high, e.low]).toList();
    if (predictions.isNotEmpty) {
      allPrices.addAll(predictions.map((e) => e.y));
    }

    final minPrice = allPrices.reduce((a, b) => a < b ? a : b);
    final maxPrice = allPrices.reduce((a, b) => a > b ? a : b);
    final priceRange = maxPrice - minPrice;
    final margin = priceRange * 0.1;

    // Chart width based only on OHLC data
    final chartWidth = ohlcData.length * 25.0;
    final chartHeight = (priceRange * 0.15).clamp(700.0, 1200.0);

    return SizedBox(
      height: chartHeight,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: SizedBox(
          width: chartWidth,
          child: Padding(
            padding: const EdgeInsets.only(
              right: 50,
              top: 16,
              bottom: 8,
              left: 8,
            ),
            child: Stack(
              children: [
                BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    minY: minPrice - margin,
                    maxY: maxPrice + margin,
                    barTouchData: BarTouchData(enabled: false),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: priceRange / 4,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.grey.withOpacity(0.2),
                          strokeWidth: 1,
                        );
                      },
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 50,
                          interval: priceRange / 6,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              value.toInt().toString(),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          interval: ohlcData.length > 30 ? 7 : 1,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= ohlcData.length) {
                              return const Text('');
                            }

                            final daysAgo = ohlcData.length - 1 - index;
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                daysAgo == 0 ? 'Today' : '${daysAgo}d',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 9,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    ),
                    barGroups: ohlcData
                        .asMap()
                        .entries
                        .map(
                          (entry) =>
                              _createCandlestickBar(entry.key, entry.value),
                        )
                        .toList(),
                  ),
                ),

                // Line Chart Overlay (Historical Predictions)
                // ✅ This now overlays EXACTLY on the correct dates
                if (predictions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 65,
                      right: 10,
                      bottom: 30,
                    ),
                    child: LineChart(
                      LineChartData(
                        minY: minPrice - margin,
                        maxY: maxPrice + margin,
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineTouchData: LineTouchData(
                          enabled: true, // ✅ Enabled - show combined tooltip
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (spots) {
                              return spots.map((spot) {
                                final spotIndex = spot.x.toInt();

                                // Find prediction by matching the OHLC date
                                final ohlcDate = ohlcData[spotIndex].date
                                    .substring(0, 10);
                                final candle = ohlcData[spotIndex];

                                PredictionHistoryModel? matchedPred;
                                for (final pred in historicalPredictions!) {
                                  if (pred.predictionDate.substring(0, 10) ==
                                      ohlcDate) {
                                    matchedPred = pred;
                                    break;
                                  }
                                }

                                if (matchedPred != null) {
                                  final daysAgo =
                                      ohlcData.length - 1 - spotIndex;
                                  final timeLabel = daysAgo == 0
                                      ? 'Today'
                                      : '$daysAgo days ago';

                                  // ✅ Combined: Prediction + OHLC
                                  return LineTooltipItem(
                                    '$timeLabel\n'
                                    'Date: ${matchedPred.predictionDate}\n'
                                    'Predicted: ${spot.y.toStringAsFixed(0)}\n'
                                    '${matchedPred.actualPrice != null ? "Actual: ${matchedPred.actualPrice!.toStringAsFixed(0)}\n" : ""}'
                                    'O: ${candle.open.toStringAsFixed(0)} | H: ${candle.high.toStringAsFixed(0)}\n'
                                    'L: ${candle.low.toStringAsFixed(0)} | C: ${candle.close.toStringAsFixed(0)}',
                                    const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  );
                                }
                                return LineTooltipItem('', const TextStyle());
                              }).toList();
                            },
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: predictions,
                            isCurved: true,
                            curveSmoothness: 0.3,
                            color: Colors.blue,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                // ✅ FIXED: Color dots based on prediction correctness
                                final spotIndex = spot.x.toInt();
                                final ohlcDate = ohlcData[spotIndex].date
                                    .substring(0, 10);

                                Color dotColor = Colors.blue;

                                // Find matching prediction by date
                                for (final pred in historicalPredictions!) {
                                  if (pred.predictionDate.substring(0, 10) ==
                                      ohlcDate) {
                                    if (!pred.isPending) {
                                      dotColor = pred.isCorrect == true
                                          ? Colors.green
                                          : Colors.red;
                                    }
                                    break;
                                  }
                                }

                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: dotColor,
                                  strokeWidth: 1,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                            dashArray: [5, 5],
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withOpacity(0.1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BarChartGroupData _createCandlestickBar(int index, OHLCData candle) {
    final isGreen = candle.close >= candle.open;
    final color = isGreen ? Colors.green : Colors.red;
    final bodyTop = isGreen ? candle.close : candle.open;
    final bodyBottom = isGreen ? candle.open : candle.close;

    return BarChartGroupData(
      x: index,
      barsSpace: -7,
      barRods: [
        // Body (thick)
        BarChartRodData(
          fromY: bodyBottom,
          toY: bodyTop + 0.5,
          width: 12,
          color: color,
          borderRadius: BorderRadius.zero,
        ),
        // Wick (thin)
        BarChartRodData(
          fromY: candle.low,
          toY: candle.high,
          width: 2,
          color: color,
        ),
      ],
    );
  }
}
