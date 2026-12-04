import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leg_miserables/historyitem.dart';
import 'package:leg_miserables/historypage.dart';
import 'package:leg_miserables/widgets/history_graph.dart';

void main() {
  final sampleHistory = [
    HistoryItem(date: DateTime(2026, 11, 30), steps: 4000),
    HistoryItem(date: DateTime(2026, 12, 1), steps: 12000, goalReached: true),
  ];

  group('HistoryPageScreen display', () {
    testWidgets('shows the app bar, bar graph and list together',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: HistoryPageScreen(
          title: 'My History',
          loadHistory: () async => sampleHistory,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);
      expect(find.byKey(const Key('HistoryList')), findsOneWidget);
      expect(find.text('4000 steps'), findsOneWidget);
      expect(find.text('12000 steps'), findsOneWidget);
    });

    testWidgets('marks days where the goal was reached with a star',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: HistoryPageScreen(
          title: 'My History',
          loadHistory: () async => sampleHistory,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byIcon(Icons.star_border_outlined), findsOneWidget);
    });

    testWidgets('shows empty messages when there is no history',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: HistoryPageScreen(
          title: 'My History',
          loadHistory: () async => [],
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('No steps recorded yet'), findsOneWidget);
      expect(find.text('No days recorded yet'), findsOneWidget);
    });

    testWidgets('shows an error message if the history fails to load',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: HistoryPageScreen(
          title: 'My History',
          loadHistory: () async => throw Exception('database error'),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('HistoryError')), findsOneWidget);
    });

    testWidgets('keeps the back button now that the date is in actions',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HistoryPageScreen(
                  title: 'My History',
                  loadHistory: () async => sampleHistory,
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
    });
  });

  group('HistoryGraph', () {
    testWidgets('draws one bar per day', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: HistoryGraph(history: sampleHistory)),
      ));

      final chart = tester.widget<BarChart>(find.byType(BarChart));
      expect(chart.data.barGroups.length, 2);
    });
  });
}