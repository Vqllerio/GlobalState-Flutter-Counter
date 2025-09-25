import 'package:flutter/material.dart';
import 'counter_model.dart';

class GlobalState extends ChangeNotifier {
  final List<CounterModel> counters = [];

  void addCounter({required String label, required Color color}) {
    counters.add(CounterModel(label: label, color: color));
    notifyListeners();
  }

  void removeCounter(int index) {
    counters.removeAt(index);
    notifyListeners();
  }

  void reorderCounters(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final counter = counters.removeAt(oldIndex);
    counters.insert(newIndex, counter);
    notifyListeners();
  }
}
