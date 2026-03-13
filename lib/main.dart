import 'package:flutter/material.dart';

void main() {
  runApp(const RanktApp());
}

class RanktApp extends StatelessWidget {
  const RanktApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rankt',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C5CE7)),
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Rankt'),
        ),
      ),
    );
  }
}
