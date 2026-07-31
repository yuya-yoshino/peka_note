import 'package:flutter/material.dart';
import '../models/game_info.dart';
import 'game_result_page.dart';

class GameResultInputPage extends StatefulWidget {
  final GameInfo gameInfo;

  const GameResultInputPage({super.key, required this.gameInfo});

  @override
  State<GameResultInputPage> createState() => _GameResultInputPageState();
}

class _GameResultInputPageState extends State<GameResultInputPage> {
  final _investmentController = TextEditingController();
  final _payoutController = TextEditingController();
  final _memoController = TextEditingController();

  @override
  void dispose() {
    _investmentController.dispose();
    _payoutController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('収支入力'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _investmentController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '投資 (円)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _payoutController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '回収 (円)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _memoController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'メモ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                widget.gameInfo.investment = int.tryParse(_investmentController.text) ?? 0;
                widget.gameInfo.payout = int.tryParse(_payoutController.text) ?? 0;
                widget.gameInfo.memo = _memoController.text;

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GameResultPage(gameInfo: widget.gameInfo),
                  ),
                );
              },
              child: const Text('結果を表示'),
            ),
          ],
        ),
      ),
    );
  }
}
