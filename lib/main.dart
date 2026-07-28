import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const PekaNoteApp());
}

class PekaNoteApp extends StatelessWidget {
  const PekaNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PEKA! NOTE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}