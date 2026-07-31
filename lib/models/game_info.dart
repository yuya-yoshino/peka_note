import 'dart:convert';

enum BonusType {
  big,
  cherryBig,
  reg,
  cherryReg,
}

class PekaHistory {
  final BonusType bonusType;
  final int game; // 実戦ゲーム数

  PekaHistory({
    required this.bonusType,
    required this.game,
  });

  Map<String, dynamic> toMap() {
    return {
      'bonusType': bonusType.index,
      'game': game,
    };
  }

  factory PekaHistory.fromMap(Map<String, dynamic> map) {
    return PekaHistory(
      bonusType: BonusType.values[map['bonusType']],
      game: map['game'],
    );
  }
}

class GameInfo {
  int? id;
  // 基本情報
  DateTime gameDateTime;
  String shop;
  String machine;
  int machineNumber;

  // 実戦開始時情報
  int startTotalGame;
  int startBig;
  int startReg;
  int startCurrentGame;

  // 実戦中情報
  int currentTotalGame;
  int currentBig;
  int currentReg;
  int grapeCount;
  int sectionGrapeCount;
  List<PekaHistory> pekaHistory;

  // 実戦終了情報
  int investment;
  int payout;
  String memo;

  GameInfo({
    this.id,
    required this.gameDateTime,
    required this.shop,
    required this.machine,
    required this.machineNumber,
    required this.startTotalGame,
    required this.startBig,
    required this.startReg,
    required this.startCurrentGame,
    int? currentTotalGame,
    int? currentBig,
    int? currentReg,
    this.grapeCount = 0,
    this.sectionGrapeCount = 0,
    List<PekaHistory>? pekaHistory,
    this.investment = 0,
    this.payout = 0,
    this.memo = '',
  }) : pekaHistory = pekaHistory ?? [],
       currentTotalGame = currentTotalGame ?? startTotalGame,
       currentBig = currentBig ?? startBig,
       currentReg = currentReg ?? startReg;

  // データベース変換用
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gameDateTime': gameDateTime.toIso8601String(),
      'shop': shop,
      'machine': machine,
      'machineNumber': machineNumber,
      'startTotalGame': startTotalGame,
      'startBig': startBig,
      'startReg': startReg,
      'startCurrentGame': startCurrentGame,
      'currentTotalGame': currentTotalGame,
      'currentBig': currentBig,
      'currentReg': currentReg,
      'grapeCount': grapeCount,
      'sectionGrapeCount': sectionGrapeCount,
      'pekaHistory': jsonEncode(pekaHistory.map((e) => e.toMap()).toList()),
      'investment': investment,
      'payout': payout,
      'memo': memo,
    };
  }

  factory GameInfo.fromMap(Map<String, dynamic> map) {
    return GameInfo(
      id: map['id'],
      gameDateTime: DateTime.parse(map['gameDateTime']),
      shop: map['shop'],
      machine: map['machine'],
      machineNumber: map['machineNumber'],
      startTotalGame: map['startTotalGame'],
      startBig: map['startBig'],
      startReg: map['startReg'],
      startCurrentGame: map['startCurrentGame'],
      currentTotalGame: map['currentTotalGame'],
      currentBig: map['currentBig'],
      currentReg: map['currentReg'],
      grapeCount: map['grapeCount'],
      sectionGrapeCount: map['sectionGrapeCount'],
      pekaHistory: (jsonDecode(map['pekaHistory']) as List)
          .map((e) => PekaHistory.fromMap(e))
          .toList(),
      investment: map['investment'],
      payout: map['payout'],
      memo: map['memo'],
    );
  }

  // 実戦ゲーム数
  int get sessionGameCount => currentTotalGame - startTotalGame;

  // 収支
  int get balance => payout - investment;

  // ぶどう確率 (開始〜現在)
  double get grapeProbability {
    if (sessionGameCount == 0) return 0;
    return grapeCount / sessionGameCount;
  }

  // 区間ゲーム数
  int get sectionGameCount {
    if (pekaHistory.isEmpty) {
      return sessionGameCount;
    }
    return sessionGameCount - pekaHistory.last.game;
  }

  // 区間ぶどう確率
  double get sectionGrapeProbability {
    if (sectionGameCount == 0) return 0;
    return sectionGrapeCount / sectionGameCount;
  }
}
