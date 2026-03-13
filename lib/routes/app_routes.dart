import 'package:flutter/material.dart';
import 'package:rankt/features/home/home_view.dart';

abstract class AppRoutes {
  static const home = '/';
  static const ranking = '/ranking';

  static Map<String, WidgetBuilder> get routes => {
        home: (_) => HomeView(),
      };
}
