import 'game_core.dart';

//informtion about game
class GameState {
  final List<String?> board;
  final Player currentPlayer;
  final List<Move> moveLog; //history of moves
  final bool isComplete;
  final String? winner;
  final Player startPlayer;

  GameState({
    required this.board,
    required this.currentPlayer,
    required this.moveLog,
    required this.isComplete,
    required this.winner,
    required this.startPlayer,
  });

  // Create new game
  factory GameState.newGame({Player start = Player.x}) {
    return GameState(
      board: List<String?>.filled(9, null),
      currentPlayer: start,
      moveLog: <Move>[],
      isComplete: false,
      winner: null,
      startPlayer: start,
    );
  }

  GameState copyWith({
    List<String?>? board,
    Player? currentPlayer,
    List<Move>? moveLog,
    bool? isComplete,
    String? winner,
    Player? startPlayer,
  }) {
    return GameState(
      board: board ?? List<String?>.from(this.board),
      currentPlayer: currentPlayer ?? this.currentPlayer,
      moveLog: moveLog ?? List<Move>.from(this.moveLog),
      isComplete: isComplete ?? this.isComplete,
      winner: winner ?? this.winner,
      startPlayer: startPlayer ?? this.startPlayer,
    );
  }
}
