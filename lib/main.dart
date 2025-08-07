import 'package:flutter/material.dart';
import 'screens/day_1.dart';
import 'screens/day_2.dart';
import 'screens/day_3.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Using a const userId for simplicity
    const userId = 'user123';

    return MaterialApp(
      title: 'frnds4evr',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      // Add userId to initial screen
      home: const Day1Screen(userId: userId),
      // Add routes with userId
      routes: {
        '/day2': (_) => const Day2Screen(userId: userId),
        '/day3': (_) => const Day3Screen(userId: userId),
      },
    );
  }
}
