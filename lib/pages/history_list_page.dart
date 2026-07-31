import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/game_info.dart';
import '../services/database_helper.dart';
import 'game_result_page.dart';

class HistoryListPage extends StatefulWidget {
  const HistoryListPage({super.key});

  @override
  State<HistoryListPage> createState() => _HistoryListPageState();
}

class _HistoryListPageState extends State<HistoryListPage> {
  List<GameInfo> _games = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshGames();
  }

  Future<void> _refreshGames() async {
    setState(() => _isLoading = true);
    try {
      final games = await DatabaseHelper.instance.getAllGames();
      setState(() {
        _games = games;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading games: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('履歴の読み込みに失敗しました: $e')),
        );
      }
    }
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('yyyy/MM/dd').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('実戦履歴'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _games.isEmpty
              ? const Center(child: Text('履歴がありません'))
              : ListView.builder(
                  itemCount: _games.length,
                  itemBuilder: (context, index) {
                    final game = _games[index];
                    final balance = game.payout - game.investment;
                    final balanceColor = balance >= 0 ? Colors.blueAccent : Colors.redAccent;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_formatDate(game.gameDateTime), style: const TextStyle(fontSize: 12)),
                            const Icon(Icons.history),
                          ],
                        ),
                        title: Text('${game.machine} (${game.shop})'),
                        subtitle: Text('G数: ${game.currentTotalGame - game.startTotalGame} / B: ${game.currentBig - game.startBig} R: ${game.currentReg - game.startReg}'),
                        trailing: Text(
                          '${balance > 0 ? "+" : ""}$balance 円',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: balanceColor,
                          ),
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GameResultPage(gameInfo: game),
                            ),
                          );
                          _refreshGames();
                        },
                        onLongPress: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('削除'),
                              content: const Text('この実戦データを削除しますか？'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('キャンセル'),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    if (game.id != null) {
                                      await DatabaseHelper.instance.deleteGame(game.id!);
                                      Navigator.pop(context);
                                      _refreshGames();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                  child: const Text('削除'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
