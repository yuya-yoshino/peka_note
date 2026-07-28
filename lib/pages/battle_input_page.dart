import 'package:flutter/material.dart';

class BattleInputPage extends StatelessWidget {
  const BattleInputPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('実戦入力'),
      ),
      body: const Center(
        child: Text('ここに入力画面を作っていきます'),
      ),
    );
  }
}