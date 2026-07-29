import 'package:flutter/material.dart';

class GamePage extends StatelessWidget {

  final String shop;
  final String machine;
  final String machineNumber;

  const GamePage({
    super.key,
    required this.shop,
    required this.machine,
    required this.machineNumber,
  });


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('実戦'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Text(
              '店舗：$shop',
              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 12),

            Text(
              '機種：$machine',
              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 12),

            Text(
              '台番号：$machineNumber',
              style: const TextStyle(fontSize: 20),
            ),

          ],
        ),
      ),
    );
  }
}