import 'package:flutter/material.dart';

class updatelang extends ChangeNotifier {
  String selectedLang = '';
  updatelangf(String lang) {
    selectedLang = lang;
    notifyListeners();
  }
}
