import 'package:flutter/foundation.dart';
import 'counter_model.dart';

class GlobalState extends ChangeNotifier {
  final List<CounterModel> counters = [];

  void addCounter() {
    counters.add(CounterModel());
    notifyListeners();
  }

  void removeCounter(int index) {
    counters.removeAt(index);
    notifyListeners();
  }
}
