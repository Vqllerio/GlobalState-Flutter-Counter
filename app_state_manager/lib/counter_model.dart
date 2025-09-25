import 'package:flutter/foundation.dart';

class CounterModel extends ChangeNotifier {
  int _value = 0;

  int get value => _value; // 👈 this is the missing getter

  void increment() {
    _value++;
    notifyListeners();
  }

  void decrement() {
    if (_value > 0) {
      _value--;
      notifyListeners();
    }
  }
}
