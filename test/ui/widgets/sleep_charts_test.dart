import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/models/sleep_night.dart';
import 'package:sleeplog/models/sleep_settings.dart';
import 'package:sleeplog/utils/sleep_calculator.dart';
import 'package:sleeplog/ui/widgets/sleep_charts.dart';

void main() {
  group('Sleep Charts Widgets Tests', () {
    final now = DateTime.now();
    final nights = [
      SleepNight(
        id: 'n1',
        bedtime: DateTime(now.year, now.month, now.day - 1, 23, 15),
        wakeTime: DateTime(now.year, now.month, now.day, 7, 15),
        quality: 4,
      ),
      SleepNight(
        id: 'n2',
        bedtime: DateTime(now.year, now.month, now.day - 2, 23, 45),
        wakeTime: DateTime(now.year, now.month, now.day - 1, 6, 45),
        quality: 3,
      ),
    ];
    const settings = SleepSettings(goalHours: 8.0, targetBedtimeHour: 23, targetBedtimeMinute: 0);
    final stats = SleepCalculator.computeAllStats(nights, settings);

    testWidgets('WeeklySleepBalanceCard displays balance and goal', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeeklySleepBalanceCard(stats: stats, settings: settings, nights: nights),
          ),
        ),
      );
      expect(find.text('Weekly Sleep Balance'), findsOneWidget);
      expect(find.textContaining('logged'), findsOneWidget);
      expect(find.textContaining('weekly goal'), findsOneWidget);
    });

    testWidgets('BedtimeConsistencyChartCard renders and inspects night on tap', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BedtimeConsistencyChartCard(nights: nights, settings: settings, stats: stats),
          ),
        ),
      );
      expect(find.text('Bedtime Consistency'), findsOneWidget);
      expect(find.text('Tap a night to inspect bedtime'), findsOneWidget);

      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      expect(find.text('Tap a night to inspect bedtime'), findsNothing);
    });

    testWidgets('QualityTrendChartCard renders chart and average score', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QualityTrendChartCard(nights: nights, averageQuality: 3.5),
          ),
        ),
      );
      expect(find.text('Quality Trend'), findsOneWidget);
      expect(find.text('3.5 / 5'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });
}
