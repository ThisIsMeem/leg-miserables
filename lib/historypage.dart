import 'package:flutter/material.dart';
import 'package:leg_miserables/databasehelper.dart';
import 'package:leg_miserables/historyitem.dart';
import 'package:leg_miserables/widgets/history_graph.dart';

// Loads the saved history. Passed in so tests can give the page fake data
// instead of needing a real database.
typedef HistoryLoader = Future<List<HistoryItem>> Function();

// Default loader: reads every row from the SQLite database.
Future<List<HistoryItem>> loadHistoryFromDatabase() async {
  final historyMaps = await DatabaseHelper.instance.queryAllHistoryItems();
  return historyMaps.map((map) => HistoryItem.fromMap(map)).toList();
}

class HistoryPageScreen extends StatefulWidget {
  HistoryPageScreen({
    super.key,
    required this.title,
    this.loadHistory = loadHistoryFromDatabase,
  });
  final String title;
  final HistoryLoader loadHistory;
  final DateTime today = DateTime.now();

  String get getTodaysDate => ("${today.month}/${today.day}");

  @override
  State<HistoryPageScreen> createState() => _HistoryPageScreenState();
}

class _HistoryPageScreenState extends State<HistoryPageScreen> {
  List<HistoryItem> _history = [];
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      final history = await widget.loadHistory();
      if (!mounted) return;
      setState(() {
        _history = history;
        _isLoading = false;
      });
    } catch (e) {
      // Show a message instead of leaving the page blank if loading fails.
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return const Center(
        key: Key('HistoryError'),
        child: Text("Couldn't load your history."),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HistoryGraph(history: _history),
          const SizedBox(height: 16),
          const Divider(thickness: 2),
          // Expanded gives the ListView a bounded height. Without it, a
          // ListView inside a Column throws a layout error and the page
          // draws nothing (the original bug).
          Expanded(
            child: _history.isEmpty
                ? const Center(child: Text('No days recorded yet'))
                : ListView.builder(
                    key: const Key('HistoryList'),
                    itemCount: _history.length,
                    itemBuilder: (context, index) {
                      final day = _history[index];
                      return ListTile(
                        leading: const Icon(Icons.calendar_today_outlined),
                        title: Text(day.getDate()),
                        subtitle: Text('${day.getSteps()} steps'),
                        trailing: day.wasGoalReached()
                            ? const Icon(Icons.star)
                            : const Icon(Icons.star_border_outlined),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        // Date moved from `leading` to `actions` (matching the home page)
        // so the back arrow is still shown.
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text(widget.getTodaysDate)),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }
}