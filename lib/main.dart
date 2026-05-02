import 'package:flutter/material.dart';
import 'package:smilescore/home.dart';

void main() {
  runApp(const SmileScoreApp());
}

class SmileScoreApp extends StatefulWidget {
  const SmileScoreApp({super.key});

  @override
  State<SmileScoreApp> createState() => _SmileScoreAppState();
}

class _SmileScoreAppState extends State<SmileScoreApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smile Score',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: HomePage(),
    );
  }
}
