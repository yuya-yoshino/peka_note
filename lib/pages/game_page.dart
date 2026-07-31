import 'package:flutter/material.dart';
import '../models/game_info.dart';
import 'game_result_input_page.dart';

class GamePage extends StatefulWidget {
  final GameInfo gameInfo;

  const GamePage({
    super.key,
    required this.gameInfo,
  });

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late GameInfo _info;
  final _hamariController = TextEditingController();
  late int _lastHamari; // 前回のイベント（開始またはボーナス）時のハマりG数

  @override
  void initState() {
    super.initState();
    _info = widget.gameInfo;
    _lastHamari = _info.startCurrentGame;

    // ハマりG数入力時にリアルタイムで再描画する
    _hamariController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _hamariController.dispose();
    super.dispose();
  }

  void _addGrape() {
    setState(() {
      _info.grapeCount++;
      _info.sectionGrapeCount++;
    });
  }

  void _recordBonus(BonusType type) {
    final enteredHamari = int.tryParse(_hamariController.text) ?? 0;

    if (enteredHamari < _lastHamari && _info.pekaHistory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('開始時のハマりG数より小さい値は入力できません')),
      );
      return;
    }

    setState(() {
      final diff = enteredHamari - _lastHamari;
      _info.currentTotalGame += diff;

      if (type == BonusType.big || type == BonusType.cherryBig) {
        _info.currentBig++;
      } else {
        _info.currentReg++;
      }

      _info.pekaHistory.add(PekaHistory(
        bonusType: type,
        game: _info.sessionGameCount,
      ));

      // カウンターリセット
      _info.sectionGrapeCount = 0;
      _lastHamari = 0; // ボーナス後はハマり0からスタート
      _hamariController.clear();
    });
  }

  // 実戦終了時の最終処理
  void _finishSession() {
    final enteredHamari = int.tryParse(_hamariController.text) ?? _lastHamari;
    final diff = enteredHamari - _lastHamari;
    
    // 最終的な総回転数を更新
    setState(() {
      _info.currentTotalGame += diff;
      _lastHamari = enteredHamari;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameResultInputPage(gameInfo: _info),
      ),
    );
  }

  // リアルタイム確率計算用のヘルパー
  Map<String, dynamic> _calculateLiveStats() {
    final enteredHamari = int.tryParse(_hamariController.text) ?? _lastHamari;
    final diff = enteredHamari - _lastHamari;

    // 現在の総回転数 (ライブ)
    final liveTotalGame = _info.currentTotalGame + diff;
    
    // 実戦ゲーム数 (ライブ)
    final liveSessionGameCount = _info.sessionGameCount + diff;
    
    // 累計確率
    final totalProb = liveSessionGameCount > 0 ? _info.grapeCount / liveSessionGameCount : 0.0;

    // 区間確率
    final liveSectionGameCount = diff;
    final sectionProb = liveSectionGameCount > 0 ? _info.sectionGrapeCount / liveSectionGameCount : 0.0;

    return {
      'totalGame': liveTotalGame,
      'sessionGames': liveSessionGameCount,
      'totalProb': totalProb,
      'sectionProb': sectionProb,
    };
  }

  String _formatProb(double prob) {
    if (prob <= 0) return '-';
    // 小数点第2位まで表示するように変更
    return '1/${(1 / prob).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final liveStats = _calculateLiveStats();
    final isFirstSection = _info.pekaHistory.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('実戦中'),
        actions: [
          IconButton(
            onPressed: _finishSession,
            icon: const Icon(Icons.check_circle_outline),
            tooltip: '実戦終了',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 上部情報
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('${_info.shop} / ${_info.machine} / ${_info.machineNumber}番台',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        // 総回転数もライブ値で表示
                        _buildStatItem('総回転数', '${liveStats['totalGame']} G'),
                        _buildStatItem('BIG', '${_info.currentBig}'),
                        _buildStatItem('REG', '${_info.currentReg}'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // ぶどう情報
            Card(
              color: Colors.green.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        const Text('🍇 ', style: TextStyle(fontSize: 24)),
                        Text('${_info.grapeCount}',
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                        const SizedBox(width: 24),
                        const Text('[ ', style: TextStyle(fontSize: 20, color: Colors.grey)),
                        Text('${_info.sectionGrapeCount}',
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.lightGreenAccent)),
                        const Text(' ]', style: TextStyle(fontSize: 20, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildProbBox('開始〜現在', _formatProb(liveStats['totalProb']!)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildProbBox(
                            '前回ボーナス〜',
                            isFirstSection ? '-' : _formatProb(liveStats['sectionProb']!),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // ぶどうカウンターボタン
            SizedBox(
              height: 90,
              child: ElevatedButton(
                onPressed: _addGrape,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('🍇', style: TextStyle(fontSize: 40)),
              ),
            ),
            const SizedBox(height: 20),
            // ハマりG数入力
            TextField(
              controller: _hamariController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.yellowAccent),
              decoration: const InputDecoration(
                labelText: '現在のハマりG数',
                border: OutlineInputBorder(),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                fillColor: Colors.black12,
                filled: true,
              ),
            ),
            const SizedBox(height: 16),
            // ボーナスボタン群
            Row(
              children: [
                Expanded(
                  child: _buildBonusButton(
                    label: 'BIG',
                    color: Colors.red.shade700,
                    onPressed: () => _recordBonus(BonusType.big),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildBonusButton(
                    label: 'REG',
                    color: Colors.orange.shade700,
                    onPressed: () => _recordBonus(BonusType.reg),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildBonusButton(
                    label: '🍒BIG',
                    color: Colors.red.shade400,
                    onPressed: () => _recordBonus(BonusType.cherryBig),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildBonusButton(
                    label: '🍒REG',
                    color: Colors.orange.shade400,
                    onPressed: () => _recordBonus(BonusType.cherryReg),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('実戦終了'),
                    content: const Text('実戦を終了して結果を入力しますか？'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _finishSession();
                        },
                        child: const Text('終了する'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('実戦終了'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBonusButton({
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildProbBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
