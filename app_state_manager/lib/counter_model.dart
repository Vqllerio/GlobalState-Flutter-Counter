import 'package:flutter/material.dart';

class CounterModel extends ChangeNotifier {
  int value;
  String label;
  Color color;

  CounterModel({this.value = 0, required this.label, required this.color});

  void increment() {
    value++;
    notifyListeners();
  }

  void decrement() {
    if (value > 0) {
      value--;
      notifyListeners();
    }
  }
}
