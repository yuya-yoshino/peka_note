import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'game_page.dart';
import '../models/game_info.dart';

class GameInputPage extends StatefulWidget {
  const GameInputPage({super.key});

  @override
  State<GameInputPage> createState() => _GameInputPageState();
}

class _GameInputPageState extends State<GameInputPage> {

  DateTime _startDateTime = DateTime.now();

  final _shopController = TextEditingController();
  final _machineController = TextEditingController();
  final _machineNumberController = TextEditingController();
  final _totalGameController = TextEditingController();
  final _bigController = TextEditingController();
  final _regController = TextEditingController();
  final _startGameController = TextEditingController();

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('yyyy/MM/dd HH:mm').format(dateTime);
  }

  Future<void> _selectDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _startDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_startDateTime),
      );
      if (pickedTime != null) {
        setState(() {
          _startDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _shopController.dispose();
    _machineController.dispose();
    _machineNumberController.dispose();
    _totalGameController.dispose();
    _bigController.dispose();
    _regController.dispose();
    _startGameController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('実戦入力'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              GestureDetector(
                onTap: _selectDateTime,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today),
                      const SizedBox(width: 12),
                      Text(_formatDateTime(_startDateTime)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _shopController,
                label: '店舗',
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _machineController,
                label: '機種',
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _machineNumberController,
                label: '台番号',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 32),

              _buildTextField(
                controller: _totalGameController,
                label: '総回転数',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _bigController,
                label: 'BIG回数',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _regController,
                label: 'REG回数',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _startGameController,
                label: '現在ハマり(G)',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 60),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final gameInfo = GameInfo(
                      gameDateTime: _startDateTime,
                      shop: _shopController.text,
                      machine: _machineController.text,
                      machineNumber: int.tryParse(_machineNumberController.text) ?? 0,
                      startTotalGame: int.tryParse(_totalGameController.text) ?? 0,
                      startBig: int.tryParse(_bigController.text) ?? 0,
                      startReg: int.tryParse(_regController.text) ?? 0,
                      startCurrentGame: int.tryParse(_startGameController.text) ?? 0,
                    );

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GamePage(gameInfo: gameInfo),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('開始'),
                ),
              ),
            ],
          ),
        ),
    );
    }
}