import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_viewmodel.dart';
import '../models/game_core.dart';
import 'game_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<GameViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Tic Tac Toe")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            //title
            const Text("Tic Tac Toe", style: TextStyle(fontSize: 30)),
            const SizedBox(height: 20),

            //select x or o
            const Text("Choose your mark:", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            SegmentedButton<Player>(
              segments: const [
                ButtonSegment<Player>(
                  value: Player.x,
                  label: Text(
                    "X",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                ButtonSegment<Player>(
                  value: Player.o,
                  label: Text(
                    "O",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              selected: {vm.humanPlayer},
              onSelectionChanged: (Set<Player> selected) {
                if (selected.isNotEmpty) {
                  vm.setHumanPlayer(selected.first);
                }
              },
            ),
            const SizedBox(height: 10),

            Text(
              vm.humanPlayer == Player.x ? "You go first!" : "AI goes first!",
              style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 30),

            //select difficulty mode
            DropdownButton<AiDifficulty>(
              value: vm.difficulty,
              onChanged: (newDifficulty) {
                if (newDifficulty != null) {
                  vm.setDifficulty(newDifficulty);
                }
              },
              items: const [
                DropdownMenuItem(value: AiDifficulty.easy, child: Text("Easy")),
                DropdownMenuItem(
                  value: AiDifficulty.medium,
                  child: Text("Medium"),
                ),
                DropdownMenuItem(value: AiDifficulty.hard, child: Text("Hard")),
              ],
            ),

            const SizedBox(height: 30),

            //game start button
            ElevatedButton(
              onPressed: () {
                vm.resetGame();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                );
              },
              child: const Text("Start Game"),
            ),
          ],
        ),
      ),
    );
  }
}
