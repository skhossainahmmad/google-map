import 'package:flutter/material.dart';
import 'package:google_map/home_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "google map",
      home: Scaffold(body: HomeScreen()),
    );
  }
}
