import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get themeValue {
    return _isDarkMode;
  }

  set themeValue(bool value) {
    _isDarkMode = value;

    /// storing theme prefs in local storage as per user
    updateThemeInPrefs(value);
    notifyListeners();
  }

 void updateThemeInPrefs(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('isDarkMode', value);
  }

 void getThemeFromPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
   var isDarkPrefs = prefs.getBool('isDarkMode');
     if(isDarkPrefs!=null){
       _isDarkMode = isDarkPrefs;
     }else{
       _isDarkMode = false;
     }
     notifyListeners();
  }
}
