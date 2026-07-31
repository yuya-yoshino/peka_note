import 'package:flutter/material.dart';
import '../models/game_info.dart';
import '../services/database_helper.dart';

class GameResultPage extends StatefulWidget {
  final GameInfo gameInfo;

  const GameResultPage({super.key, required this.gameInfo});

  @override
  State<GameResultPage> createState() => _GameResultPageState();
}

class _GameResultPageState extends State<GameResultPage> {
  @override
  void initState() {
    super.initState();
    _saveGame();
  }

  Future<void> _saveGame() async {
    try {
      if (widget.gameInfo.id == null) {
        final id = await DatabaseHelper.instance.insertGame(widget.gameInfo);
        setState(() {
          widget.gameInfo.id = id;
        });
      }
    } catch (e) {
      debugPrint('Error saving game: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('データの保存に失敗しました: $e')),
        );
      }
    }
  }

  void _showEditDialog() {
    final investmentController = TextEditingController(text: widget.gameInfo.investment.toString());
    final payoutController = TextEditingController(text: widget.gameInfo.payout.toString());
    final memoController = TextEditingController(text: widget.gameInfo.memo);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('収支・メモを編集'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: investmentController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '投資 (円)'),
              ),
              TextField(
                controller: payoutController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '回収 (円)'),
              ),
              TextField(
                controller: memoController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'メモ'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                widget.gameInfo.investment = int.tryParse(investmentController.text) ?? 0;
                widget.gameInfo.payout = int.tryParse(payoutController.text) ?? 0;
                widget.gameInfo.memo = memoController.text;
              });

              try {
                await DatabaseHelper.instance.updateGame(widget.gameInfo);
                if (mounted) Navigator.pop(context);
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('更新に失敗しました: $e')),
                  );
                }
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  String _formatProb(int count, int games) {
    if (count == 0 || games == 0) return '-';
    return '1/${(games / count).toStringAsFixed(1)}';
  }

  String _formatGrapeProb(double prob) {
    if (prob == 0) return '-';
    return '1/${(1 / prob).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final gameInfo = widget.gameInfo;
    final balance = gameInfo.balance;
    final balanceColor = balance >= 0 ? Colors.blueAccent : Colors.redAccent;

    final sessionBig = gameInfo.currentBig - gameInfo.startBig;
    final sessionReg = gameInfo.currentReg - gameInfo.startReg;

    final cherryBigCount = gameInfo.pekaHistory.where((h) => h.bonusType == BonusType.cherryBig).length;
    final cherryRegCount = gameInfo.pekaHistory.where((h) => h.bonusType == BonusType.cherryReg).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('実戦結果'),
        automaticallyImplyLeading: false,
        actions: [
          if (widget.gameInfo.id != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _showEditDialog,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionTitle('ホールデータ'),
            _buildResultCard([
              _buildResultRow('総回転数', '${gameInfo.currentTotalGame} G'),
              _buildResultRow('BIG', '${gameInfo.currentBig} (${_formatProb(gameInfo.currentBig, gameInfo.currentTotalGame)})'),
              _buildResultRow('REG', '${gameInfo.currentReg} (${_formatProb(gameInfo.currentReg, gameInfo.currentTotalGame)})'),
              _buildResultRow('合算', '${gameInfo.currentBig + gameInfo.currentReg} (${_formatProb(gameInfo.currentBig + gameInfo.currentReg, gameInfo.currentTotalGame)})'),
            ]),
            const SizedBox(height: 16),
            _buildSectionTitle('実戦データ'),
            _buildResultCard([
              _buildResultRow('実戦G数', '${gameInfo.sessionGameCount} G'),
              _buildResultRow('BIG', '$sessionBig (${_formatProb(sessionBig, gameInfo.sessionGameCount)})'),
              if (cherryBigCount > 0) _buildResultSubRow('内 🍒BIG', '$cherryBigCount'),
              _buildResultRow('REG', '$sessionReg (${_formatProb(sessionReg, gameInfo.sessionGameCount)})'),
              if (cherryRegCount > 0) _buildResultSubRow('内 🍒REG', '$cherryRegCount'),
              _buildResultRow('ぶどう回数', '${gameInfo.grapeCount}'),
              _buildResultRow('ぶどう確率', _formatGrapeProb(gameInfo.grapeProbability)),
              _buildResultRow('区間ぶどう', _formatGrapeProb(gameInfo.sectionGrapeProbability)),
            ]),
            const SizedBox(height: 16),
            _buildSectionTitle('収支'),
            _buildResultCard([
              _buildResultRow('投資', '${gameInfo.investment} 円'),
              _buildResultRow('回収', '${gameInfo.payout} 円'),
              const Divider(),
              _buildResultRow(
                '収支',
                '${balance > 0 ? "+" : ""}$balance 円',
                valueColor: balanceColor,
                valueFontSize: 24,
              ),
            ]),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('ホームへ戻る'),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurpleAccent)),
    );
  }

  Widget _buildResultCard(List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, {Color? valueColor, double valueFontSize = 16}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontSize: valueFontSize, fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }

  Widget _buildResultSubRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 2, bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal)),
        ],
      ),
    );
  }
}
