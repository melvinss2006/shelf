import 'package:flutter/material.dart';

import '../screens/home/home_screen.dart';

class ShelfApp extends StatelessWidget {
  const ShelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shelf',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),

      home: const HomeScreen(),

      routes: {
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}