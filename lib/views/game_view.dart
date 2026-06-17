import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/game_viewmodel.dart';
import '../models/game_core.dart';

//game screen
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<GameViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Tic Tac Toe")),
      body: Column(
        children: [
          const SizedBox(height: 20),

          //status text
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _getStatusText(vm),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          //game board
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 400,
                  maxHeight: 400,
                ),
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: GridView.builder(
                    itemCount: 9,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                        ),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          if (vm.gameState.board[index] == null &&
                              !vm.gameState.isComplete) {
                            vm.makeMove(index);
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black),
                          ),
                          child: Center(
                            child: Text(
                              vm.gameState.board[index] ??
                                  "", // Show X, O, or empty
                              style: const TextStyle(fontSize: 40),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // Show game result when finished
          if (vm.gameState.isComplete)
            Text(
              vm.gameState.winner == 'draw'
                  ? "Draw!"
                  : "Winner: ${vm.gameState.winner}",
              style: const TextStyle(fontSize: 20),
            ),

          const SizedBox(height: 20),

          // Control buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed:
                    (vm.gameState.moveLog.isNotEmpty &&
                        !vm.gameState.isComplete)
                    ? () => vm.undoMove()
                    : null, //disable if game over or no moves to undo
                child: const Text("Undo"),
              ),
              const SizedBox(width: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                }, // start new game
                child: const Text("New Game"),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Statistics display
          Card(
            margin: const EdgeInsets.all(16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'Game Statistics',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            '${vm.stats.wins}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('Wins'),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            '${vm.stats.losses}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('Losses'),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            '${vm.stats.draws}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('Draws'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (vm.stats.totalGames > 0)
                    Text(
                      'Total Games: ${vm.stats.totalGames}',
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // status helper funtion
  String _getStatusText(GameViewModel vm) {
    if (vm.gameState.isComplete) {
      final humanMark = playerToMark(vm.humanPlayer);
      final aiMark = playerToMark(vm.aiPlayer);

      if (vm.gameState.winner == humanMark) return 'You Win!!!';
      if (vm.gameState.winner == aiMark) return 'AI Wins!!';
      if (vm.gameState.winner == 'draw') return "It's a Draw!!!";
    }

    if (vm.gameState.currentPlayer == vm.humanPlayer) {
      final mark = playerToMark(vm.humanPlayer);
      return 'Your Turn ($mark)';
    }

    final aiMark = playerToMark(vm.aiPlayer);
    return 'AI Thinking... ($aiMark)';
  }
}
