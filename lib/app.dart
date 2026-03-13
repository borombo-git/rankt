import 'package:flutter/material.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/routes/app_routes.dart';
import 'package:rankt/shared/managers/history_manager.dart';
import 'package:rankt/shared/theme/app_theme.dart';

final historyManager = HistoryManager();

class RanktApp extends LazxApp {
  @override
  List<LazxManager> get managers => [historyManager];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rankt',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
    );
  }
}
