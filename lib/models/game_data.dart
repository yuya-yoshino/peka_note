class GameData {

  // 開始情報
  final DateTime startDateTime;

  final String shop;
  final String machine;
  final String machineNumber;

  // 開始時点
  final int startGame;
  final int startBig;
  final int startReg;


  GameData({
    required this.startDateTime,
    required this.shop,
    required this.machine,
    required this.machineNumber,
    required this.startBig,
    required this.startReg,
    required this.startGame,
  });

}